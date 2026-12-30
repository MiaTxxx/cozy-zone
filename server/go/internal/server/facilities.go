package server

// Shared alternatives form a set. A retry or late join cannot undo a contribution.
// Old worlds contain one string per fixture and require no destructive conversion.
var sharedAlternatives = map[string][2]string{
	"station_bench_style":    {"wood_repair", "mei_bench"},
	"communal_table_fixture": {"tea_corner", "seed_swap"},
	"gulu_mushroom_stall":    {"quiet_edge", "market_corner"},
}

func (r *PlayerRecord) canContribute(key string, value any) bool {
	var event string
	switch key {
	case "station_bench_style":
		event = "spring_s03_bench"
	case "communal_table_fixture":
		event = "spring_s08_table_future"
	case "gulu_mushroom_stall":
		event = "short_gulu_mushroom_stall"
	case "communal_table_stage":
		event = map[int]string{1: "spring_s04_first_harvest", 2: "spring_s06_eaves_meal"}[intField(map[string]any{"stage": value}, "stage", -1)]
		if event == "" {
			return false
		}
	default:
		return true
	}
	rec := r.StoryEvents[event]
	if !boolField(rec, "completed") {
		return false
	}
	if key == "communal_table_stage" || key == "communal_table_fixture" {
		return true
	}
	option, ok := value.(string)
	return ok && option == strField(rec, "choice")
}

func (w *WorldState) mergeFacility(key string, value any) bool {
	p := w.PublicFacilities
	switch key {
	case "gulu_rotate_day", "gulu_first_site":
		return false // derived by the server
	case "communal_table_stage":
		stage := intField(map[string]any{"stage": value}, "stage", -1)
		if stage < 0 || stage > 2 {
			return false
		}
		value = max(stage, intField(p, key, 0))
	}
	if options, shared := sharedAlternatives[key]; shared {
		v, ok := value.(string)
		if !ok || (v != options[0] && v != options[1]) {
			return false
		}
		prior, _ := p[key].(string)
		if prior == "both" {
			return true
		}
		if (prior == options[0] || prior == options[1]) && prior != v {
			if key == "gulu_mushroom_stall" {
				season := map[string]int{"spring": 0, "summer": 1, "autumn": 2, "winter": 3}[w.CurrentSeason]
				p["gulu_first_site"] = prior
				p["gulu_rotate_day"] = (w.CurrentYear-1)*112 + season*28 + w.CurrentDay + 1
			}
			value = "both"
		}
	}
	p[key] = value
	return true
}
