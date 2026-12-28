package server

import (
	"encoding/json"
	"testing"
)

func TestDayRolloverCountersAndUpgradeToolValidation(t *testing.T) {
	srv, err := New(t.TempDir(), "", 200)
	if err != nil {
		t.Fatalf("New: %v", err)
	}
	rec := srv.defaultPlayer("u_reg_01", "tok_reg_01_abcdef", "回归玩家", "boy", "classic", "curlyhair")
	rec.CurrentSceneID = "cottage_yard"
	rec.CurrentFarmOwnerUID = rec.PlayerUID
	rec.Coins = 500
	rec.Inventory["wood"] = 10
	rec.Inventory["rock"] = 20
	rec.Inventory["egg"] = 2
	rec.Inventory["milk"] = 2
	rec.Inventory["copper_ore"] = 10
	cl := &Client{
		PeerID:    1,
		UID:       rec.PlayerUID,
		ZoneKey:   "cottage_yard",
		FarmOwner: rec.PlayerUID,
		Rec:       rec,
		sendCh:    make(chan []byte, 32),
	}
	srv.Clients[cl.PeerID] = cl
	srv.PeerByUID[cl.UID] = cl.PeerID

	drain := func() []Envelope {
		var out []Envelope
		for {
			select {
			case raw := <-cl.sendCh:
				var env Envelope
				if err := json.Unmarshal(raw, &env); err != nil {
					t.Fatalf("unmarshal envelope: %v", err)
				}
				out = append(out, env)
			default:
				return out
			}
		}
	}

	// 1. upgrade_tool rejects unowned and bogus tool IDs
	blocksBefore := srv.AntiCheatBlocks.Load()
	srv.handlePlayerActionLocked(cl, "upgrade_tool", map[string]any{"tool_id": "fake_laser"})
	srv.handlePlayerActionLocked(cl, "upgrade_tool", map[string]any{"tool_id": "pickaxe"})
	if srv.AntiCheatBlocks.Load() < blocksBefore+2 {
		t.Fatalf("expected AntiCheatBlocks to increment by 2, got %d -> %d", blocksBefore, srv.AntiCheatBlocks.Load())
	}
	if cl.Rec.Coins != 500 || cl.Rec.ToolLevels["fake_laser"] != 0 || cl.Rec.ToolLevels["pickaxe"] != 0 {
		t.Fatalf("invalid upgrade_tool mutated state: coins=%d levels=%v", cl.Rec.Coins, cl.Rec.ToolLevels)
	}
	drain()

	// 2. craft_item & cook_recipe increment counters and emit them in player_delta
	srv.handlePlayerActionLocked(cl, "craft_item", map[string]any{"recipe_id": "furnace"})
	var sawCraft bool
	for _, env := range drain() {
		if env.Type == "player_delta" {
			if v, ok := env.Payload["total_crafted_items"].(float64); ok && int(v) == 1 {
				sawCraft = true
			}
		}
	}
	if !sawCraft || cl.Rec.TotalCraftedItems != 1 {
		t.Fatalf("craft_item did not increment/emit total_crafted_items: saw=%v rec=%d", sawCraft, cl.Rec.TotalCraftedItems)
	}

	srv.handlePlayerActionLocked(cl, "cook_recipe", map[string]any{"recipe_id": "fried_egg"})
	var sawCook bool
	for _, env := range drain() {
		if env.Type == "player_delta" {
			if v, ok := env.Payload["total_cooked_dishes"].(float64); ok && int(v) == 1 {
				sawCook = true
			}
		}
	}
	if !sawCook || cl.Rec.TotalCookedDishes != 1 {
		t.Fatalf("cook_recipe did not increment/emit total_cooked_dishes: saw=%v rec=%d", sawCook, cl.Rec.TotalCookedDishes)
	}

	// 3. settleOnlineNewDayLocked emits canonical SaveManager.apply_world_state keys
	//    and sends private_farm_sync for players in cottage_yard.
	cl.Rec.Fullness = 40
	srv.settleOnlineNewDayLocked()
	var sawDayStarted, sawFarmSync bool
	for _, env := range drain() {
		if env.Type == "day_started" {
			sawDayStarted = true
			ws, _ := env.Payload["world_sync"].(map[string]any)
			for _, k := range []string{"current_year", "current_season", "current_day", "current_weather", "clock_minutes"} {
				if _, ok := ws[k]; !ok {
					t.Fatalf("day_started world_sync missing canonical key %q: %v", k, ws)
				}
			}
			ps, _ := env.Payload["personal_sync"].(map[string]any)
			if f, ok := ps["fullness"].(float64); !ok || f != 100 {
				t.Fatalf("day_started personal_sync expected fullness=100, got %v", ps)
			}
		}
		if env.Type == "private_farm_sync" {
			sawFarmSync = true
		}
	}
	if !sawDayStarted || !sawFarmSync {
		t.Fatalf("settleOnlineNewDayLocked missing messages: day_started=%v private_farm_sync=%v", sawDayStarted, sawFarmSync)
	}
}
