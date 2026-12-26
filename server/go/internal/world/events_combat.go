package world

import (
	"fmt"
	"math"
	"math/rand"
	"sort"
	"time"
)

type Vec2 struct {
	X float64 `json:"x"`
	Y float64 `json:"y"`
}

type Monster struct {
	ID          string         `json:"id"`
	Archetype   string         `json:"archetype"`
	IsBoss      bool           `json:"is_boss"`
	Name        string         `json:"name"`
	Pos         Vec2           `json:"pos"`
	Home        Vec2           `json:"home"`
	HP          int            `json:"hp"`
	MaxHP       int            `json:"max_hp"`
	Alive       bool           `json:"alive"`
	DamageByUID map[string]int `json:"-"`
	PatrolAngle float64        `json:"-"`
}

type LootReward struct {
	Items    map[string]int
	Coins    int
	CombatXP int
}

type MineCombat struct {
	FloorMonsters   map[int]map[string]*Monster
	OreContributors map[string]map[string]int
	rng             *rand.Rand
}

func NewMineCombat() *MineCombat {
	return &MineCombat{
		FloorMonsters:   map[int]map[string]*Monster{},
		OreContributors: map[string]map[string]int{},
		rng:             rand.New(rand.NewSource(time.Now().UnixNano())),
	}
}

func BiomeForFloor(floor int) string {
	if floor >= 31 {
		return "lava"
	}
	if floor >= 16 {
		return "frost"
	}
	return "earth"
}

func (mc *MineCombat) EnsureFloor(floor int, seed int64) map[string]*Monster {
	if existing, ok := mc.FloorMonsters[floor]; ok {
		return existing
	}
	r := rand.New(rand.NewSource(seed ^ 0x5F3759DF))
	biome := BiomeForFloor(floor)
	pool := []string{"slime", "bat", "rock_crab"}
	if biome == "frost" {
		pool = []string{"frost_slime", "bat", "ghost"}
	} else if biome == "lava" {
		pool = []string{"lava_slime", "ghost", "rock_crab"}
	}
	count := 2 + min(4, floor/2)
	mons := map[string]*Monster{}
	for i := 0; i < count; i++ {
		arch := pool[r.Intn(len(pool))]
		hp := 30 + floor*5
		pos := Vec2{X: 80 + r.Float64()*256, Y: 128 + r.Float64()*104}
		id := fmt.Sprintf("m_%d_%d", floor, i)
		mons[id] = &Monster{
			ID: id, Archetype: arch, Name: arch,
			Pos: pos, Home: pos, HP: hp, MaxHP: hp, Alive: true,
			DamageByUID: map[string]int{}, PatrolAngle: r.Float64() * math.Pi * 2,
		}
	}
	if floor >= 5 && floor%5 == 0 {
		bArch, bName := "slime", "翠岩史莱姆王"
		if biome == "frost" {
			bArch, bName = "rock_crab", "冰霜巨蟹领主"
		} else if biome == "lava" {
			bArch, bName = "ghost", "熔岩深渊领主"
		}
		hp := 160 + floor*18
		bid := fmt.Sprintf("boss_%d", floor)
		pos := Vec2{X: 208, Y: 176}
		mons[bid] = &Monster{
			ID: bid, Archetype: bArch, IsBoss: true, Name: bName,
			Pos: pos, Home: pos, HP: hp, MaxHP: hp, Alive: true,
			DamageByUID: map[string]int{},
		}
	}
	mc.FloorMonsters[floor] = mons
	return mons
}

