package server

import "testing"

func TestSharedFacilityContributions(t *testing.T) {
	for key, opts := range sharedAlternatives {
		for _, i := range []int{0, 1} {
			w := WorldState{CurrentYear: 1, CurrentSeason: "summer", CurrentDay: 28, PublicFacilities: map[string]any{key: opts[i]}}
			if w.mergeFacility(key, "both") || w.mergeFacility("gulu_rotate_day", 1) {
				t.Fatal("derived value accepted")
			}
			for _, v := range []string{opts[i], opts[1-i], opts[i]} {
				if !w.mergeFacility(key, v) {
					t.Fatal(key, v)
				}
			}
			if w.PublicFacilities[key] != "both" {
				t.Fatal(w.PublicFacilities)
			}
			if key == "gulu_mushroom_stall" && (w.PublicFacilities["gulu_rotate_day"] != 57 || w.PublicFacilities["gulu_first_site"] != opts[i]) {
				t.Fatal(w.PublicFacilities)
			}
		}
	}
	w := WorldState{PublicFacilities: map[string]any{"communal_table_stage": float64(2)}}
	w.mergeFacility("communal_table_stage", float64(1))
	if w.PublicFacilities["communal_table_stage"] != 2 {
		t.Fatal("downgraded table")
	}
}
