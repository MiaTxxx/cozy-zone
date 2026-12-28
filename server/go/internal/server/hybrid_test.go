package server_test

import (
	"encoding/json"
	"fmt"
	"math"
	"net/http"
	"net/http/httptest"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/gorilla/websocket"

	"cozyzone-server/internal/farm"
	"cozyzone-server/internal/server"
	"cozyzone-server/internal/world"
)

func TestHybridMultiplayerM1ToM5(t *testing.T) {
	srv, err := server.New(t.TempDir(), "", 200)
	if err != nil {
		t.Fatalf("server.New: %v", err)
	}

	// --- M1: Unique Friend Code, 3 Lookup Paths, Bilateral Friendship, Rename Preserves ---
	codeA := srv.Social.RegisterOrUpdate("uid_owner_0001", "", "阿云", "boy", "classic", "curlyhair")
	codeB := srv.Social.RegisterOrUpdate("uid_xiaoyu_0002", "", "小雨", "girl", "sunnyside", "longhair")
	codeC := srv.Social.RegisterOrUpdate("uid_aming_0003", "", "阿明", "boy", "classic", "curlyhair")
	if !strings.HasPrefix(codeA, "CZ-") || len(codeA) != 12 || codeA == codeB {
		t.Fatalf("bad friend codes: %s vs %s", codeA, codeB)
	}
	online := map[string]bool{"uid_owner_0001": true, "uid_xiaoyu_0002": true}
	if len(srv.Social.Lookup("uid_owner_0001", "code", codeB, online)) != 1 {
		t.Fatal("code lookup failed")
	}
	if len(srv.Social.Lookup("uid_owner_0001", "uid", "uid_xiaoyu_0002", online)) != 1 {
		t.Fatal("uid lookup failed")
	}
	if len(srv.Social.Lookup("uid_owner_0001", "name", "小雨", online)) != 1 {
		t.Fatal("name lookup failed")
	}
	if ok, _ := srv.Social.SendRequest("uid_owner_0001", "uid_xiaoyu_0002"); !ok {
		t.Fatal("send friend request failed")
	}
	if ok, _ := srv.Social.RespondRequest("uid_xiaoyu_0002", "uid_owner_0001", true); !ok || !srv.Social.AreFriends("uid_owner_0001", "uid_xiaoyu_0002") {
		t.Fatal("accept friend failed")
	}
	if codeAfter := srv.Social.RegisterOrUpdate("uid_xiaoyu_0002", "", "晴天小雨", "girl", "sunnyside", "longhair"); codeAfter != codeB || !srv.Social.AreFriends("uid_owner_0001", "uid_xiaoyu_0002") {
		t.Fatal("rename broke friend code or friendship")
	}
	_ = codeC

	// --- M2: Private Farm Perms, Closed Pause, 10s Eviction, 30% Remainder Split, Dual Shared Chests ---
	fa := srv.GetOrLoadFarmLocked("uid_owner_0001")
	if fa.Access.Mode != "apply" {
		t.Fatalf("expected apply default, got %s", fa.Access.Mode)
	}
	srv.Farm.SetPermanentPass(fa, "uid_xiaoyu_0002", true)
	if ok, _, _ := srv.Farm.CanEnter(fa, "uid_xiaoyu_0002", true, true); !ok {
		t.Fatal("permanent pass should bypass apply when owner online")
	}
	if ok, _, _ := srv.Farm.CanEnter(fa, "uid_xiaoyu_0002", true, false); ok {
		t.Fatal("permanent pass must NOT auto-grant offline access")
	}
	srv.Farm.SetAccessMode(fa, "closed")
	if ok, _, _ := srv.Farm.CanEnter(fa, "uid_xiaoyu_0002", true, true); ok {
		t.Fatal("closed mode must block permanent pass")
	}
	srv.Farm.SetAccessMode(fa, "apply")
	if ok, _, _ := srv.Farm.CanEnter(fa, "uid_xiaoyu_0002", true, true); !ok {
		t.Fatal("reopening must restore paused permanent pass")
	}
	dl := srv.Farm.StartEviction(99, "uid_owner_0001", "uid_xiaoyu_0002", 1000)
	if ok, _ := srv.Farm.CanPerform(fa, "uid_xiaoyu_0002", 99, "can_water", true); ok {
		t.Fatal("evicting visitor must be blocked immediately")
	}
	if len(srv.Farm.PollExpiredEvictions(dl-5000)) != 0 || len(srv.Farm.PollExpiredEvictions(dl+1)) != 1 {
		t.Fatal("10s eviction window mismatch")
	}

	// 30% split, 2x5 pumpkins + 10 quality coins -> visitor 3/3G, owner 7/7G + 10 seeds!
	fa.HarvestRules["uid_xiaoyu_0002"] = farm.HarvestRule{Mode: "split", VisitorPct: 30}
	vPump, oPump, vCoin, oCoin, oSeed := 0, 0, 0, 0, 0
	for range 10 {
		sp := srv.Farm.SettleFriendHarvest(fa, "uid_xiaoyu_0002", "pumpkin", "pumpkin_seed", 1, 1)
		vPump += sp.VisitorItems["pumpkin"]
		oPump += sp.OwnerItems["pumpkin"]
		vCoin += sp.VisitorCoins
		oCoin += sp.OwnerCoins
		oSeed += sp.OwnerItems["pumpkin_seed"]
	}
	if vPump != 3 || oPump != 7 || vCoin != 3 || oCoin != 7 || oSeed != 10 {
		t.Fatalf("split mismatch: v=%d/%d o=%d/%d seeds=%d", vPump, vCoin, oPump, oCoin, oSeed)
	}

	// Dual Shared Chests: XiaoYu vs A-Ming isolation + withdrawal order + odd liquidation (+1 owner)
	fa.HarvestRules["uid_xiaoyu_0002"] = farm.HarvestRule{Mode: "shared"}
	srv.Farm.SettleFriendHarvest(fa, "uid_xiaoyu_0002", "pumpkin", "pumpkin_seed", 5, 0)
	srv.Farm.DepositChest(fa, "uid_owner_0001", "uid_xiaoyu_0002", "pumpkin", 2)
	srv.Farm.DepositChest(fa, "uid_xiaoyu_0002", "uid_xiaoyu_0002", "pumpkin", 3)
	if ok, _, _ := srv.Farm.ChestView(fa, "uid_aming_0003", "uid_xiaoyu_0002"); ok {
		t.Fatal("A-Ming must NOT view XiaoYu's dual shared chest")
	}
	if ok, taken, _ := srv.Farm.WithdrawChest(fa, "uid_xiaoyu_0002", "uid_xiaoyu_0002", "pumpkin", 2); !ok || taken != 2 {
		t.Fatal("XiaoYu withdraw 2 from shared_harvest failed")
	}
	prev := srv.Farm.PreviewLiquidation(fa, "uid_xiaoyu_0002")
	if prev.OwnerItems["pumpkin"] != 4 || prev.FriendItems["pumpkin"] != 4 {
		t.Fatalf("liquidation mismatch: owner=%d friend=%d (expected 4/4)", prev.OwnerItems["pumpkin"], prev.FriendItems["pumpkin"])
	}

	// --- M3: Spring 12 + 8h Empty -> Pause at Spring 13 06:00 Flower Festival + Max 3 Farm Days ---
	srv.World.CurrentYear = 1
	srv.World.CurrentSeason = "spring"
	srv.World.CurrentDay = 12
	srv.World.ClockMinutes = 900
	srv.World.CurrentWeather = "rainy"
	leave := int64(1700000000)
	srv.MarkEmptyNow(leave)
	settled := srv.CatchupEmptyOfflineTime(leave+8*3600, true)
	if srv.World.CurrentSeason != "spring" || srv.World.CurrentDay != 13 || srv.World.ClockMinutes != 360 || settled != 3 {
		t.Fatalf("empty-server pause mismatch: %s %d %dm settled=%d", srv.World.CurrentSeason, srv.World.CurrentDay, srv.World.ClockMinutes, settled)
	}
	// Mid-festival exit preserves exact clock (11:40 = 700m)
	srv.World.ClockMinutes = 700
	srv.MarkEmptyNow(leave)
	srv.CatchupEmptyOfflineTime(leave+3*3600, true)
	if srv.World.CurrentDay != 13 || srv.World.ClockMinutes != 700 {
		t.Fatalf("mid-festival exit clock not preserved: day=%d min=%d", srv.World.CurrentDay, srv.World.ClockMinutes)
	}

	// --- M4: Co-op Rare Ore, Floor-5 Boss Participants-Only Drops, Ski Top-20 & Derby ---
	srv.MineCombat.RecordOreHit("forest_rare_1", "uid_owner_0001")
	srv.MineCombat.RecordOreHit("forest_rare_1", "uid_xiaoyu_0002")
	parts := srv.MineCombat.ConsumeOreParticipants("forest_rare_1", "uid_owner_0001")
	if len(parts) != 2 {
		t.Fatalf("expected 2 ore participants, got %v", parts)
	}
	srv.MineCombat.EnsureFloor(5, 12345)
	srv.MineCombat.HitMonster(5, "boss_5", "uid_owner_0001", world.Vec2{X: 208, Y: 176}, 100)
	_, killed, _, rw := srv.MineCombat.HitMonster(5, "boss_5", "uid_xiaoyu_0002", world.Vec2{X: 208, Y: 176}, 160)
	if !killed || len(rw) != 2 || rw["uid_bystander"].Coins != 0 {
		t.Fatalf("boss participant drop mismatch: killed=%v rewards=%v", killed, rw)
	}

	// --- M5: Stall + Global Market Shared Escrow, Atomic Last-Item Buy, Anti-Scam Face Trade ---
	sellerInv := map[string]int{"pumpkin": 5}
	srv.Market.ClaimStall("stall_0", "uid_seller", "南瓜老板", "阿云南瓜摊")
	ok, lst, _ := srv.Market.CreateListing(srv.Cat, "uid_seller", "南瓜老板", sellerInv, "pumpkin", 1, 65, "stall_0")
	if !ok || sellerInv["pumpkin"] != 4 {
		t.Fatal("listing escrow failed")
	}
	found := srv.Market.Search(srv.Cat, "南瓜", "", "price_asc")
	if len(found) != 1 || found[0].RefPrice != 48 || found[0].UnitPrice != 65 {
		t.Fatalf("market search ref price mismatch: %+v", found)
	}
	c1, c2 := 500, 500
	inv1, inv2 := map[string]int{}, map[string]int{}
	r1 := srv.Market.BuyListing("uid_b1", &c1, inv1, lst.ListingID, 1)
	r2 := srv.Market.BuyListing("uid_b2", &c2, inv2, lst.ListingID, 1)
	if !r1.OK || r2.OK || c1 != 435 || c2 != 500 {
		t.Fatalf("concurrent last-item buy failed: r1=%+v r2=%+v c1=%d c2=%d", r1, r2, c1, c2)
	}
	_, ft, _ := srv.Market.OpenFaceTrade(1, "uid_b1", "甲", 2, "uid_b2", "乙")
	srv.Market.UpdateFaceOffer(ft.TradeID, 1, c1, inv1, 0, map[string]int{"pumpkin": 1})
	srv.Market.UpdateFaceOffer(ft.TradeID, 2, c2, inv2, 25, nil)
	srv.Market.ConfirmFaceTrade(ft.TradeID, 1, &c1, inv1, &c2, inv2)
	srv.Market.UpdateFaceOffer(ft.TradeID, 2, c2, inv2, 1, nil) // Tamper!
	if ft.ConfirmedA || ft.ConfirmedB {
		t.Fatal("anti-scam violation: edit must reset BOTH confirmations")
	}
	srv.Market.UpdateFaceOffer(ft.TradeID, 2, c2, inv2, 25, nil)
	srv.Market.ConfirmFaceTrade(ft.TradeID, 1, &c1, inv1, &c2, inv2)
	_, committed, _, _ := srv.Market.ConfirmFaceTrade(ft.TradeID, 2, &c1, inv1, &c2, inv2)
	if !committed || c1 != 460 || c2 != 475 || inv2["pumpkin"] != 1 {
		t.Fatalf("face trade atomic swap mismatch: c1=%d c2=%d inv2=%v", c1, c2, inv2)
	}
}

