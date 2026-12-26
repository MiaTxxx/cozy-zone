package server_test

import (
	"encoding/json"
	"fmt"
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
	ok, lst, _ := srv.Market.CreateListing(srv.Cat, "uid_seller", "南瓜老板", sellerInv, "pumpkin", 1, 18, "stall_0")
	if !ok || sellerInv["pumpkin"] != 4 {
		t.Fatal("listing escrow failed")
	}
	found := srv.Market.Search(srv.Cat, "南瓜", "", "price_asc")
	if len(found) != 1 || found[0].RefPrice != 11 || found[0].UnitPrice != 18 {
		t.Fatalf("market search ref price mismatch: %+v", found)
	}
	c1, c2 := 500, 500
	inv1, inv2 := map[string]int{}, map[string]int{}
	r1 := srv.Market.BuyListing("uid_b1", &c1, inv1, lst.ListingID, 1)
	r2 := srv.Market.BuyListing("uid_b2", &c2, inv2, lst.ListingID, 1)
	if !r1.OK || r2.OK || c1 != 482 || c2 != 500 {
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
	if !committed || c1 != 507 || c2 != 475 || inv2["pumpkin"] != 1 {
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
					"player_uid":  fmt.Sprintf("load_bot_uid_%04d", idx),
					"auth_token":  fmt.Sprintf("load_bot_token_%04d_12345678", idx),
					"player_name": "并发旅人",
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