func (mc *MineCombat) HitMonster(floor int, monsterID, attackerUID string, pos Vec2, damage int) (ok bool, killed bool, mon *Monster, rewards map[string]LootReward) {
	mons, exists := mc.FloorMonsters[floor]
	if !exists {
		return false, false, nil, nil
	}
	m, exists := mons[monsterID]
	if !exists || !m.Alive {
		return false, false, nil, nil
	}
	dx := pos.X - m.Pos.X
	dy := pos.Y - m.Pos.Y
	if dx*dx+dy*dy > 76*76*2.5 {
		return false, false, m, nil
	}
	dmg := max(1, min(250, damage))
	m.DamageByUID[attackerUID] += dmg
	m.HP = max(0, m.HP-dmg)
	if m.HP > 0 {
		return true, false, m, nil
	}
	m.Alive = false
	biome := BiomeForFloor(floor)
	rewards = map[string]LootReward{}
	for uid, dealt := range m.DamageByUID {
		if dealt <= 0 {
			continue
		}
		drops := map[string]int{}
		coins, xp := 4, 8
		if m.IsBoss {
			coins, xp = 45, 40
			drops["omni_geode"] = 1
			switch biome {
			case "earth":
				drops["iron_ore"] = 4
				drops["crystal_gem"] = 1
			case "frost":
				drops["gold_ore"] = 4
				drops["crystal_gem"] = 2
			default:
				drops["iridium_ore"] = 3
				drops["crystal_gem"] = 2
			}
		} else {
			item := "copper_ore"
			if biome == "frost" {
				item = "iron_ore"
			} else if biome == "lava" {
				item = "gold_ore"
			}
			drops[item] = 1
		}
		rewards[uid] = LootReward{Items: drops, Coins: coins, CombatXP: xp}
	}
	return true, true, m, rewards
}

func (mc *MineCombat) RecordOreHit(nodeID, uid string) {
	if nodeID == "" || uid == "" {
		return
	}
	if mc.OreContributors[nodeID] == nil {
		mc.OreContributors[nodeID] = map[string]int{}
	}
	mc.OreContributors[nodeID][uid]++
}

func (mc *MineCombat) ConsumeOreParticipants(nodeID, breakerUID string) []string {
	mc.RecordOreHit(nodeID, breakerUID)
	c := mc.OreContributors[nodeID]
	out := make([]string, 0, len(c))
	for uid, hits := range c {
		if hits > 0 {
			out = append(out, uid)
		}
	}
	delete(mc.OreContributors, nodeID)
	return out
}

// ---------------- Public Events: Ski Top-20, Fishing Derby, Festival Board ----------------

type SkiEntry struct {
	UID         string  `json:"uid"`
	DisplayName string  `json:"display_name"`
	TimeSec     float64 `json:"time_sec"`
	DateText    string  `json:"date_text"`
}

type DerbyScore struct {
	UID         string `json:"uid"`
	DisplayName string `json:"display_name"`
	BestCM      int    `json:"best_cm"`
	CatchCount  int    `json:"catch_count"`
	Score       int    `json:"score"`
}

type FestivalEntry struct {
	UID         string `json:"uid"`
	DisplayName string `json:"display_name"`
	Score       int    `json:"score"`
}

type PublicEvents struct {
	SkiLeaderboard []SkiEntry                          `json:"ski_leaderboard"`
	FestivalBoard  map[string]map[string]FestivalEntry `json:"festival_board"`
	DerbyActive    bool                                `json:"-"`
	DerbyEndUnix   int64                               `json:"-"`
	DerbyScores    map[string]*DerbyScore              `json:"-"`
}

func NewPublicEvents() *PublicEvents {
	return &PublicEvents{
		SkiLeaderboard: []SkiEntry{},
		FestivalBoard:  map[string]map[string]FestivalEntry{},
		DerbyScores:    map[string]*DerbyScore{},
	}
}

func (pe *PublicEvents) EnsureMaps() {
	if pe.SkiLeaderboard == nil {
		pe.SkiLeaderboard = []SkiEntry{}
	}
	if pe.FestivalBoard == nil {
		pe.FestivalBoard = map[string]map[string]FestivalEntry{}
	}
	if pe.DerbyScores == nil {
		pe.DerbyScores = map[string]*DerbyScore{}
	}
}