func TestWebSocketLiveConcurrency(t *testing.T) {
	srv, err := server.New(t.TempDir(), "", 200)
	if err != nil {
		t.Fatalf("server.New: %v", err)
	}
	mux := http.NewServeMux()
	mux.HandleFunc("/ws", srv.HandleWS)
	mux.HandleFunc("/health", srv.HandleHealth)
	ts := httptest.NewServer(mux)
	defer ts.Close()

	wsURL := "ws" + strings.TrimPrefix(ts.URL, "http") + "/ws"

	// Spawn 30 concurrent WebSocket clients performing hello + market query simultaneously!
	var wg sync.WaitGroup
	errs := make(chan error, 30)
	for i := 0; i < 30; i++ {
		wg.Add(1)
		go func(idx int) {
			defer wg.Done()
			conn, _, err := websocket.DefaultDialer.Dial(wsURL, nil)
			if err != nil {
				errs <- err
				return
			}
			defer conn.Close()
			hello := server.Envelope{
				Type: "hello",
				Payload: map[string]any{
					"protocol_version": 1,
					"player_uid":       fmt.Sprintf("load_bot_uid_%04d", idx),
					"auth_token":       fmt.Sprintf("load_bot_token_%04d_12345678", idx),
					"player_name":      "并发旅人",
				},
			}
			if err := conn.WriteJSON(hello); err != nil {
				errs <- err
				return
			}
			_ = conn.SetReadDeadline(time.Now().Add(5 * time.Second))
			for {
				var env server.Envelope
				if err := conn.ReadJSON(&env); err != nil {
					errs <- err
					return
				}
				if env.Type == "welcome" {
					break
				}
			}
		}(i)
	}
	wg.Wait()
	close(errs)
	for e := range errs {
		t.Fatalf("concurrent WS client error: %v", e)
	}

	// Verify /health JSON endpoint
	resp, err := http.Get(ts.URL + "/health")
	if err != nil || resp.StatusCode != 200 {
		t.Fatalf("health check failed: %v", err)
	}
	var h map[string]any
	_ = json.NewDecoder(resp.Body).Decode(&h)
	resp.Body.Close()
	if h["status"] != "ok" || h["engine"] != "cozyzone-go" {
		t.Fatalf("unexpected health payload: %+v", h)
	}
	// Close server cleanly before t.TempDir() runs so disconnect saves finish on Windows.
	ts.Close()
	time.Sleep(80 * time.Millisecond)
}

