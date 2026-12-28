package server

import (
	"math"
	"strings"
)

func isSafeFacilityKey(key string) bool {
	if len(key) < 1 || len(key) > 48 {
		return false
	}
	for i := 0; i < len(key); i++ {
		c := key[i]
		ok := (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c == '_'
		if !ok {
			return false
		}
	}
	return true
}

func (s *Server) applyPersonalSnapshotLocked(cl *Client, p map[string]any) {
	if cl == nil || cl.Rec == nil {
		return
	}
	rec := cl.Rec
	// SECURITY INVARIANT: Never allow raw client snapshot to inflate coins or inventory!
	if rawE, ok := p["energy"].(float64); ok && !math.IsNaN(rawE) && !math.IsInf(rawE, 0) {
		if rec.MaxEnergy <= 0 {
			rec.MaxEnergy = 270
		}
		if rawE < rec.Energy {
			rec.Energy = max(0, rawE)
		} else {
			rec.Energy = min(rec.MaxEnergy, min(rawE, rec.Energy+20))
		}
	}
	if rawH, ok := p["health"].(float64); ok && !math.IsNaN(rawH) && !math.IsInf(rawH, 0) {
		if rec.MaxHealth <= 0 {
			rec.MaxHealth = 100
		}
		if rawH < rec.Health {
			rec.Health = max(0, rawH)
		} else {
			rec.Health = min(rec.MaxHealth, min(rawH, rec.Health+10))
		}
	}
	if rawTool := strings.TrimSpace(strField(p, "active_tool")); rawTool != "" {
		for _, own := range rec.OwnedTools {
			if own == rawTool {
				rec.ActiveTool = rawTool
				break
			}
		}
	}
	if rawHB, ok := p["hotbar_ids"].([]any); ok {
		hb := make([]string, 0, min(12, len(rawHB)))
		for i, v := range rawHB {
			if i >= 12 {
				break
			}
			if str, ok := v.(string); ok {
				hb = append(hb, str)
			} else {
				hb = append(hb, "")
			}
		}
		rec.HotbarIDs = hb
	}
	if rawFlags, ok := p["personal_story_flags"].(map[string]any); ok {
		if rec.PersonalStoryFlags == nil {
			rec.PersonalStoryFlags = map[string]bool{}
		}
		cnt := 0
		for k, v := range rawFlags {
			if cnt >= 128 {
				break
			}
			if b, ok := v.(bool); ok {
				rec.PersonalStoryFlags[k] = b
				cnt++
			}
		}
	}
	if rawEvents, ok := p["story_events"].(map[string]any); ok {
		if rec.StoryEvents == nil {
			rec.StoryEvents = map[string]map[string]any{}
		}
		for eid, rawSt := range rawEvents {
			if !s.Cat.IsValidStoryEvent(eid) {
				continue
			}
			if stMap, ok := rawSt.(map[string]any); ok {
				clean := map[string]any{}
				if step := strField(stMap, "step"); step != "" {
					clean["step"] = step
				}
				if ch := strField(stMap, "choice"); ch != "" {
					clean["choice"] = ch
				}
				if boolField(stMap, "completed") {
					clean["completed"] = true
				}
				if boolField(stMap, "delivered") {
					clean["delivered"] = true
				}
				rec.StoryEvents[eid] = clean
			}
		}
	}
	if rawRes, ok := p["reserved_items"].(map[string]any); ok {
		cleanRes := map[string]bool{}
		cnt := 0
		for k, v := range rawRes {
			if cnt >= 256 {
				break
			}
			if b, ok := v.(bool); ok && b {
				cleanRes[k] = true
				cnt++
			}
		}
		rec.ReservedItems = cleanRes
	}
	if rawGP, ok := p["greenhouse_plots"].([]any); ok {
		gp := make([]string, 0, min(64, len(rawGP)))
		for i, v := range rawGP {
			if i >= 64 {
				break
			}
			if s, ok := v.(string); ok && s != "" {
				gp = append(gp, s)
			}
		}
		rec.GreenhousePlots = gp
	}
	if rawFR, ok := p["npc_friendship"].(map[string]any); ok {
		if rec.NpcFriendship == nil {
			rec.NpcFriendship = map[string]int{}
		}
		for nid, v := range rawFR {
			if fv, ok := v.(float64); ok && !math.IsNaN(fv) && !math.IsInf(fv, 0) {
				cur := rec.NpcFriendship[nid]
				want := max(0, int(fv))
				if want > cur+5 {
					want = cur + 5
				}
				rec.NpcFriendship[nid] = min(2500, want)
			}
		}
	}
	if rawAff, ok := p["affection"].(float64); ok && !math.IsNaN(rawAff) && !math.IsInf(rawAff, 0) {
		want := max(0, int(rawAff))
		if want > rec.Affection+2 {
			want = rec.Affection + 2
		}
		rec.Affection = min(9999, want)
	}
	if rawAQ, ok := p["active_quests"].([]any); ok {
		rec.ActiveQuests = sanitizeQuests(rawAQ)
	}
	if rawAVQ, ok := p["available_quests"].([]any); ok {
		rec.AvailableQuests = sanitizeQuests(rawAVQ)
	}
	if rawTH, ok := p["total_harvests"].(float64); ok && !math.IsNaN(rawTH) && !math.IsInf(rawTH, 0) {
		want := max(rec.TotalHarvests, int(rawTH))
		if want > rec.TotalHarvests+5 {
			want = rec.TotalHarvests + 5
		}
		rec.TotalHarvests = want
	}
	_ = s.Store.SavePlayer(cl.UID, rec)
}

func sanitizeQuests(raw []any) []map[string]any {
	out := make([]map[string]any, 0, min(24, len(raw)))
	for i, item := range raw {
		if i >= 24 {
			break
		}
		if m, ok := item.(map[string]any); ok {
			out = append(out, m)
		}
	}
	return out
}