func (pe *PublicEvents) RecordSkiTime(uid, name string, sec float64, dateText string) (bool, int) {
	pe.EnsureMaps()
	if sec < 5.0 || sec > 3600.0 || uid == "" {
		return false, 0
	}
	updated := false
	for i := range pe.SkiLeaderboard {
		if pe.SkiLeaderboard[i].UID == uid {
			if sec < pe.SkiLeaderboard[i].TimeSec {
				pe.SkiLeaderboard[i].TimeSec = sec
				pe.SkiLeaderboard[i].DateText = dateText
			}
			pe.SkiLeaderboard[i].DisplayName = name
			updated = true
			break
		}
	}
	if !updated {
		pe.SkiLeaderboard = append(pe.SkiLeaderboard, SkiEntry{UID: uid, DisplayName: name, TimeSec: sec, DateText: dateText})
	}
	sort.Slice(pe.SkiLeaderboard, func(i, j int) bool { return pe.SkiLeaderboard[i].TimeSec < pe.SkiLeaderboard[j].TimeSec })
	if len(pe.SkiLeaderboard) > 20 {
		pe.SkiLeaderboard = pe.SkiLeaderboard[:20]
	}
	for i, e := range pe.SkiLeaderboard {
		if e.UID == uid {
			return true, i + 1
		}
	}
	return true, 0
}

func (pe *PublicEvents) StartDerby(nowUnix, durationSec int64) bool {
	if pe.DerbyActive {
		return false
	}
	if durationSec <= 0 {
		durationSec = 180
	}
	pe.DerbyActive = true
	pe.DerbyEndUnix = nowUnix + durationSec
	pe.DerbyScores = map[string]*DerbyScore{}
	return true
}

func (pe *PublicEvents) RecordDerbyCatch(uid, name string, cm int, legend bool) {
	if !pe.DerbyActive || uid == "" {
		return
	}
	sc := pe.DerbyScores[uid]
	if sc == nil {
		sc = &DerbyScore{UID: uid, DisplayName: name}
		pe.DerbyScores[uid] = sc
	}
	sc.DisplayName = name
	sc.CatchCount++
	if cm > sc.BestCM {
		sc.BestCM = cm
	}
	bonus := 20
	if legend {
		bonus = 120
	}
	sc.Score += cm + bonus
}

func (pe *PublicEvents) FinishDerbyIfDue(nowUnix int64) (bool, map[string]struct {
	Rank  int
	Coins int
	Items map[string]int
}) {
	if !pe.DerbyActive || nowUnix < pe.DerbyEndUnix {
		return false, nil
	}
	pe.DerbyActive = false
	arr := make([]*DerbyScore, 0, len(pe.DerbyScores))
	for _, s := range pe.DerbyScores {
		arr = append(arr, s)
	}
	sort.Slice(arr, func(i, j int) bool { return arr[i].Score > arr[j].Score })
	rewards := map[string]struct {
		Rank  int
		Coins int
		Items map[string]int
	}{}
	for i, s := range arr {
		coins := 40
		items := map[string]int{"bait": 3}
		switch i {
		case 0:
			coins = 300
			items = map[string]int{"festival_trophy": 1}
		case 1:
			coins = 180
		case 2:
			coins = 100
		}
		rewards[s.UID] = struct {
			Rank  int
			Coins int
			Items map[string]int
		}{Rank: i + 1, Coins: coins, Items: items}
	}
	pe.DerbyScores = map[string]*DerbyScore{}
	return true, rewards
}

func (pe *PublicEvents) SubmitFestivalScore(festKey, uid, name string, score int) {
	pe.EnsureMaps()
	if pe.FestivalBoard[festKey] == nil {
		pe.FestivalBoard[festKey] = map[string]FestivalEntry{}
	}
	prev := pe.FestivalBoard[festKey][uid]
	if score > prev.Score {
		pe.FestivalBoard[festKey][uid] = FestivalEntry{UID: uid, DisplayName: name, Score: score}
	}
}