func TestAntiCheatHardening(t *testing.T) {
	// 1. ValidateMove: normal step, cadence throttle, teleport reject, NaN/Inf clamp
	nx, ny, allow, violated := server.ValidateMove(100, 100, 1000, 120, 110, 1100)
	if !allow || violated || nx != 120 || ny != 110 {
		t.Fatalf("normal move rejected: nx=%v ny=%v allow=%v violated=%v", nx, ny, allow, violated)
	}
	nx, ny, allow, violated = server.ValidateMove(120, 110, 1100, 125, 110, 1110)
	if allow || violated || nx != 120 || ny != 110 {
		t.Fatalf("sub-35ms cadence should drop without violation: allow=%v violated=%v", allow, violated)
	}
	nx, ny, allow, violated = server.ValidateMove(120, 110, 1100, 1020, 110, 1200)
	if !allow || !violated || nx != 120 || ny != 110 {
		t.Fatalf("teleport should retain prev pos and flag violated: nx=%v ny=%v violated=%v", nx, ny, violated)
	}
	cx, cy := server.ClampWorldPos(math.NaN(), math.Inf(1))
	if cx != 240 || cy != 190 {
		t.Fatalf("NaN/Inf not sanitized: cx=%v cy=%v", cx, cy)
	}
	cx, cy = server.ClampWorldPos(99999, -99999)
	if cx != server.MaxWorldPos || cy != -server.MaxWorldPos {
		t.Fatalf("bounds not clamped: cx=%v cy=%v", cx, cy)
	}

	// 2. SanitizeChat: strip newlines, bidi overrides, zero-width chars, enforce 120-rune cap
	clean := server.SanitizeChat("hello\nworld\r\t\u202Espoof\u200B!")
	if strings.ContainsAny(clean, "\n\r\t\u202E\u200B") || !strings.Contains(clean, "hello world") {
		t.Fatalf("chat not sanitized: %q", clean)
	}
	longChat := server.SanitizeChat(strings.Repeat("星", 200))
	if len([]rune(longChat)) != server.MaxChatRunes {
		t.Fatalf("chat rune cap failed: got %d", len([]rune(longChat)))
	}

	// 3. RateLimiter sliding window
	rl := server.NewRateLimiter()
	if !rl.Allow("b", 1000, 500, 2) || !rl.Allow("b", 1100, 500, 2) {
		t.Fatal("first 2 hits should pass")
	}
	if rl.Allow("b", 1200, 500, 2) {
		t.Fatal("3rd hit inside window must be blocked")
	}
	if !rl.Allow("b", 1600, 500, 2) {
		t.Fatal("hit after window expiry should pass")
	}

	// 4. Catalog valid_nodes.json whitelist + procedural mine rocks
	srv, err := server.New(t.TempDir(), "", 200)
	if err != nil {
		t.Fatalf("server.New: %v", err)
	}
	if !srv.Cat.IsNodeAllowed("mirror_lake", "lake_fish_1", "gather", 1) {
		t.Fatal("expected mirror_lake lake_fish_1 allowed")
	}
	if !srv.Cat.IsNodeAllowed("mirror_lake", "lake_flower_1", "flowers", 1) {
		t.Fatal("expected mirror_lake lake_flower_1 allowed")
	}
	if !srv.Cat.IsNodeAllowed("mirror_lake", "lake_islet_chest", "chests", 1) {
		t.Fatal("expected mirror_lake lake_islet_chest allowed")
	}
	if srv.Cat.IsNodeAllowed("mirror_lake", "fake_node_999", "gather", 1) {
		t.Fatal("spoofed node_id must be rejected")
	}
	if srv.Cat.IsNodeAllowed("cottage_yard", "lake_fish_1", "gather", 1) {
		t.Fatal("cross-scene node_id must be rejected")
	}
	if !srv.Cat.IsNodeAllowed("mine", "mine_5_rock_0", "gather", 5) {
		t.Fatal("valid procedural mine rock should be allowed")
	}
	if srv.Cat.IsNodeAllowed("mine", "mine_5_rock_99", "gather", 5) || srv.Cat.IsNodeAllowed("mine", "mine_6_rock_0", "gather", 5) {
		t.Fatal("out-of-range or wrong-floor mine rock must be rejected")
	}

	// 5. Live WebSocket end-to-end anti-cheat enforcement + /health counter
	mux := http.NewServeMux()
	mux.HandleFunc("/ws", srv.HandleWS)
	mux.HandleFunc("/health", srv.HandleHealth)
	ts := httptest.NewServer(mux)
	defer ts.Close()
	wsURL := "ws" + strings.TrimPrefix(ts.URL, "http") + "/ws"

	conn, _, err := websocket.DefaultDialer.Dial(wsURL, nil)
	if err != nil {
		t.Fatalf("dial: %v", err)
	}
	defer conn.Close()

	send := func(msgType string, payload map[string]any) {
		t.Helper()
		if err := conn.WriteJSON(server.Envelope{Type: msgType, Payload: payload}); err != nil {
			t.Fatalf("write %s: %v", msgType, err)
		}
	}
	waitType := func(want string) server.Envelope {
		t.Helper()
		_ = conn.SetReadDeadline(time.Now().Add(3 * time.Second))
		for {
			var env server.Envelope
			if err := conn.ReadJSON(&env); err != nil {
				t.Fatalf("read waiting for %s: %v", want, err)
			}
			if env.Type == want {
				return env
			}
		}
	}

	send("hello", map[string]any{
		"protocol_version": 1,
		"player_uid":       "ac_tester_uid_0001",
		"auth_token":       "ac_tester_token_0001_abcdef",
		"player_name":      "安全测试员",
	})
	waitType("welcome")

	// Enter mirror_lake, try spoofed gather, then real gather + immediate replay (cooldown block)
	send("enter_zone", map[string]any{"scene_id": "mirror_lake", "x": 100, "y": 100})
	waitType("zone_snapshot")
	send("gather_complete", map[string]any{"node_id": "fake_spoof_node", "reward_item": "diamond", "reward_amount": 99})
	send("gather_complete", map[string]any{"node_id": "lake_fish_1", "reward_item": "river_carp", "reward_amount": 1, "cooldown_sec": 60})
	waitType("player_delta") // Real first gather succeeds
	send("gather_complete", map[string]any{"node_id": "lake_fish_1", "reward_item": "river_carp", "reward_amount": 1, "cooldown_sec": 60})
	waitType("player_delta") // Second immediate hit blocked by personal cooldown

	// Teleport attempt (> 1500 px after 50ms)
	time.Sleep(55 * time.Millisecond)
	send("player_state", map[string]any{"x": 2000, "y": 2000, "dir_idx": 0, "anim_idx": 0, "state_bits": 0})

	// Mine floor anti-jump: jump straight to floor 999 -> must clamp to MineDeepest+1 (floor 2)
	send("enter_zone", map[string]any{"scene_id": "mine", "floor_num": 999, "x": 200, "y": 180})
	snap := waitType("zone_snapshot")
	if snap.Payload["zone_key"] != "mine:2" {
		t.Fatalf("mine floor anti-jump failed: got zone_key=%v, want mine:2", snap.Payload["zone_key"])
	}

	// Verify /health exposes anticheat_blocks >= 4 (spoof node + cooldown replay + teleport + mine jump)
	resp, err := http.Get(ts.URL + "/health")
	if err != nil {
		t.Fatalf("health: %v", err)
	}
	var h map[string]any
	_ = json.NewDecoder(resp.Body).Decode(&h)
	resp.Body.Close()
	blocks, _ := h["anticheat_blocks"].(float64)
	if blocks < 4 {
		t.Fatalf("expected anticheat_blocks >= 4, got %v (health=%+v)", blocks, h)
	}

	_ = conn.Close()
	ts.Close()
	time.Sleep(100 * time.Millisecond)
}

