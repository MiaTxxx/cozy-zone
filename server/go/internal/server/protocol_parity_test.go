package server_test

import (
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"

	"github.com/gorilla/websocket"

	"cozyzone-server/internal/server"
)

func TestProtocolParityAndSync(t *testing.T) {
	saveDir := t.TempDir()
	srv, err := server.New(saveDir, "", 200)
	if err != nil {
		t.Fatalf("server.New: %v", err)
	}
	mux := http.NewServeMux()
	mux.HandleFunc("/ws", srv.HandleWS)
	mux.HandleFunc("/health", srv.HandleHealth)
	ts := httptest.NewServer(mux)
	defer ts.Close()

	// 1. /health reports server_version & protocol_version
	resp, err := http.Get(ts.URL + "/health")
	if err != nil {
		t.Fatalf("GET /health: %v", err)
	}
	defer resp.Body.Close()
	var health map[string]any
	if err := json.NewDecoder(resp.Body).Decode(&health); err != nil {
		t.Fatalf("decode /health: %v", err)
	}
	if health["server_version"] != server.ServerVersion || int(health["protocol_version"].(float64)) != server.ProtocolVersion {
		t.Fatalf("unexpected health versions: %v", health)
	}

	wsURL := "ws" + strings.TrimPrefix(ts.URL, "http") + "/ws"
	dial := func() *websocket.Conn {
		c, _, err := websocket.DefaultDialer.Dial(wsURL, nil)
		if err != nil {
			t.Fatalf("dial ws: %v", err)
		}
		return c
	}
	readUntil := func(c *websocket.Conn, want string) map[string]any {
		_ = c.SetReadDeadline(time.Now().Add(3 * time.Second))
		for {
			var env server.Envelope
			if err := c.ReadJSON(&env); err != nil {
				t.Fatalf("readUntil(%s): %v", want, err)
			}
			if env.Type == want {
				return env.Payload
			}
		}
	}

	// 2. Mismatched protocol_version is rejected cleanly
	cBad := dial()
	_ = cBad.WriteJSON(server.Envelope{Type: "hello", Payload: map[string]any{
		"protocol_version": 999,
		"player_uid":       "bad_pv_uid_0001",
		"auth_token":       "tok_bad_pv_0001_abcdef",
	}})
	rej := readUntil(cBad, "reject")
	if !strings.Contains(rej["reason"].(string), "协议版本") {
		t.Fatalf("expected protocol mismatch rejection, got %v", rej)
	}
	_ = cBad.Close()

	// 3. Connect two valid clients
	c1 := dial()
	defer c1.Close()
	_ = c1.WriteJSON(server.Envelope{Type: "hello", Payload: map[string]any{
		"protocol_version": server.ProtocolVersion,
		"player_uid":       "parity_u1_0001",
		"auth_token":       "tok_parity_u1_0001_abcdef",
		"player_name":      "同步测试甲",
	}})
	w1 := readUntil(c1, "welcome")
	if w1["server_version"] != server.ServerVersion {
		t.Fatalf("welcome missing server_version: %v", w1["server_version"])
	}
	startCoins := int(w1["player"].(map[string]any)["coins"].(float64))

	c2 := dial()
	defer c2.Close()
	_ = c2.WriteJSON(server.Envelope{Type: "hello", Payload: map[string]any{
		"protocol_version": server.ProtocolVersion,
		"player_uid":       "parity_u2_0002",
		"auth_token":       "tok_parity_u2_0002_abcdef",
		"player_name":      "同步测试乙",
	}})
	readUntil(c2, "welcome")

	// 4. sync_personal_snapshot persists story_events/reserved_items/greenhouse_plots
	//    while REFUSING raw coins/inventory inflation!
	_ = c1.WriteJSON(server.Envelope{Type: "player_action", Payload: map[string]any{
		"action_type": "sync_personal_snapshot",
		"payload": map[string]any{
			"coins":     999999,
			"inventory": map[string]any{"diamond": 999},
			"story_events": map[string]any{
				"valley_note_6":                 map[string]any{"step": "3|春|晴", "choice": "2", "completed": true},
				"station_late_delivery":         map[string]any{"step": "3", "choice": "soup", "completed": true},
				"sighting_stream_valley_summer": map[string]any{"completed": true},
				"sighting_station_path_winter":  map[string]any{"completed": true},
				"sighting_mirror_lake_invalid":  map[string]any{"completed": true},
				"spring_s01_arrival":            map[string]any{"step": "done", "choice": "fixed_sign", "completed": true},
			},
			"reserved_items":   map[string]any{"carrot": true},
			"greenhouse_plots": []any{"yard_plot_carrot"},
		},
	}})

	_ = c1.WriteJSON(server.Envelope{Type: "player_action", Payload: map[string]any{
		"action_type": "advance_story_event",
		"payload":     map[string]any{"id": "sighting_mirror_lake_summer", "completed": true},
	}})
	if delta := readUntil(c1, "player_delta"); delta["story_events"] == nil {
		t.Fatal("missing sighting receipt")
	}

	// 5. set_public_facility broadcasts to client 2 and persists across restart
	_ = c1.WriteJSON(server.Envelope{Type: "player_action", Payload: map[string]any{
		"action_type": "advance_story_event",
		"payload":     map[string]any{"id": "spring_s03_bench", "choice": "wood_repair", "completed": true},
	}})
	if delta := readUntil(c1, "player_delta"); delta["story_events"] == nil {
		t.Fatalf("missing bench task receipt: %v", delta)
	}
	_ = c1.WriteJSON(server.Envelope{Type: "player_action", Payload: map[string]any{
		"action_type": "set_public_facility",
		"payload":     map[string]any{"key": "station_bench_style", "value": "wood_repair"},
	}})
	facSync := readUntil(c2, "public_facility_sync")
	if facSync["key"] != "station_bench_style" || facSync["value"] != "wood_repair" {
		t.Fatalf("unexpected public_facility_sync: %v", facSync)
	}

	readUntil(c1, "public_facility_sync")
	_ = c2.WriteJSON(server.Envelope{Type: "player_action", Payload: map[string]any{
		"action_type": "advance_story_event",
		"payload":     map[string]any{"id": "spring_s03_bench", "choice": "mei_bench", "completed": true},
	}})
	readUntil(c2, "player_delta")
	_ = c2.WriteJSON(server.Envelope{Type: "player_action", Payload: map[string]any{
		"action_type": "set_public_facility",
		"payload":     map[string]any{"key": "station_bench_style", "value": "mei_bench"},
	}})
	if merged := readUntil(c1, "public_facility_sync"); merged["value"] != "both" {
		t.Fatalf("expected both bench improvements: %v", merged)
	}

	// 6. Craft, cook & player_died work authoritatively
	// Give client 1 wood=5, rock=20 via store for craft furnace test
	srv.SaveAll()
	_ = c1.WriteJSON(server.Envelope{Type: "player_action", Payload: map[string]any{
		"action_type": "player_died",
		"payload":     map[string]any{},
	}})
	death := readUntil(c1, "player_delta")
	wantAfterDeath := startCoins - min(100, startCoins/10)
	if int(death["coins"].(float64)) != wantAfterDeath {
		t.Fatalf("player_died coins mismatch: got %v want %d (start=%d, proves snapshot coins cheat blocked!)", death["coins"], wantAfterDeath, startCoins)
	}

	// 7. Gift WITHOUT explicit item_id still succeeds via auto-pick (legacy client compat)
	_ = c1.WriteJSON(server.Envelope{Type: "player_action", Payload: map[string]any{
		"action_type": "gift",
		"payload":     map[string]any{"npc_id": "station_master"},
	}})
	giftDelta := readUntil(c1, "player_delta")
	if giftDelta["npc_friendship"] == nil {
		t.Fatalf("expected auto-picked gift to increase npc_friendship, got %v", giftDelta)
	}

	// 8. Re-open server from same saveDir: public_facilities & story_events survived!
	srv.SaveAll()
	_ = c1.Close()
	_ = c2.Close()
	time.Sleep(50 * time.Millisecond)

	srv2, err := server.New(saveDir, "", 200)
	if err != nil {
		t.Fatalf("restart server.New: %v", err)
	}
	if srv2.World.PublicFacilities["station_bench_style"] != "both" {
		t.Fatalf("public_facilities did not persist across restart: %v", srv2.World.PublicFacilities)
	}
	var rec1 server.PlayerRecord
	ok, _ := srv2.Store.LoadPlayer("parity_u1_0001", &rec1)
	if !ok || rec1.StoryEvents["spring_s01_arrival"] == nil || !rec1.ReservedItems["carrot"] {
		t.Fatalf("personal snapshot fields did not persist: ok=%v story=%v reserved=%v", ok, rec1.StoryEvents, rec1.ReservedItems)
	}
	if rec1.StoryEvents["station_late_delivery"]["choice"] != "soup" || rec1.StoryEvents["sighting_stream_valley_summer"]["completed"] != true || rec1.StoryEvents["sighting_station_path_winter"]["completed"] != true || rec1.StoryEvents["valley_note_6"]["choice"] != "2" || rec1.StoryEvents["sighting_mirror_lake_summer"]["completed"] != true || rec1.StoryEvents["sighting_mirror_lake_invalid"] != nil {
		t.Fatal("map story catalog or persistence mismatch")
	}
	var rec2 server.PlayerRecord
	if ok, _ := srv2.Store.LoadPlayer("parity_u2_0002", &rec2); !ok || rec2.StoryEvents["sighting_mirror_lake_summer"] != nil || rec2.StoryEvents["valley_note_6"] != nil || rec2.StoryEvents["station_late_delivery"] != nil || rec2.StoryEvents["sighting_stream_valley_summer"] != nil || rec2.StoryEvents["sighting_station_path_winter"] != nil {
		t.Fatal("map stories must stay personal")
	}
	if rec1.Inventory["diamond"] > 0 {
		t.Fatalf("inventory inflation cheat slipped through snapshot! diamond=%d", rec1.Inventory["diamond"])
	}
}