func TestGoServerFullLifeLoop(t *testing.T) {
	srv, err := server.New(t.TempDir(), "", 200)
	if err != nil {
		t.Fatalf("server.New: %v", err)
	}
	mux := http.NewServeMux()
	mux.HandleFunc("/ws", srv.HandleWS)
	ts := httptest.NewServer(mux)
	defer ts.Close()
	wsURL := "ws" + strings.TrimPrefix(ts.URL, "http") + "/ws"

	dial := func() *websocket.Conn {
		c, _, err := websocket.DefaultDialer.Dial(wsURL, nil)
		if err != nil {
			t.Fatalf("dial: %v", err)
		}
		return c
	}
	readUntil := func(c *websocket.Conn, want string) map[string]any {
		_ = c.SetReadDeadline(time.Now().Add(3 * time.Second))
		for {
			var env server.Envelope
			if err := c.ReadJSON(&env); err != nil {
				t.Fatalf("readUntil %s failed: %v", want, err)
			}
			if env.Type == want {
				return env.Payload
			}
		}
	}

	// 1. Connect & hello (token >= 16 chars required by auth validator)
	c := dial()
	_ = c.WriteJSON(server.Envelope{Type: "hello", Payload: map[string]any{
		"protocol_version": 1,
		"player_uid":       "life_loop_uid_0001", "auth_token": "tok_life_0001_abcdef",
		"player_name": "闭环农夫", "player_gender": "boy",
	}})
	welcome := readUntil(c, "welcome")
	personal := welcome["player"].(map[string]any)
	startCoins := int(personal["coins"].(float64))

	// 2. Buy 2 parsnip seeds via player_action (5G each -> -10G)
	_ = c.WriteJSON(server.Envelope{Type: "player_action", Payload: map[string]any{
		"action_type": "buy_seed",
		"payload":     map[string]any{"seed_id": "parsnip_seed", "amount": 2},
	}})
	deltaBuy := readUntil(c, "player_delta")
	if int(deltaBuy["coins"].(float64)) != startCoins-10 {
		t.Fatalf("buy_seed coins mismatch: got %v want %d", deltaBuy["coins"], startCoins-10)
	}

	// 3. Advance online server clock via Tick() until new day settles
	base := time.Now().Unix()
	srv.Tick(base, base*1000)
	srv.World.ClockMinutes = srv.Cat.ClockEndMinutes - 10
	srv.Tick(base+6, (base+6)*1000)
	dayMsg := readUntil(c, "day_started")
	wsync := dayMsg["world_sync"].(map[string]any)
	if int(wsync["current_day"].(float64)) != 2 {
		t.Fatalf("expected online clock day rollover to day 2, got %v", wsync["current_day"])
	}

	// 4. Ship 1 parsnip_seed via player_action, then roll another day for automatic payout
	_ = c.WriteJSON(server.Envelope{Type: "player_action", Payload: map[string]any{
		"action_type": "ship_item",
		"payload":     map[string]any{"item_id": "parsnip_seed", "amount": 1},
	}})
	_ = readUntil(c, "player_delta")
	srv.World.ClockMinutes = srv.Cat.ClockEndMinutes - 10
	srv.Tick(base+12, (base+12)*1000)
	day2 := readUntil(c, "day_started")
	rep2 := day2["report"].(map[string]any)
	if int(rep2["coins_earned"].(float64)) <= 0 {
		t.Fatalf("expected positive shipping bin payout on rollover, got %v", rep2)
	}

	// 5. Personal rest restores energy without blocking other players
	_ = c.WriteJSON(server.Envelope{Type: "personal_rest", Payload: map[string]any{"ready": true}})
	rest := readUntil(c, "player_delta")
	if int(rest["energy"].(float64)) < 270 {
		t.Fatalf("expected personal_rest full energy, got %v", rest["energy"])
	}

	// 6. Gift NPC (consumes remaining parsnip_seed, +45 friendship)
	_ = c.WriteJSON(server.Envelope{Type: "player_action", Payload: map[string]any{
		"action_type": "gift",
		"payload":     map[string]any{"npc_id": "companion", "item_id": "parsnip_seed"},
	}})
	giftDelta := readUntil(c, "player_delta")
	fr := giftDelta["npc_friendship"].(map[string]any)
	if int(fr["companion"].(float64)) != 45 {
		t.Fatalf("expected companion friendship 45, got %v", fr["companion"])
	}
	_ = c.Close()

	// 7. Reconnect and confirm coins persisted on disk
	time.Sleep(50 * time.Millisecond)
	c2 := dial()
	defer c2.Close()
	_ = c2.WriteJSON(server.Envelope{Type: "hello", Payload: map[string]any{
		"protocol_version": 1,
		"player_uid":       "life_loop_uid_0001", "auth_token": "tok_life_0001_abcdef",
		"player_name": "闭环农夫", "player_gender": "boy",
	}})
	w2 := readUntil(c2, "welcome")
	p2 := w2["player"].(map[string]any)
	expectedCoins := int(day2["personal_sync"].(map[string]any)["coins"].(float64))
	if int(p2["coins"].(float64)) != expectedCoins {
		t.Fatalf("coins did not persist after reconnect: got %v want %d", p2["coins"], expectedCoins)
	}
	_ = c2.Close()
	ts.Close()
	time.Sleep(100 * time.Millisecond)
}
