package server

import (
	"encoding/json"
	"fmt"
	"log"
	"math/rand"
	"net/http"
	"runtime"
	"strings"
	"sync"
	"sync/atomic"
	"time"

	"github.com/gorilla/websocket"

	"cozyzone-server/internal/catalog"
	"cozyzone-server/internal/claimbox"
	"cozyzone-server/internal/farm"
	"cozyzone-server/internal/market"
	"cozyzone-server/internal/social"
	"cozyzone-server/internal/store"
	"cozyzone-server/internal/world"
)

const (
	MaxOfflineDaysCap    = 3
	SecondsPerOfflineDay = 3600
	DefaultMaxPlayers    = 200
	ProtocolVersion      = 1
	ServerVersion        = "0.8.0"
)

type WorldState struct {
	CurrentYear           int            `json:"current_year"`
	CurrentSeason         string         `json:"current_season"`
	CurrentDay            int            `json:"current_day"`
	ClockMinutes          int            `json:"clock_minutes"`
	CurrentWeather        string         `json:"current_weather"`
	MineDeepest           int            `json:"mine_deepest"`
	PublicFacilities      map[string]any `json:"public_facilities,omitempty"`
	ServerEmptySinceUnix  int64          `json:"server_empty_since_unix"`
	ServerOfflineDaysDone int            `json:"server_offline_days_settled"`
	ServerFestivalPaused  bool           `json:"server_festival_paused"`
}

type PlayerRecord struct {
	PlayerUID               string                    `json:"player_uid"`
	AuthToken               string                    `json:"auth_token"`
	FriendCode              string                    `json:"friend_code"`
	PlayerName              string                    `json:"player_name"`
	PlayerGender            string                    `json:"player_gender"`
	PlayerOutfitStyle       string                    `json:"player_outfit_style"`
	PlayerHairStyle         string                    `json:"player_hair_style"`
	CurrentSceneID          string                    `json:"current_scene_id"`
	CurrentFarmOwnerUID     string                    `json:"current_farm_owner_uid"`
	MineFloor               int                       `json:"mine_floor"`
	Coins                   int                       `json:"coins"`
	Energy                  float64                   `json:"energy"`
	MaxEnergy               float64                   `json:"max_energy"`
	Health                  float64                   `json:"health"`
	MaxHealth               float64                   `json:"max_health"`
	Fullness                float64                   `json:"fullness"`
	Inventory               map[string]int            `json:"inventory"`
	Skills                  map[string]int            `json:"skills"`
	ClaimBox                []claimbox.Entry          `json:"claim_box"`
	PersonalGatherCooldowns map[string]int64          `json:"personal_gather_cooldowns"`
	PersonalPickedFlowers   map[string]bool           `json:"personal_picked_flowers"`
	PersonalOpenedChests    map[string]bool           `json:"personal_opened_chests"`
	ShippingBin             map[string]int            `json:"shipping_bin,omitempty"`
	NpcFriendship           map[string]int            `json:"npc_friendship,omitempty"`
	NpcGiftsToday           map[string]bool           `json:"npc_gifts_today,omitempty"`
	FestivalClaims          map[string]bool           `json:"festival_claims,omitempty"`
	StoryEvents             map[string]map[string]any `json:"story_events,omitempty"`
	PersonalStoryFlags      map[string]bool           `json:"personal_story_flags,omitempty"`
	RewardedEvents          map[string]bool           `json:"rewarded_events,omitempty"`
	OwnedTools              []string                  `json:"owned_tools,omitempty"`
	ToolLevels              map[string]int            `json:"tool_levels,omitempty"`
	UnlockedRecipes         []string                  `json:"unlocked_recipes,omitempty"`
	ActiveQuests            []map[string]any          `json:"active_quests,omitempty"`
	AvailableQuests         []map[string]any          `json:"available_quests,omitempty"`
	ReservedItems           map[string]bool           `json:"reserved_items,omitempty"`
	GreenhousePlots         []string                  `json:"greenhouse_plots,omitempty"`
	GreenhouseBonusSlots    int                       `json:"greenhouse_bonus_slots,omitempty"`
	HotbarIDs               []string                  `json:"hotbar_ids,omitempty"`
	ActiveTool              string                    `json:"active_tool,omitempty"`
	Affection               int                       `json:"affection,omitempty"`
	TotalShippedGold        int                       `json:"total_shipped_gold,omitempty"`
	TotalHarvests           int                       `json:"total_harvests,omitempty"`
	TotalCookedDishes       int                       `json:"total_cooked_dishes,omitempty"`
	TotalCraftedItems       int                       `json:"total_crafted_items,omitempty"`
}

type LiveState struct {
	X         float64 `json:"x"`
	Y         float64 `json:"y"`
	DirIdx    int     `json:"dir_idx"`
	AnimIdx   int     `json:"anim_idx"`
	StateBits int     `json:"state_bits"`
}

type Envelope struct {
	Type    string         `json:"t"`
	Payload map[string]any `json:"d,omitempty"`
}

type Client struct {
	PeerID          int64
	UID             string
	ZoneKey         string
	FarmOwner       string
	Live            LiveState
	LastStateMs     int64
	SpeedViolations int
	Limiter         *RateLimiter
	Rec             *PlayerRecord
	conn            *websocket.Conn
	sendCh          chan []byte
}

type Server struct {
	mu         sync.Mutex
	Cat        *catalog.Catalog
	Store      *store.DiskStore
	World      WorldState
	Social     *social.Service
	Farm       *farm.Service
	MineCombat *world.MineCombat
	Events     *world.PublicEvents
	Market     *market.Service

	Password          string
	MaxPlayers        int
	Clients           map[int64]*Client
	PeerByUID         map[string]int64
	AntiCheatBlocks   atomic.Int64
	peerSeq           atomic.Int64
	lastClockTickUnix int64
	rng               *rand.Rand
	upgrader          websocket.Upgrader
	startedAt         time.Time
}

func New(saveDir, password string, maxPlayers int) (*Server, error) {
	cat, err := catalog.Load()
	if err != nil {
		return nil, err
	}
	st, err := store.New(saveDir)
	if err != nil {
		return nil, err
	}
	if maxPlayers <= 0 {
		maxPlayers = DefaultMaxPlayers
	}
	srv := &Server{
		Cat:        cat,
		Store:      st,
		World:      WorldState{CurrentYear: 1, CurrentSeason: "spring", CurrentDay: 1, ClockMinutes: cat.ClockStartMinutes, CurrentWeather: "sunny", MineDeepest: 1, PublicFacilities: map[string]any{}},
		Social:     social.New(),
		Farm:       farm.New(),
		MineCombat: world.NewMineCombat(),
		Events:     world.NewPublicEvents(),
		Market:     market.New(),
		Password:   password,
		MaxPlayers: maxPlayers,
		Clients:    map[int64]*Client{},
		PeerByUID:  map[string]int64{},
		rng:        rand.New(rand.NewSource(time.Now().UnixNano())),
		upgrader:   websocket.Upgrader{CheckOrigin: func(r *http.Request) bool { return true }},
		startedAt:  time.Now(),
	}
	_, _ = st.LoadWorld(&srv.World)
	if srv.World.PublicFacilities == nil {
		srv.World.PublicFacilities = map[string]any{}
	}
	_, _ = st.LoadSocial(srv.Social)
	srv.Social.EnsureMaps()
	_, _ = st.LoadMarket(srv.Market)
	srv.Market.EnsureMaps()
	_, _ = st.LoadEvents(srv.Events)
	srv.Events.EnsureMaps()
	return srv, nil
}

func (s *Server) defaultPlayer(uid, token, name, gender, outfit, hair string) *PlayerRecord {
	inv := map[string]int{}
	for k, v := range s.Cat.DefaultInventory {
		inv[k] = v
	}
	inv["carrot_seed"] = 15
	inv["wood"] = 5
	inv["honey_pastry"] = 3
	if gender != "girl" {
		gender = "boy"
	}
	if outfit != "sunnyside" {
		outfit = "classic"
	}
	if hair == "" {
		hair = "curlyhair"
	}
	return &PlayerRecord{
		PlayerUID:               uid,
		AuthToken:               token,
		PlayerName:              name,
		PlayerGender:            gender,
		PlayerOutfitStyle:       outfit,
		PlayerHairStyle:         hair,
		CurrentSceneID:          "cottage_yard",
		CurrentFarmOwnerUID:     uid,
		MineFloor:               1,
		Coins:                   50,
		Energy:                  270,
		MaxEnergy:               270,
		Health:                  100,
		MaxHealth:               100,
		Fullness:                100,
		Inventory:               inv,
		Skills:                  map[string]int{"farming": 0, "mining": 0, "foraging": 0, "fishing": 0, "combat": 0},
		ClaimBox:                []claimbox.Entry{},
		PersonalGatherCooldowns: map[string]int64{},
		PersonalPickedFlowers:   map[string]bool{},
		PersonalOpenedChests:    map[string]bool{},
		StoryEvents:             map[string]map[string]any{},
		PersonalStoryFlags:      map[string]bool{"intro_seen": true},
		RewardedEvents:          map[string]bool{},
		OwnedTools:              []string{"seed", "water", "harvest"},
		ToolLevels:              map[string]int{"axe": 0, "pickaxe": 0, "water": 0, "rod": 0, "shovel": 0, "sword": 0},
		UnlockedRecipes:         []string{"fried_egg", "mushroom_stew", "honey_pastry", "floral_tea", "triple_espresso", "spicy_eel", "seafoam_pudding", "miners_treat"},
		ReservedItems:           map[string]bool{},
		GreenhousePlots:         []string{},
		ActiveTool:              "seed",
	}
}

func (s *Server) GetOrLoadFarmLocked(ownerUID string) *farm.Farm {
	if f, ok := s.Farm.Farms[ownerUID]; ok {
		f.EnsureMaps()
		return f
	}
	f := farm.DefaultFarm(ownerUID)
	_, _ = s.Store.LoadFarm(ownerUID, f)
	f.OwnerUID = ownerUID
	f.EnsureMaps()
	s.Farm.Farms[ownerUID] = f
	return f
}

func (s *Server) DepositClaimBoxLocked(targetUID, source, note string, coins int, items map[string]int) {
	entry := claimbox.NewEntry(source, note, coins, items)
	if pid, online := s.PeerByUID[targetUID]; online {
		if cl, ok := s.Clients[pid]; ok && cl.Rec != nil {
			cl.Rec.ClaimBox = append(cl.Rec.ClaimBox, entry)
			_ = s.Store.SavePlayer(targetUID, cl.Rec)
			s.sendLocked(cl, "claim_box_sync", map[string]any{"entries": cl.Rec.ClaimBox})
			return
		}
	}
	var off PlayerRecord
	if ok, _ := s.Store.LoadPlayer(targetUID, &off); ok {
		off.ClaimBox = append(off.ClaimBox, entry)
		_ = s.Store.SavePlayer(targetUID, &off)
	}
}

// ---------------- M3: Empty-Server Slow Time & Festival Pause ----------------

func (s *Server) MarkEmptyNow(nowUnix int64) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.markEmptyLocked(nowUnix)
}

func (s *Server) markEmptyLocked(nowUnix int64) {
	if len(s.Clients) > 0 {
		return
	}
	if s.World.ServerEmptySinceUnix <= 0 {
		s.World.ServerEmptySinceUnix = nowUnix
		s.World.ServerOfflineDaysDone = 0
		s.World.ServerFestivalPaused = s.Cat.IsFestivalDay(s.World.CurrentSeason, s.World.CurrentDay)
		_ = s.Store.SaveWorld(&s.World)
	}
}

func (s *Server) CatchupEmptyOfflineTime(nowUnix int64, playerReturning bool) int {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.catchupEmptyLocked(nowUnix, playerReturning)
}

func (s *Server) catchupEmptyLocked(nowUnix int64, playerReturning bool) int {
	if s.World.ServerEmptySinceUnix <= 0 {
		return 0
	}
	elapsed := max(int64(0), nowUnix-s.World.ServerEmptySinceUnix)
	targetDays := min(MaxOfflineDaysCap, int(elapsed/SecondsPerOfflineDay))
	toSettle := max(0, targetDays-s.World.ServerOfflineDaysDone)
	if toSettle > 0 {
		for i := 0; i < toSettle; i++ {
			if !s.World.ServerFestivalPaused {
				if s.Cat.IsFestivalDay(s.World.CurrentSeason, s.World.CurrentDay) {
					// Already left mid-festival -> preserve exact clock_minutes!
					s.World.ServerFestivalPaused = true
				} else {
					y, sea, d := s.Cat.NextDate(s.World.CurrentYear, s.World.CurrentSeason, s.World.CurrentDay)
					s.World.CurrentYear, s.World.CurrentSeason, s.World.CurrentDay = y, sea, d
					s.World.ClockMinutes = s.Cat.ClockStartMinutes
					if s.Cat.IsFestivalDay(sea, d) {
						s.World.ServerFestivalPaused = true
					}
				}
			}
			// Private farms continue settling daily up to the shared 3-day cap!
			s.settleAllFarmsLocked()
			s.World.ServerOfflineDaysDone++
		}
		_ = s.Store.SaveWorld(&s.World)
	}
	if playerReturning {
		s.World.ServerEmptySinceUnix = 0
		s.World.ServerOfflineDaysDone = 0
		s.World.ServerFestivalPaused = false
		_ = s.Store.SaveWorld(&s.World)
	}
	return toSettle
}

func (s *Server) settleAllFarmsLocked() {
	uids := map[string]bool{}
	for _, u := range s.Store.ListFarmUIDs() {
		uids[u] = true
	}
	for u := range s.Farm.Farms {
		uids[u] = true
	}
	for u := range uids {
		f := s.GetOrLoadFarmLocked(u)
		_, ownerOnline := s.PeerByUID[u]
		farm.SettleDay(f, s.Cat, s.World.CurrentSeason, s.World.CurrentWeather, !ownerOnline, s.rng)
		_ = s.Store.SaveFarm(u, f)
	}
}

// ---------------- Networking & HTTP Endpoints ----------------

func (s *Server) sendLocked(cl *Client, msgType string, data map[string]any) {
	if cl == nil || cl.sendCh == nil {
		return
	}
	b, err := json.Marshal(Envelope{Type: msgType, Payload: data})
	if err != nil {
		return
	}
	select {
	case cl.sendCh <- b:
	default:
	}
}

func (s *Server) peersShareZone(a, b *Client) bool {
	if a.ZoneKey != b.ZoneKey {
		return false
	}
	if a.ZoneKey == "cottage_yard" || a.ZoneKey == "cottage_interior" {
		return a.FarmOwner == b.FarmOwner
	}
	return true
}

func (s *Server) avatarState(cl *Client) map[string]any {
	return map[string]any{
		"peer_id":             cl.PeerID,
		"player_uid":          cl.UID,
		"friend_code":         cl.Rec.FriendCode,
		"player_name":         cl.Rec.PlayerName,
		"player_gender":       cl.Rec.PlayerGender,
		"player_outfit_style": cl.Rec.PlayerOutfitStyle,
		"player_hair_style":   cl.Rec.PlayerHairStyle,
		"x":                   cl.Live.X,
		"y":                   cl.Live.Y,
		"dir_idx":             cl.Live.DirIdx,
		"anim_idx":            cl.Live.AnimIdx,
		"state_bits":          cl.Live.StateBits,
	}
}

func (s *Server) onlineUIDSetLocked() map[string]bool {
	out := make(map[string]bool, len(s.PeerByUID))
	for uid := range s.PeerByUID {
		out[uid] = true
	}
	return out
}

func (s *Server) buildFarmViewLocked(f *farm.Farm, viewerUID string) map[string]any {
	isOwner := viewerUID == f.OwnerUID
	perms := f.GetPerms(viewerUID)
	if isOwner {
		perms = farm.FriendPerms{CanVisit: true, CanWater: true, CanPlant: true, CanHarvest: true, CanDecorate: true, AllowOffline: true}
	}
	view := map[string]any{
		"owner_uid":        f.OwnerUID,
		"owner_name":       s.Social.DisplayName(f.OwnerUID),
		"is_owner":         isOwner,
		"perms":            perms,
		"farm_plots":       f.FarmPlots,
		"tilled_plots":     f.TilledPlots,
		"plot_fertilizers": f.PlotFertilizers,
		"placed_machines":  f.PlacedMachines,
		"farmhouse_level":  f.FarmhouseLevel,
		"farm_buildings":   f.FarmBuildings,
	}
	if isOwner {
		view["access"] = f.Access
		view["friend_perms"] = f.FriendPerms
		view["harvest_rules"] = f.HarvestRules
	}
	return view
}

func (s *Server) liquidatePairLocked(ownerUID, friendUID string) {
	f := s.GetOrLoadFarmLocked(ownerUID)
	liq := s.Farm.ExecuteLiquidation(f, friendUID)
	_ = s.Store.SaveFarm(ownerUID, f)
	if !liq.HasItems {
		return
	}
	if len(liq.OwnerItems) > 0 {
		s.DepositClaimBoxLocked(ownerUID, "chest_liquidation", fmt.Sprintf("与 %s 的共享仓库清算退回", s.Social.DisplayName(friendUID)), 0, liq.OwnerItems)
	}
	if len(liq.FriendItems) > 0 {
		s.DepositClaimBoxLocked(friendUID, "chest_liquidation", fmt.Sprintf("与 %s 的共享仓库清算退回", s.Social.DisplayName(ownerUID)), 0, liq.FriendItems)
	}
}

func (s *Server) evictUnauthorizedLocked(f *farm.Farm) {
	_, ownerOnline := s.PeerByUID[f.OwnerUID]
	nowMs := time.Now().UnixMilli()
	for pid, cl := range s.Clients {
		if cl.FarmOwner != f.OwnerUID || cl.UID == f.OwnerUID {
			continue
		}
		ok, _, _ := s.Farm.CanEnter(f, cl.UID, s.Social.AreFriends(cl.UID, f.OwnerUID), ownerOnline)
		if !ok && !s.Farm.IsEvicting(pid) {
			s.Farm.StartEviction(pid, f.OwnerUID, cl.UID, nowMs)
			s.sendLocked(cl, "farm_eviction_start", map[string]any{
				"owner_uid": f.OwnerUID,
				"seconds":   float64(farm.EvictionDurationMs) / 1000.0,
			})
		}
	}
}

func (s *Server) HandleWS(w http.ResponseWriter, r *http.Request) {
	conn, err := s.upgrader.Upgrade(w, r, nil)
	if err != nil {
		return
	}
	conn.SetReadLimit(MaxWSMessageBytes)
	pid := s.peerSeq.Add(1)
	cl := &Client{
		PeerID:  pid,
		Limiter: NewRateLimiter(),
		conn:    conn,
		sendCh:  make(chan []byte, 128),
		Live:    LiveState{X: 240, Y: 190},
	}

	// Writer goroutine
	go func() {
		defer conn.Close()
		for msg := range cl.sendCh {
			_ = conn.SetWriteDeadline(time.Now().Add(10 * time.Second))
			if err := conn.WriteMessage(websocket.TextMessage, msg); err != nil {
				return
			}
		}
	}()

	defer s.handleDisconnect(cl)
	for {
		_, raw, err := conn.ReadMessage()
		if err != nil {
			return
		}
		var env Envelope
		if err := json.Unmarshal(raw, &env); err != nil {
			continue
		}
		s.handleMessage(cl, env)
	}
}

func (s *Server) handleDisconnect(cl *Client) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if _, registered := s.Clients[cl.PeerID]; registered {
		// Cancel active face-to-face trade
		if ft := s.Market.FindTradeForPeer(cl.PeerID); ft != nil {
			cancelled := s.Market.CancelFaceTrade(ft.TradeID)
			s.pushFaceTradeLocked(cancelled)
		}
		// Disconnect during 10s eviction -> return straight home on reconnect!
		if s.Farm.IsEvicting(cl.PeerID) && cl.Rec != nil {
			cl.Rec.CurrentFarmOwnerUID = cl.UID
			cl.Rec.CurrentSceneID = "cottage_yard"
			s.Farm.CancelEviction(cl.PeerID)
		}
		if cl.Rec != nil {
			_ = s.Store.SavePlayer(cl.UID, cl.Rec)
		}
		for _, other := range s.Clients {
			if other.PeerID != cl.PeerID && s.peersShareZone(other, cl) {
				s.sendLocked(other, "peer_left", map[string]any{"peer_id": cl.PeerID})
			}
		}
		delete(s.Clients, cl.PeerID)
		if s.PeerByUID[cl.UID] == cl.PeerID {
			delete(s.PeerByUID, cl.UID)
		}
		for _, other := range s.Clients {
			s.sendLocked(other, "online_count", map[string]any{"count": len(s.Clients)})
		}
		if len(s.Clients) == 0 {
			s.markEmptyLocked(time.Now().Unix())
		}
		log.Printf("[GoServer] Peer %d (%s) disconnected (online=%d)", cl.PeerID, cl.UID, len(s.Clients))
	}
	close(cl.sendCh)
}

func strField(d map[string]any, k string) string {
	if v, ok := d[k]; ok && v != nil {
		if s, ok := v.(string); ok {
			return s
		}
		return fmt.Sprint(v)
	}
	return ""
}

func intField(d map[string]any, k string, def int) int {
	v, ok := d[k]
	if !ok || v == nil {
		return def
	}
	switch n := v.(type) {
	case float64:
		return int(n)
	case int:
		return n
	default:
		return def
	}
}

func floatField(d map[string]any, k string, def float64) float64 {
	v, ok := d[k]
	if !ok || v == nil {
		return def
	}
	if f, ok := v.(float64); ok {
		return f
	}
	return def
}

func boolField(d map[string]any, k string) bool {
	if v, ok := d[k]; ok {
		if b, ok := v.(bool); ok {
			return b
		}
	}
	return false
}

func (s *Server) pushFaceTradeLocked(ft *market.FaceTrade) {
	if ft == nil {
		return
	}
	b, _ := json.Marshal(ft)
	var m map[string]any
	_ = json.Unmarshal(b, &m)
	for _, pid := range []int64{ft.PeerA, ft.PeerB} {
		if cl, ok := s.Clients[pid]; ok {
			s.sendLocked(cl, "face_trade_sync", map[string]any{"session": m})
		}
	}
}

func (s *Server) handleMessage(cl *Client, env Envelope) {
	s.mu.Lock()
	defer s.mu.Unlock()
	d := env.Payload
	if d == nil {
		d = map[string]any{}
	}

	if env.Type == "hello" {
		s.handleHelloLocked(cl, d)
		return
	}
	if cl.Rec == nil {
		return
	}
	nowMs := time.Now().UnixMilli()
	if cl.Limiter == nil {
		cl.Limiter = NewRateLimiter()
	}
	if env.Type != "player_state" && !cl.Limiter.Allow("general", nowMs, 10_000, 120) {
		s.AntiCheatBlocks.Add(1)
		return
	}

	switch env.Type {
	case "enter_zone":
		scene := strField(d, "scene_id")
		if scene == "" {
			return
		}
		for _, other := range s.Clients {
			if other.PeerID != cl.PeerID && s.peersShareZone(other, cl) {
				s.sendLocked(other, "peer_left", map[string]any{"peer_id": cl.PeerID})
			}
		}
		cl.Rec.CurrentSceneID = scene
		fl := intField(d, "floor_num", 1)
		cl.ZoneKey = scene
		if scene == "mine" {
			// Anti-jump guard: cannot jump deeper than MineDeepest + 1!
			reqFl := max(1, min(MaxMineFloorNum, fl))
			allowedFl := min(reqFl, max(1, s.World.MineDeepest)+1)
			if allowedFl != reqFl {
				s.AntiCheatBlocks.Add(1)
			}
			cl.Rec.MineFloor = allowedFl
			if allowedFl > s.World.MineDeepest {
				s.World.MineDeepest = allowedFl
			}
			cl.ZoneKey = fmt.Sprintf("mine:%d", cl.Rec.MineFloor)
		}
		if scene == "cottage_yard" || scene == "cottage_interior" {
			owner := cl.FarmOwner
			if owner == "" {
				owner = cl.UID
			}
			f := s.GetOrLoadFarmLocked(owner)
			_, ownerOnline := s.PeerByUID[owner]
			ok, _, _ := s.Farm.CanEnter(f, cl.UID, s.Social.AreFriends(cl.UID, owner), ownerOnline)
			if !ok {
				owner = cl.UID
				f = s.GetOrLoadFarmLocked(owner)
			}
			cl.FarmOwner = owner
			cl.Rec.CurrentFarmOwnerUID = owner
			s.sendLocked(cl, "private_farm_sync", map[string]any{
				"owner_uid":    owner,
				"farm_view":    s.buildFarmViewLocked(f, cl.UID),
				"switch_scene": false,
			})
		} else {
			cl.FarmOwner = ""
			s.Farm.CancelEviction(cl.PeerID)
		}
		cx, cy := ClampWorldPos(floatField(d, "x", 240), floatField(d, "y", 190))
		cl.Live.X, cl.Live.Y = cx, cy
		cl.LastStateMs = nowMs
		peers := []map[string]any{}
		for _, other := range s.Clients {
			if other.PeerID != cl.PeerID && s.peersShareZone(other, cl) {
				peers = append(peers, s.avatarState(other))
				s.sendLocked(other, "peer_joined", map[string]any{"peer_id": cl.PeerID, "avatar": s.avatarState(cl)})
			}
		}
		s.sendLocked(cl, "zone_snapshot", map[string]any{"zone_key": cl.ZoneKey, "peers": peers})
		if scene == "mine" {
			mons := s.MineCombat.EnsureFloor(cl.Rec.MineFloor, int64(cl.Rec.MineFloor*997+s.World.CurrentDay))
			s.sendLocked(cl, "mine_monsters_state", map[string]any{"floor": cl.Rec.MineFloor, "monsters": s.serializeMonsters(mons)})
		}

	case "player_state":
		nx, ny, allowRelay, violated := ValidateMove(
			cl.Live.X, cl.Live.Y, cl.LastStateMs,
			floatField(d, "x", cl.Live.X), floatField(d, "y", cl.Live.Y),
			nowMs,
		)
		if !allowRelay {
			return
		}
		if violated {
			cl.SpeedViolations++
			s.AntiCheatBlocks.Add(1)
		}
		cl.LastStateMs = nowMs
		cl.Live.X, cl.Live.Y = nx, ny
		cl.Live.DirIdx = intField(d, "dir_idx", cl.Live.DirIdx)
		cl.Live.AnimIdx = intField(d, "anim_idx", cl.Live.AnimIdx)
		cl.Live.StateBits = intField(d, "state_bits", cl.Live.StateBits)
		for _, other := range s.Clients {
			if other.PeerID != cl.PeerID && s.peersShareZone(other, cl) {
				s.sendLocked(other, "remote_state", map[string]any{
					"peer_id": cl.PeerID, "x": cl.Live.X, "y": cl.Live.Y,
					"dir_idx": cl.Live.DirIdx, "anim_idx": cl.Live.AnimIdx, "state_bits": cl.Live.StateBits,
				})
			}
		}

	case "tool_swing":
		// Cosmetic only. Farm actions still require their own permission checks.
		tool := strField(d, "tool_id")
		switch tool {
		case "seed", "water", "harvest", "axe", "pickaxe", "shovel", "rod", "sword", "hammer":
		default:
			return
		}
		x, y := floatField(d, "x", 1), floatField(d, "y", 0)
		if cl.ZoneKey == "" || !(x >= -1 && x <= 1 && y >= -1 && y <= 1) {
			return
		}
		if !cl.Limiter.Allow("tool_swing", nowMs, 10_000, 40) {
			return
		}
		for _, other := range s.Clients {
			if other.PeerID != cl.PeerID && s.peersShareZone(other, cl) {
				s.sendLocked(other, "remote_tool_swing", map[string]any{
					"peer_id": cl.PeerID, "tool_id": tool, "x": x, "y": y,
				})
			}
		}

	case "chat":
		if !cl.Limiter.Allow("chat", nowMs, ChatCooldownMs, 1) {
			s.AntiCheatBlocks.Add(1)
			return
		}
		txt := SanitizeChat(strField(d, "text"))
		if txt == "" {
			return
		}
		for _, other := range s.Clients {
			s.sendLocked(other, "chat", map[string]any{
				"peer_id": cl.PeerID, "name": cl.Rec.PlayerName, "text": txt, "zone_key": cl.ZoneKey,
			})
		}

	case "lookup_player":
		if !cl.Limiter.Allow("lookup", nowMs, 10_000, 15) {
			s.AntiCheatBlocks.Add(1)
			return
		}
		cards := s.Social.Lookup(cl.UID, strField(d, "query_type"), strField(d, "value"), s.onlineUIDSetLocked())
		s.sendLocked(cl, "lookup_result", map[string]any{"cards": cards})

	case "gather_complete":
		if !cl.Limiter.Allow("reward", nowMs, 10_000, 24) {
			s.AntiCheatBlocks.Add(1)
			return
		}
		nodeID := strField(d, "node_id")
		sceneID := cl.Rec.CurrentSceneID
		if !s.Cat.IsNodeAllowed(sceneID, nodeID, "gather", cl.Rec.MineFloor) {
			s.AntiCheatBlocks.Add(1)
			return
		}
		kind := s.Cat.NodeKind(sceneID, nodeID)
		if kind == "" {
			kind = strField(d, "kind")
		}
		rewardItem := strField(d, "reward_item")
		if !s.Cat.IsValidItem(rewardItem) {
			s.AntiCheatBlocks.Add(1)
			return
		}
		amt := max(1, min(6, intField(d, "reward_amount", 1)))
		cdSec := int64(max(5, min(300, intField(d, "cooldown_sec", 45))))
		nowUnix := time.Now().Unix()
		if cl.Rec.PersonalGatherCooldowns == nil {
			cl.Rec.PersonalGatherCooldowns = map[string]int64{}
		}
		if exp := cl.Rec.PersonalGatherCooldowns[nodeID]; exp > nowUnix {
			s.AntiCheatBlocks.Add(1)
			s.sendLocked(cl, "player_delta", map[string]any{"_toast": fmt.Sprintf("该资源正在恢复，还需 %d 秒", exp-nowUnix)})
			return
		}
		if kind == "ore" {
			// Co-op rare ore: reward ALL actual hitters, bystanders get 0!
			participants := s.MineCombat.ConsumeOreParticipants(nodeID, cl.UID)
			for _, puid := range participants {
				if ppid, on := s.PeerByUID[puid]; on {
					if pcl, ok := s.Clients[ppid]; ok && pcl.Rec != nil {
						if pcl.Rec.PersonalGatherCooldowns == nil {
							pcl.Rec.PersonalGatherCooldowns = map[string]int64{}
						}
						pcl.Rec.PersonalGatherCooldowns[nodeID] = nowUnix + cdSec
						pcl.Rec.Inventory[rewardItem] += amt
						pcl.Rec.Skills["mining"] += 4
						s.sendLocked(pcl, "player_delta", map[string]any{
							"inventory_items": map[string]int{rewardItem: pcl.Rec.Inventory[rewardItem]},
							"_toast":          fmt.Sprintf("合作采矿成功：%s +%d", s.Cat.ItemName(rewardItem), amt),
						})
					}
				}
			}
			return
		}
		// Personal resources (fish_spot, tree, forage, dig, bramble): independent per player!
		cl.Rec.PersonalGatherCooldowns[nodeID] = nowUnix + cdSec
		cl.Rec.Inventory[rewardItem] += amt
		s.sendLocked(cl, "player_delta", map[string]any{
			"inventory_items": map[string]int{rewardItem: cl.Rec.Inventory[rewardItem]},
			"_toast":          fmt.Sprintf("获得：%s +%d", s.Cat.ItemName(rewardItem), amt),
		})

	case "pick_flower":
		if !cl.Limiter.Allow("reward", nowMs, 10_000, 24) {
			s.AntiCheatBlocks.Add(1)
			return
		}
		fid := strField(d, "flower_id")
		if !s.Cat.IsNodeAllowed(cl.Rec.CurrentSceneID, fid, "flowers", cl.Rec.MineFloor) {
			s.AntiCheatBlocks.Add(1)
			return
		}
		if cl.Rec.PersonalPickedFlowers == nil {
			cl.Rec.PersonalPickedFlowers = map[string]bool{}
		}
		if cl.Rec.PersonalPickedFlowers[fid] {
			return
		}
		cl.Rec.PersonalPickedFlowers[fid] = true
		cl.Rec.Inventory["wildflower"]++
		cl.Rec.Skills["foraging"] += 3
		s.sendLocked(cl, "player_delta", map[string]any{
			"inventory_items": map[string]int{"wildflower": cl.Rec.Inventory["wildflower"]},
			"_toast":          "采摘山野花 +1",
		})

	case "open_chest":
		if !cl.Limiter.Allow("reward", nowMs, 10_000, 24) {
			s.AntiCheatBlocks.Add(1)
			return
		}
		cid := strField(d, "chest_id")
		if !s.Cat.IsNodeAllowed(cl.Rec.CurrentSceneID, cid, "chests", cl.Rec.MineFloor) {
			s.AntiCheatBlocks.Add(1)
			return
		}
		if cl.Rec.PersonalOpenedChests == nil {
			cl.Rec.PersonalOpenedChests = map[string]bool{}
		}
		if cl.Rec.PersonalOpenedChests[cid] {
			s.sendLocked(cl, "player_delta", map[string]any{"_toast": "你已经领取过这个公共宝箱了"})
			return
		}
		rewardItem := strField(d, "reward_item")
		if !s.Cat.IsValidItem(rewardItem) {
			rewardItem = "crystal_gem"
		}
		amt := max(1, min(5, intField(d, "reward_amount", 1)))
		coins := max(0, min(100, intField(d, "reward_coins", 25)))
		cl.Rec.PersonalOpenedChests[cid] = true
		cl.Rec.Inventory[rewardItem] += amt
		cl.Rec.Coins += coins
		_ = s.Store.SavePlayer(cl.UID, cl.Rec)
		s.sendLocked(cl, "player_delta", map[string]any{
			"coins":           cl.Rec.Coins,
			"inventory_items": map[string]int{rewardItem: cl.Rec.Inventory[rewardItem]},
			"_toast":          fmt.Sprintf("开启公共宝箱：%s +%d · 金币 +%d", s.Cat.ItemName(rewardItem), amt, coins),
		})

	case "ore_hit":
		nodeID := strField(d, "node_id")
		if s.Cat.IsNodeAllowed(cl.Rec.CurrentSceneID, nodeID, "gather", cl.Rec.MineFloor) {
			s.MineCombat.RecordOreHit(nodeID, cl.UID)
		}

	case "mine_hit_monster":
		if !cl.Limiter.Allow("reward", nowMs, 10_000, 40) {
			s.AntiCheatBlocks.Add(1)
			return
		}
		fl := intField(d, "floor_num", cl.Rec.MineFloor)
		if cl.Rec.CurrentSceneID != "mine" || fl != cl.Rec.MineFloor {
			s.AntiCheatBlocks.Add(1)
			return
		}
		mid := strField(d, "monster_id")
		dmg := intField(d, "damage", 10)
		s.MineCombat.EnsureFloor(fl, int64(fl*997+s.World.CurrentDay))
		ok, killed, mon, rewards := s.MineCombat.HitMonster(fl, mid, cl.UID, world.Vec2{X: cl.Live.X, Y: cl.Live.Y}, dmg)
		if !ok {
			return
		}
		if killed {
			for puid, rw := range rewards {
				if ppid, on := s.PeerByUID[puid]; on {
					if pcl, exists := s.Clients[ppid]; exists && pcl.Rec != nil {
						invD := map[string]int{}
						for ik, iv := range rw.Items {
							pcl.Rec.Inventory[ik] += iv
							invD[ik] = pcl.Rec.Inventory[ik]
						}
						pcl.Rec.Coins += rw.Coins
						pcl.Rec.Skills["combat"] += rw.CombatXP
						tag := "击败矿洞怪物！"
						if mon != nil && mon.IsBoss {
							tag = fmt.Sprintf("击败首领 %s！", mon.Name)
						}
						s.sendLocked(pcl, "player_delta", map[string]any{
							"coins":           pcl.Rec.Coins,
							"inventory_items": invD,
							"_toast":          fmt.Sprintf("%s 获得独立掉落与金币 +%d", tag, rw.Coins),
						})
					}
				}
			}
		}
		payload := s.serializeMonsters(s.MineCombat.FloorMonsters[fl])
		zkey := fmt.Sprintf("mine:%d", fl)
		for _, other := range s.Clients {
			if other.ZoneKey == zkey {
				s.sendLocked(other, "mine_monsters_state", map[string]any{"floor": fl, "monsters": payload})
			}
		}

	case "friend_action":
		act := strField(d, "action")
		target := strField(d, "target_uid")
		msg := ""
		switch act {
		case "request":
			_, msg = s.Social.SendRequest(cl.UID, target)
		case "accept":
			_, msg = s.Social.RespondRequest(cl.UID, target, true)
		case "reject":
			_, msg = s.Social.RespondRequest(cl.UID, target, false)
		case "remove":
			var ok bool
			ok, msg = s.Social.RemoveFriend(cl.UID, target)
			if ok {
				s.liquidatePairLocked(cl.UID, target)
				s.liquidatePairLocked(target, cl.UID)
			}
		}
		_ = s.Store.SaveSocial(s.Social)
		online := s.onlineUIDSetLocked()
		s.sendLocked(cl, "social_sync", s.Social.Snapshot(cl.UID, online))
		if msg != "" {
			s.sendLocked(cl, "player_delta", map[string]any{"_toast": msg})
		}
		if tpid, ok := s.PeerByUID[target]; ok {
			if tcl, ok2 := s.Clients[tpid]; ok2 {
				s.sendLocked(tcl, "social_sync", s.Social.Snapshot(target, online))
			}
		}

	case "claim_box_take":
		res := claimbox.Claim(cl.Rec.ClaimBox, strField(d, "entry_id"))
		if !res.OK {
			s.sendLocked(cl, "player_delta", map[string]any{"_toast": "待领箱中没有可领取的物品"})
			return
		}
		cl.Rec.ClaimBox = res.Remaining
		cl.Rec.Coins += res.Coins
		invDelta := map[string]int{}
		for k, v := range res.Items {
			cl.Rec.Inventory[k] += v
			invDelta[k] = cl.Rec.Inventory[k]
		}
		_ = s.Store.SavePlayer(cl.UID, cl.Rec)
		s.sendLocked(cl, "claim_box_sync", map[string]any{"entries": cl.Rec.ClaimBox})
		s.sendLocked(cl, "player_delta", map[string]any{
			"coins": cl.Rec.Coins, "inventory_items": invDelta,
			"_toast": fmt.Sprintf("已领取 %d 笔待领结算（金币 +%d）", res.ClaimedCount, res.Coins),
		})

	case "visit_farm":
		owner := strField(d, "owner_uid")
		if owner == "" {
			owner = cl.UID
		}
		scene := strField(d, "scene_id")
		if scene != "cottage_interior" {
			scene = "cottage_yard"
		}
		f := s.GetOrLoadFarmLocked(owner)
		_, ownerOnline := s.PeerByUID[owner]
		ok, reason, msg := s.Farm.CanEnter(f, cl.UID, s.Social.AreFriends(cl.UID, owner), ownerOnline)
		if !ok {
			if reason == "need_apply" {
				if opid, on := s.PeerByUID[owner]; on {
					if ocl, ok2 := s.Clients[opid]; ok2 {
						s.sendLocked(ocl, "player_delta", map[string]any{"_toast": fmt.Sprintf("%s 申请串门访问你的农场", cl.Rec.PlayerName)})
					}
				}
			}
			s.sendLocked(cl, "player_delta", map[string]any{"_toast": msg})
			return
		}
		for _, other := range s.Clients {
			if other.PeerID != cl.PeerID && s.peersShareZone(other, cl) {
				s.sendLocked(other, "peer_left", map[string]any{"peer_id": cl.PeerID})
			}
		}
		s.Farm.CancelEviction(cl.PeerID)
		cl.ZoneKey = scene
		cl.FarmOwner = owner
		cl.Rec.CurrentSceneID = scene
		cl.Rec.CurrentFarmOwnerUID = owner
		cl.Live.X, cl.Live.Y = 240, 190
		cl.LastStateMs = 0
		s.sendLocked(cl, "private_farm_sync", map[string]any{
			"owner_uid":    owner,
			"farm_view":    s.buildFarmViewLocked(f, cl.UID),
			"switch_scene": true,
		})

	case "farm_config":
		f := s.GetOrLoadFarmLocked(cl.UID)
		act := strField(d, "action")
		switch act {
		case "set_access_mode":
			mode := strField(d, "mode")
			s.Farm.SetAccessMode(f, mode)
			if mode == "closed" {
				s.evictUnauthorizedLocked(f)
			}
		case "set_permanent_pass":
			fid := strField(d, "friend_uid")
			g := boolField(d, "granted")
			s.Farm.SetPermanentPass(f, fid, g)
			if !g {
				s.evictUnauthorizedLocked(f)
			}
		case "set_friend_perms":
			fid := strField(d, "friend_uid")
			p := f.GetPerms(fid)
			if pm, ok := d["perms"].(map[string]any); ok {
				if v, ok := pm["can_visit"].(bool); ok {
					p.CanVisit = v
					if !v {
						s.Farm.RevokeTicket(cl.UID, fid)
					}
				}
				if v, ok := pm["can_water"].(bool); ok {
					p.CanWater = v
				}
				if v, ok := pm["can_plant"].(bool); ok {
					p.CanPlant = v
				}
				if v, ok := pm["can_harvest"].(bool); ok {
					p.CanHarvest = v
				}
				if v, ok := pm["can_decorate"].(bool); ok {
					p.CanDecorate = v
				}
				if v, ok := pm["allow_offline"].(bool); ok {
					p.AllowOffline = v
				}
			}
			f.FriendPerms[fid] = p
			s.evictUnauthorizedLocked(f)
		case "set_harvest_rule":
			fid := strField(d, "friend_uid")
			prev := f.GetHarvestRule(fid)
			nm := strField(d, "mode")
			if nm == "" {
				nm = "proxy"
			}
			if prev.Mode == "shared" && nm != "shared" {
				s.liquidatePairLocked(cl.UID, fid)
			}
			f.HarvestRules[fid] = farm.HarvestRule{Mode: nm, VisitorPct: max(0, min(100, intField(d, "visitor_pct", 30)))}
		case "preview_liquidation":
			fid := strField(d, "friend_uid")
			prev := s.Farm.PreviewLiquidation(f, fid)
			s.sendLocked(cl, "chest_liquidation_preview", map[string]any{
				"owner_uid": cl.UID, "friend_uid": fid, "preview": prev,
			})
			return
		case "execute_liquidation":
			fid := strField(d, "friend_uid")
			s.liquidatePairLocked(cl.UID, fid)
			f.HarvestRules[fid] = farm.HarvestRule{Mode: "proxy"}
		}
		_ = s.Store.SaveFarm(cl.UID, f)
		s.sendLocked(cl, "private_farm_sync", map[string]any{
			"owner_uid": cl.UID, "farm_view": s.buildFarmViewLocked(f, cl.UID), "switch_scene": false,
		})

	case "shared_chest_op":
		if s.Farm.IsEvicting(cl.PeerID) {
			s.sendLocked(cl, "player_delta", map[string]any{"_toast": "访问权限已被撤销，无法存取仓库"})
			return
		}
		owner := strField(d, "owner_uid")
		fid := strField(d, "friend_uid")
		op := strField(d, "op")
		iid := strField(d, "item_id")
		amt := intField(d, "amount", 1)
		f := s.GetOrLoadFarmLocked(owner)
		switch op {
		case "deposit":
			if cl.Rec.Inventory[iid] < amt {
				s.sendLocked(cl, "player_delta", map[string]any{"_toast": "背包中该物品数量不足"})
				return
			}
			if ok, msg := s.Farm.DepositChest(f, cl.UID, fid, iid, amt); !ok {
				s.sendLocked(cl, "player_delta", map[string]any{"_toast": msg})
				return
			}
			cl.Rec.Inventory[iid] -= amt
			_ = s.Store.SaveFarm(owner, f)
			s.sendLocked(cl, "player_delta", map[string]any{"inventory_items": map[string]int{iid: cl.Rec.Inventory[iid]}, "_toast": "已存入共享仓库"})
		case "withdraw":
			ok, taken, msg := s.Farm.WithdrawChest(f, cl.UID, fid, iid, amt)
			if !ok {
				s.sendLocked(cl, "player_delta", map[string]any{"_toast": msg})
				return
			}
			cl.Rec.Inventory[iid] += taken
			_ = s.Store.SaveFarm(owner, f)
			s.sendLocked(cl, "player_delta", map[string]any{"inventory_items": map[string]int{iid: cl.Rec.Inventory[iid]}, "_toast": fmt.Sprintf("已取出 ×%d", taken)})
		}
		if ok, view, msg := s.Farm.ChestView(f, cl.UID, fid); ok {
			s.sendLocked(cl, "shared_chest_sync", view)
		} else {
			s.sendLocked(cl, "player_delta", map[string]any{"_toast": msg})
		}

	case "private_farm_action":
		owner := strField(d, "owner_uid")
		if owner == "" {
			owner = cl.UID
		}
		plotID := strField(d, "plot_id")
		cropID := strField(d, "crop_id")
		f := s.GetOrLoadFarmLocked(owner)
		isFr := s.Social.AreFriends(cl.UID, owner)
		plot := f.FarmPlots[plotID]
		if plot == nil {
			if ok, msg := s.Farm.CanPerform(f, cl.UID, cl.PeerID, "can_plant", isFr); !ok {
				s.sendLocked(cl, "player_delta", map[string]any{"_toast": msg})
				return
			}
			crop, ok := s.Cat.FarmCrops[cropID]
			if !ok || cl.Rec.Inventory[crop.SeedItem] < 1 {
				s.sendLocked(cl, "player_delta", map[string]any{"_toast": "种子不足"})
				return
			}
			cl.Rec.Inventory[crop.SeedItem]--
			f.FarmPlots[plotID] = &farm.PlotState{Crop: cropID, Stage: 0, PlantedBy: cl.UID}
			_ = s.Store.SaveFarm(owner, f)
			s.broadcastFarmPlotLocked(owner, plotID, f.FarmPlots[plotID])
			s.sendLocked(cl, "player_delta", map[string]any{"inventory_items": map[string]int{crop.SeedItem: cl.Rec.Inventory[crop.SeedItem]}, "_toast": "已播下" + crop.Name + "种子"})
			return
		}
		if plot.Stage >= s.Cat.FarmMaxStage {
			if ok, msg := s.Farm.CanPerform(f, cl.UID, cl.PeerID, "can_harvest", isFr); !ok {
				s.sendLocked(cl, "player_delta", map[string]any{"_toast": msg})
				return
			}
			crop, ok := s.Cat.FarmCrops[plot.Crop]
			if !ok {
				return
			}
			if crop.Regrow > 0 {
				plot.Stage = max(0, s.Cat.FarmMaxStage-crop.Regrow)
				plot.Growth = 0
				plot.Watered = false
			} else {
				delete(f.FarmPlots, plotID)
			}
			cl.Rec.Skills["farming"] += 2
			qCoins := 0
			if s.rng.Float64() < 0.12 {
				qCoins = 3
			}
			if cl.UID == owner {
				cl.Rec.Inventory[crop.ProduceItem]++
				cl.Rec.Inventory[crop.SeedItem]++
				cl.Rec.Coins += qCoins
				_ = s.Store.SaveFarm(owner, f)
				s.broadcastFarmPlotLocked(owner, plotID, f.FarmPlots[plotID])
				s.sendLocked(cl, "player_delta", map[string]any{
					"coins": cl.Rec.Coins,
					"inventory_items": map[string]int{
						crop.ProduceItem: cl.Rec.Inventory[crop.ProduceItem],
						crop.SeedItem:    cl.Rec.Inventory[crop.SeedItem],
					},
					"_toast": "收获：" + crop.Name + " ×1",
				})
			} else {
				sp := s.Farm.SettleFriendHarvest(f, cl.UID, crop.ProduceItem, crop.SeedItem, 1, qCoins)
				invDelta := map[string]int{}
				for k, v := range sp.VisitorItems {
					cl.Rec.Inventory[k] += v
					invDelta[k] = cl.Rec.Inventory[k]
				}
				cl.Rec.Coins += sp.VisitorCoins
				if len(sp.OwnerItems) > 0 || sp.OwnerCoins > 0 {
					s.DepositClaimBoxLocked(owner, "farm_"+sp.Mode, fmt.Sprintf("好友 %s 在你农场收获的份额与留种", cl.Rec.PlayerName), sp.OwnerCoins, sp.OwnerItems)
				}
				_ = s.Store.SaveFarm(owner, f)
				s.broadcastFarmPlotLocked(owner, plotID, f.FarmPlots[plotID])
				s.sendLocked(cl, "player_delta", map[string]any{
					"coins": cl.Rec.Coins, "inventory_items": invDelta,
					"_toast": fmt.Sprintf("帮好友收获：%s（%s）", crop.Name, sp.Mode),
				})
			}
			return
		}
		if ok, msg := s.Farm.CanPerform(f, cl.UID, cl.PeerID, "can_water", isFr); !ok {
			s.sendLocked(cl, "player_delta", map[string]any{"_toast": msg})
			return
		}
		plot.Watered = true
		cl.Rec.Skills["farming"]++
		_ = s.Store.SaveFarm(owner, f)
		s.broadcastFarmPlotLocked(owner, plotID, plot)
		s.sendLocked(cl, "player_delta", map[string]any{"_toast": "浇水完成"})

	case "market_action":
		if !cl.Limiter.Allow("market", nowMs, 10_000, 25) {
			s.AntiCheatBlocks.Add(1)
			return
		}
		act := strField(d, "action")
		switch act {
		case "claim_stall":
			_, msg := s.Market.ClaimStall(strField(d, "stall_id"), cl.UID, cl.Rec.PlayerName, strField(d, "title"))
			_ = s.Store.SaveMarket(s.Market)
			s.sendLocked(cl, "player_delta", map[string]any{"_toast": msg})
		case "list":
			iid := strField(d, "item_id")
			qty := intField(d, "qty", 1)
			price := intField(d, "unit_price", 10)
			sid := strField(d, "stall_id")
			ok, _, msg := s.Market.CreateListing(s.Cat, cl.UID, cl.Rec.PlayerName, cl.Rec.Inventory, iid, qty, price, sid)
			if ok {
				_ = s.Store.SaveMarket(s.Market)
				_ = s.Store.SavePlayer(cl.UID, cl.Rec)
				s.sendLocked(cl, "player_delta", map[string]any{
					"inventory_items": map[string]int{iid: cl.Rec.Inventory[iid]},
					"_toast":          fmt.Sprintf("已上架 %s ×%d（单价 %dG，支持离线寄售）", s.Cat.ItemName(iid), qty, price),
				})
			} else {
				s.sendLocked(cl, "player_delta", map[string]any{"_toast": msg})
			}
		case "buy":
			lid := strField(d, "listing_id")
			qty := intField(d, "qty", 1)
			res := s.Market.BuyListing(cl.UID, &cl.Rec.Coins, cl.Rec.Inventory, lid, qty)
			if res.OK {
				s.DepositClaimBoxLocked(res.SellerUID, "market_sale", fmt.Sprintf("%s 购买了你的 %s ×%d", cl.Rec.PlayerName, s.Cat.ItemName(res.ItemID), res.Qty), res.TotalCost, nil)
				_ = s.Store.SaveMarket(s.Market)
				_ = s.Store.SavePlayer(cl.UID, cl.Rec)
				s.sendLocked(cl, "player_delta", map[string]any{
					"coins":           cl.Rec.Coins,
					"inventory_items": map[string]int{res.ItemID: cl.Rec.Inventory[res.ItemID]},
					"_toast":          fmt.Sprintf("购买成功：%s ×%d（-%dG）", s.Cat.ItemName(res.ItemID), res.Qty, res.TotalCost),
				})
			} else {
				s.sendLocked(cl, "player_delta", map[string]any{"_toast": res.Message})
			}
		case "cancel":
			ok, iid, qty, msg := s.Market.CancelListing(cl.UID, strField(d, "listing_id"))
			if ok {
				s.DepositClaimBoxLocked(cl.UID, "market_cancel", fmt.Sprintf("撤单退回：%s ×%d", s.Cat.ItemName(iid), qty), 0, map[string]int{iid: qty})
				_ = s.Store.SaveMarket(s.Market)
				s.sendLocked(cl, "player_delta", map[string]any{"_toast": "已撤单，余货已退回待领箱"})
			} else {
				s.sendLocked(cl, "player_delta", map[string]any{"_toast": msg})
			}
		}
		s.sendLocked(cl, "market_snapshot", map[string]any{
			"listings": s.Market.Search(s.Cat, strField(d, "query"), strField(d, "stall_filter"), strField(d, "sort_by")),
			"stalls":   s.Market.StallsSnapshot(),
		})

	case "face_trade_action":
		act := strField(d, "action")
		switch act {
		case "open":
			tuid := strField(d, "target_uid")
			tpid, on := s.PeerByUID[tuid]
			if !on {
				s.sendLocked(cl, "player_delta", map[string]any{"_toast": "对方当前不在线"})
				return
			}
			tcl := s.Clients[tpid]
			ok, ft, msg := s.Market.OpenFaceTrade(cl.PeerID, cl.UID, cl.Rec.PlayerName, tcl.PeerID, tcl.UID, tcl.Rec.PlayerName)
			if !ok {
				s.sendLocked(cl, "player_delta", map[string]any{"_toast": msg})
				return
			}
			s.pushFaceTradeLocked(ft)
		case "offer":
			items := map[string]int{}
			if raw, ok := d["items"].(map[string]any); ok {
				for k, v := range raw {
					if f, ok := v.(float64); ok && int(f) > 0 {
						items[k] = int(f)
					}
				}
			}
			ok, ft, msg := s.Market.UpdateFaceOffer(strField(d, "trade_id"), cl.PeerID, cl.Rec.Coins, cl.Rec.Inventory, intField(d, "coins", 0), items)
			if ok {
				s.pushFaceTradeLocked(ft)
			} else if msg != "" {
				s.sendLocked(cl, "player_delta", map[string]any{"_toast": msg})
			}
		case "confirm":
			tid := strField(d, "trade_id")
			ft := s.Market.FindTradeForPeer(cl.PeerID)
			if ft == nil || ft.TradeID != tid {
				return
			}
			ca, cb := s.Clients[ft.PeerA], s.Clients[ft.PeerB]
			if ca == nil || cb == nil {
				s.Market.CancelFaceTrade(tid)
				return
			}
			ok, committed, updated, msg := s.Market.ConfirmFaceTrade(tid, cl.PeerID, &ca.Rec.Coins, ca.Rec.Inventory, &cb.Rec.Coins, cb.Rec.Inventory)
			if committed {
				_ = s.Store.SavePlayer(ca.UID, ca.Rec)
				_ = s.Store.SavePlayer(cb.UID, cb.Rec)
				s.sendLocked(ca, "player_delta", map[string]any{"coins": ca.Rec.Coins, "inventory": ca.Rec.Inventory, "_toast": msg})
				s.sendLocked(cb, "player_delta", map[string]any{"coins": cb.Rec.Coins, "inventory": cb.Rec.Inventory, "_toast": msg})
			} else if !ok && msg != "" {
				s.sendLocked(cl, "player_delta", map[string]any{"_toast": msg})
			}
			s.pushFaceTradeLocked(updated)
		case "cancel":
			if c := s.Market.CancelFaceTrade(strField(d, "trade_id")); c != nil {
				s.pushFaceTradeLocked(c)
			}
		}

	case "public_event_action":
		act := strField(d, "action")
		switch act {
		case "ski_finish":
			t := floatField(d, "time_sec", 0)
			if ok, rank := s.Events.RecordSkiTime(cl.UID, cl.Rec.PlayerName, t, fmt.Sprintf("%s %d日", s.World.CurrentSeason, s.World.CurrentDay)); ok {
				_ = s.Store.SaveEvents(s.Events)
				s.sendLocked(cl, "player_delta", map[string]any{"_toast": fmt.Sprintf("滑雪成绩 %.2f 秒已登记（当前第 %d 名）", t, rank)})
			}
		case "start_fishing_derby":
			if s.Events.StartDerby(time.Now().Unix(), 180) {
				s.sendLocked(cl, "player_delta", map[string]any{"_toast": "镜湖钓鱼大赛开始！3 分钟内比拼最大渔获！"})
			}
		case "derby_catch":
			s.Events.RecordDerbyCatch(cl.UID, cl.Rec.PlayerName, intField(d, "cm", 20), boolField(d, "legend"))
		case "festival_score":
			fkey := fmt.Sprintf("%d_%s", s.World.CurrentYear, s.World.CurrentSeason)
			s.Events.SubmitFestivalScore(fkey, cl.UID, cl.Rec.PlayerName, intField(d, "score", 0))
			_ = s.Store.SaveEvents(s.Events)
		}
		s.sendLocked(cl, "public_events_sync", map[string]any{
			"ski_leaderboard": s.Events.SkiLeaderboard,
			"derby_active":    s.Events.DerbyActive,
			"festival_board":  s.Events.FestivalBoard,
		})

	case "personal_rest":
		if cl.Rec == nil {
			return
		}
		if cl.Rec.MaxEnergy <= 0 {
			cl.Rec.MaxEnergy = 270
		}
		if cl.Rec.MaxHealth <= 0 {
			cl.Rec.MaxHealth = 100
		}
		cl.Rec.Energy = cl.Rec.MaxEnergy
		cl.Rec.Health = cl.Rec.MaxHealth
		_ = s.Store.SavePlayer(cl.UID, cl.Rec)
		s.sendLocked(cl, "player_delta", map[string]any{
			"energy": cl.Rec.Energy,
			"health": cl.Rec.Health,
			"_toast": "已小憩恢复体力与生命；公共服时钟持续流转，你的进度已保存",
		})

	case "player_action":
		if cl.Rec == nil {
			return
		}
		act := strField(d, "action_type")
		payload, _ := d["payload"].(map[string]any)
		if payload == nil {
			payload = map[string]any{}
		}
		s.handlePlayerActionLocked(cl, act, payload)
	}
}

var seedPrices = map[string]int{
	"carrot_seed": 6, "cabbage_seed": 8, "pumpkin_seed": 12, "sunflower_seed": 9,
	"parsnip_seed": 5, "potato_seed": 7, "radish_seed": 6, "cauliflower_seed": 14,
	"garlic_seed": 8, "strawberry_seed": 16, "beetroot_seed": 8, "kale_seed": 9,
	"wheat_seed": 5, "blueberry_seed": 14, "melon_seed": 18, "tomato_seed": 10,
	"corn_seed": 10, "cranberry_seed": 14, "eggplant_seed": 10, "yam_seed": 11,
}

func (s *Server) handlePlayerActionLocked(cl *Client, act string, p map[string]any) {
	if cl.Rec.Inventory == nil {
		cl.Rec.Inventory = map[string]int{}
	}
	if cl.Rec.ShippingBin == nil {
		cl.Rec.ShippingBin = map[string]int{}
	}
	if cl.Rec.NpcFriendship == nil {
		cl.Rec.NpcFriendship = map[string]int{}
	}
	if cl.Rec.NpcGiftsToday == nil {
		cl.Rec.NpcGiftsToday = map[string]bool{}
	}
	if cl.Rec.FestivalClaims == nil {
		cl.Rec.FestivalClaims = map[string]bool{}
	}
	if cl.Rec.StoryEvents == nil {
		cl.Rec.StoryEvents = map[string]map[string]any{}
	}
	if cl.Rec.PersonalStoryFlags == nil {
		cl.Rec.PersonalStoryFlags = map[string]bool{}
	}
	if cl.Rec.RewardedEvents == nil {
		cl.Rec.RewardedEvents = map[string]bool{}
	}
	if cl.Rec.ToolLevels == nil {
		cl.Rec.ToolLevels = map[string]int{"axe": 0, "pickaxe": 0, "water": 0, "rod": 0, "shovel": 0, "sword": 0}
	}
	if len(cl.Rec.OwnedTools) == 0 {
		cl.Rec.OwnedTools = []string{"seed", "water", "harvest"}
	}
	if cl.Rec.ReservedItems == nil {
		cl.Rec.ReservedItems = map[string]bool{}
	}
	if s.World.PublicFacilities == nil {
		s.World.PublicFacilities = map[string]any{}
	}
	switch act {
	case "buy_seed", "buy_item":
		iid := strField(p, "seed_id")
		if iid == "" {
			iid = strField(p, "item_id")
		}
		qty := max(1, min(99, intField(p, "amount", 1)))
		price, ok := s.Cat.SeedPrices[iid]
		if !ok {
			price, ok = seedPrices[iid]
		}
		if !ok {
			if !s.Cat.IsValidItem(iid) {
				s.AntiCheatBlocks.Add(1)
				return
			}
			price = max(5, s.Cat.SellPrice(iid)*2)
		}
		total := price * qty
		if cl.Rec.Coins < total {
			s.sendLocked(cl, "player_delta", map[string]any{"_toast": fmt.Sprintf("金币不足，需要 %d G", total)})
			return
		}
		cl.Rec.Coins -= total
		cl.Rec.Inventory[iid] += qty
		_ = s.Store.SavePlayer(cl.UID, cl.Rec)
		s.sendLocked(cl, "player_delta", map[string]any{
			"coins":           cl.Rec.Coins,
			"inventory_items": map[string]int{iid: cl.Rec.Inventory[iid]},
			"_toast":          fmt.Sprintf("购买了 %s ×%d（-%d G）", s.Cat.ItemName(iid), qty, total),
		})
	case "buy_tool":
		tid := strings.TrimSpace(strField(p, "tool_id"))
		price, ok := s.Cat.ToolPurchasePrices[tid]
		if !ok {
			return
		}
		for _, own := range cl.Rec.OwnedTools {
			if own == tid {
				return
			}
		}
		if cl.Rec.Coins < price {
			s.sendLocked(cl, "player_delta", map[string]any{"_toast": fmt.Sprintf("金币不足，需要 %d G", price)})
			return
		}
		cl.Rec.Coins -= price
		cl.Rec.OwnedTools = append(cl.Rec.OwnedTools, tid)
		_ = s.Store.SavePlayer(cl.UID, cl.Rec)
		s.sendLocked(cl, "player_delta", map[string]any{
			"coins":       cl.Rec.Coins,
			"owned_tools": cl.Rec.OwnedTools,
			"_toast":      fmt.Sprintf("购得农具：%s（-%d G）", tid, price),
		})
	case "upgrade_tool":
		tid := strings.TrimSpace(strField(p, "tool_id"))
		validUpgradable := tid == "hoe" || tid == "watering_can" || tid == "water" || tid == "axe" || tid == "pickaxe" || tid == "fishing_rod" || tid == "rod" || tid == "shovel" || tid == "sword"
		if !validUpgradable {
			if _, ok := s.Cat.ToolPurchasePrices[tid]; ok {
				validUpgradable = true
			}
		}
		owned := false
		for _, o := range cl.Rec.OwnedTools {
			if o == tid {
				owned = true
				break
			}
		}
		if tid == "" || !validUpgradable || !owned {
			s.AntiCheatBlocks.Add(1)
			s.sendLocked(cl, "player_delta", map[string]any{"_toast": "尚未拥有该工具，无法升级"})
			return
		}
		lv := cl.Rec.ToolLevels[tid]
		if lv < 0 || lv >= len(s.Cat.ToolUpgradeCoins) || lv >= len(s.Cat.ToolUpgradeOres) || lv >= len(s.Cat.ToolUpgradeOreCnt) {
			return
		}
		coinCost := s.Cat.ToolUpgradeCoins[lv]
		oreID := s.Cat.ToolUpgradeOres[lv]
		oreCnt := s.Cat.ToolUpgradeOreCnt[lv]
		if cl.Rec.Coins < coinCost || cl.Rec.Inventory[oreID] < oreCnt {
			s.sendLocked(cl, "player_delta", map[string]any{"_toast": "金币或矿石材料不足"})
			return
		}
		cl.Rec.Coins -= coinCost
		cl.Rec.Inventory[oreID] -= oreCnt
		cl.Rec.ToolLevels[tid] = lv + 1
		_ = s.Store.SavePlayer(cl.UID, cl.Rec)
		s.sendLocked(cl, "player_delta", map[string]any{
			"coins":           cl.Rec.Coins,
			"inventory_items": map[string]int{oreID: cl.Rec.Inventory[oreID]},
			"tool_levels":     cl.Rec.ToolLevels,
			"_toast":          fmt.Sprintf("工具升级成功！当前等级 Lv.%d", lv+1),
		})
	case "craft_artisan_toolset":
		// Mirror basic iron/wood artisan toolset upgrade safety check
		if cl.Rec.Inventory["wood"] < 5 || cl.Rec.Inventory["rock"] < 5 {
			s.sendLocked(cl, "player_delta", map[string]any{"_toast": "材料不足"})
			return
		}
		cl.Rec.Inventory["wood"] -= 5
		cl.Rec.Inventory["rock"] -= 5
		for _, tid := range []string{"axe", "pickaxe", "shovel", "rod", "sword"} {
			has := false
			for _, o := range cl.Rec.OwnedTools {
				if o == tid {
					has = true
					break
				}
			}
			if !has {
				cl.Rec.OwnedTools = append(cl.Rec.OwnedTools, tid)
			}
		}
		_ = s.Store.SavePlayer(cl.UID, cl.Rec)
		s.sendLocked(cl, "player_delta", map[string]any{
			"inventory_items": map[string]int{"wood": cl.Rec.Inventory["wood"], "rock": cl.Rec.Inventory["rock"]},
			"owned_tools":     cl.Rec.OwnedTools,
			"_toast":          "工坊农具套装已整备完成！",
		})
	case "craft_item":
		rid := strings.TrimSpace(strField(p, "recipe_id"))
		rec, ok := s.Cat.GetCraftRecipe(rid)
		if !ok {
			return
		}
		for itemID, amt := range rec.Cost {
			if cl.Rec.Inventory[itemID] < amt {
				s.sendLocked(cl, "player_delta", map[string]any{"_toast": fmt.Sprintf("缺少材料：%s ×%d", s.Cat.ItemName(itemID), amt)})
				return
			}
		}
		invDelta := map[string]int{}
		for itemID, amt := range rec.Cost {
			cl.Rec.Inventory[itemID] -= amt
			invDelta[itemID] = cl.Rec.Inventory[itemID]
		}
		cl.Rec.Inventory[rid]++
		invDelta[rid] = cl.Rec.Inventory[rid]
		cl.Rec.TotalCraftedItems++
		_ = s.Store.SavePlayer(cl.UID, cl.Rec)
		s.sendLocked(cl, "player_delta", map[string]any{
			"inventory_items":     invDelta,
			"total_crafted_items": cl.Rec.TotalCraftedItems,
			"_toast":              fmt.Sprintf("制作完成：%s ×1", rec.Name),
		})
	case "cook_recipe":
		rid := strings.TrimSpace(strField(p, "recipe_id"))
		rec, ok := s.Cat.GetCookRecipe(rid)
		if !ok {
			return
		}
		for itemID, amt := range rec.Cost {
			if cl.Rec.Inventory[itemID] < amt {
				s.sendLocked(cl, "player_delta", map[string]any{"_toast": fmt.Sprintf("缺少食材：%s ×%d", s.Cat.ItemName(itemID), amt)})
				return
			}
		}
		invDelta := map[string]int{}
		for itemID, amt := range rec.Cost {
			cl.Rec.Inventory[itemID] -= amt
			invDelta[itemID] = cl.Rec.Inventory[itemID]
		}
		cl.Rec.Inventory[rid]++
		invDelta[rid] = cl.Rec.Inventory[rid]
		cl.Rec.TotalCookedDishes++
		_ = s.Store.SavePlayer(cl.UID, cl.Rec)
		s.sendLocked(cl, "player_delta", map[string]any{
			"inventory_items":     invDelta,
			"total_cooked_dishes": cl.Rec.TotalCookedDishes,
			"_toast":              fmt.Sprintf("烹饪完成：%s ×1", rec.Name),
		})
	case "effort":
		base := floatField(p, "base", 0)
		if base > 0 {
			if base > 50 {
				base = 50
			}
			cl.Rec.Energy = max(0, cl.Rec.Energy-base)
			s.sendLocked(cl, "player_delta", map[string]any{"energy": cl.Rec.Energy})
		}
	case "player_died":
		loss := min(100, cl.Rec.Coins/10)
		cl.Rec.Coins = max(0, cl.Rec.Coins-loss)
		if cl.Rec.MaxHealth <= 0 {
			cl.Rec.MaxHealth = 100
		}
		cl.Rec.Health = cl.Rec.MaxHealth
		_ = s.Store.SavePlayer(cl.UID, cl.Rec)
		s.sendLocked(cl, "player_delta", map[string]any{
			"coins":  cl.Rec.Coins,
			"health": cl.Rec.Health,
			"_toast": fmt.Sprintf("你被击倒了……损失 %d 金币，被送回小屋庭院", loss),
		})
	case "advance_story_event":
		eid := strings.TrimSpace(strField(p, "id"))
		if !s.Cat.IsValidStoryEvent(eid) {
			s.AntiCheatBlocks.Add(1)
			return
		}
		ev := map[string]any{}
		if prev, ok := cl.Rec.StoryEvents[eid]; ok {
			for k, v := range prev {
				ev[k] = v
			}
		}
		if step := strField(p, "step"); step != "" {
			ev["step"] = step
		}
		if ch := strField(p, "choice"); ch != "" {
			ev["choice"] = ch
		}
		if boolField(p, "delivered") {
			ev["delivered"] = true
		}
		if boolField(p, "completed") {
			ev["completed"] = true
		}
		cl.Rec.StoryEvents[eid] = ev
		_ = s.Store.SavePlayer(cl.UID, cl.Rec)
		s.sendLocked(cl, "player_delta", map[string]any{
			"story_events": map[string]any{eid: ev},
		})
	case "set_public_facility":
		key := strings.TrimSpace(strField(p, "key"))
		if !isSafeFacilityKey(key) {
			s.AntiCheatBlocks.Add(1)
			return
		}
		val := p["value"]
		if !cl.Rec.canContribute(key, val) || !s.World.mergeFacility(key, val) {
			return
		}
		val = s.World.PublicFacilities[key]
		_ = s.Store.SaveWorld(&s.World)
		msg := map[string]any{
			"key":               key,
			"value":             val,
			"public_facilities": s.World.PublicFacilities,
		}
		for _, other := range s.Clients {
			s.sendLocked(other, "public_facility_sync", msg)
		}
	case "sync_personal_snapshot":
		s.applyPersonalSnapshotLocked(cl, p)
	case "ship_item":
		iid := strField(p, "item_id")
		qty := max(1, min(999, intField(p, "amount", 1)))
		if cl.Rec.Inventory[iid] < qty {
			s.sendLocked(cl, "player_delta", map[string]any{"_toast": "背包里没有足够的物品"})
			return
		}
		cl.Rec.Inventory[iid] -= qty
		cl.Rec.ShippingBin[iid] += qty
		_ = s.Store.SavePlayer(cl.UID, cl.Rec)
		s.sendLocked(cl, "player_delta", map[string]any{
			"inventory_items": map[string]int{iid: cl.Rec.Inventory[iid]},
			"_toast":          fmt.Sprintf("已投入出货箱：%s ×%d（次日自动结算）", s.Cat.ItemName(iid), qty),
		})
	case "sell_item":
		iid := strField(p, "item_id")
		qty := max(1, min(999, intField(p, "amount", 1)))
		if cl.Rec.Inventory[iid] < qty {
			s.sendLocked(cl, "player_delta", map[string]any{"_toast": "背包里没有足够的物品"})
			return
		}
		gain := s.Cat.SellPrice(iid) * qty
		cl.Rec.Inventory[iid] -= qty
		cl.Rec.Coins += gain
		_ = s.Store.SavePlayer(cl.UID, cl.Rec)
		s.sendLocked(cl, "player_delta", map[string]any{
			"coins":           cl.Rec.Coins,
			"inventory_items": map[string]int{iid: cl.Rec.Inventory[iid]},
			"_toast":          fmt.Sprintf("售出 %s ×%d（+%d G）", s.Cat.ItemName(iid), qty, gain),
		})
	case "eat_item":
		iid := strField(p, "item_id")
		if cl.Rec.Inventory[iid] < 1 {
			s.sendLocked(cl, "player_delta", map[string]any{"_meal_done": true, "_toast": "没有这种食物了"})
			return
		}
		cl.Rec.Inventory[iid]--
		if cl.Rec.MaxEnergy <= 0 {
			cl.Rec.MaxEnergy = 270
		}
		cl.Rec.Energy = min(cl.Rec.MaxEnergy, cl.Rec.Energy+60)
		cl.Rec.Fullness = min(100, cl.Rec.Fullness+30)
		_ = s.Store.SavePlayer(cl.UID, cl.Rec)
		s.sendLocked(cl, "player_delta", map[string]any{
			"_meal_done":      true,
			"energy":          cl.Rec.Energy,
			"fullness":        cl.Rec.Fullness,
			"inventory_items": map[string]int{iid: cl.Rec.Inventory[iid]},
			"_toast":          fmt.Sprintf("食用 %s，恢复了体力", s.Cat.ItemName(iid)),
		})
	case "gift":
		npc := strings.TrimSpace(strField(p, "npc_id"))
		iid := strings.TrimSpace(strField(p, "item_id"))
		if npc == "" {
			return
		}
		if cl.Rec.NpcGiftsToday[npc] {
			s.sendLocked(cl, "player_delta", map[string]any{"_toast": "今天已经送过礼物了，明天再来吧"})
			return
		}
		if iid == "" {
			// Auto-pick first giftable item when client omits explicit item_id
			for _, cand := range []string{"floral_tea", "honey_pastry", "wildflower", "apple_berry", "carrot", "cabbage", "pumpkin", "sunflower", "parsnip"} {
				if cl.Rec.Inventory[cand] > 0 && !cl.Rec.ReservedItems[cand] {
					iid = cand
					break
				}
			}
			if iid == "" {
				for k, v := range cl.Rec.Inventory {
					if v > 0 && !cl.Rec.ReservedItems[k] && s.Cat.SellPrice(k) > 0 {
						iid = k
						break
					}
				}
			}
		}
		if iid == "" || cl.Rec.Inventory[iid] < 1 {
			s.sendLocked(cl, "player_delta", map[string]any{"_toast": "背包里没有可赠送的礼物"})
			return
		}
		cl.Rec.Inventory[iid]--
		cl.Rec.NpcGiftsToday[npc] = true
		cl.Rec.NpcFriendship[npc] = min(2500, cl.Rec.NpcFriendship[npc]+45)
		_ = s.Store.SavePlayer(cl.UID, cl.Rec)
		s.sendLocked(cl, "player_delta", map[string]any{
			"inventory_items": map[string]int{iid: cl.Rec.Inventory[iid]},
			"npc_friendship":  cl.Rec.NpcFriendship,
			"npc_gifts_today": cl.Rec.NpcGiftsToday,
			"_toast":          fmt.Sprintf("送出 %s，友情 +45", s.Cat.ItemName(iid)),
		})
	case "claim_festival":
		f, ok := s.Cat.Festivals[s.World.CurrentSeason]
		if !ok || f.Day != s.World.CurrentDay {
			s.sendLocked(cl, "player_delta", map[string]any{"_toast": "今天不是祭典日，摊位还在筹备中"})
			return
		}
		fkey := fmt.Sprintf("%d_%s_%d", s.World.CurrentYear, s.World.CurrentSeason, s.World.CurrentDay)
		if cl.Rec.FestivalClaims[fkey] {
			s.sendLocked(cl, "player_delta", map[string]any{"_toast": "今天的祭典礼物已经领过了"})
			return
		}
		cl.Rec.FestivalClaims[fkey] = true
		gift := f.Gift
		if gift == "" {
			gift = "wildflower"
		}
		cl.Rec.Inventory[gift]++
		_ = s.Store.SavePlayer(cl.UID, cl.Rec)
		s.sendLocked(cl, "player_delta", map[string]any{
			"inventory_items": map[string]int{gift: cl.Rec.Inventory[gift]},
			"_toast":          fmt.Sprintf("%s快乐！获得祭典礼物：%s ×1", f.Name, s.Cat.ItemName(gift)),
		})
	default:
		// Ignore unsupported action gracefully without dropping connection
	}
}

func (s *Server) broadcastFarmPlotLocked(ownerUID, plotID string, plot *farm.PlotState) {
	for _, other := range s.Clients {
		if other.FarmOwner == ownerUID {
			var p any = map[string]any{}
			if plot != nil {
				p = plot
			}
			s.sendLocked(other, "farm_plot_sync", map[string]any{"plot_id": plotID, "plot": p})
		}
	}
}

func (s *Server) handleHelloLocked(cl *Client, d map[string]any) {
	if rawPV, hasPV := d["protocol_version"]; hasPV {
		pv := intField(map[string]any{"protocol_version": rawPV}, "protocol_version", -1)
		if pv != ProtocolVersion {
			s.AntiCheatBlocks.Add(1)
			s.sendLocked(cl, "reject", map[string]any{"reason": fmt.Sprintf("客户端协议版本不兼容（客户端=%d，服务端=%d）", pv, ProtocolVersion)})
			return
		}
	}
	if s.Password != "" && strField(d, "password") != s.Password {
		s.sendLocked(cl, "reject", map[string]any{"reason": "房间口令错误"})
		return
	}
	uid := store.SanitizeUID(strField(d, "player_uid"))
	token := strings.TrimSpace(strField(d, "auth_token"))
	if len(uid) < 8 || len(token) < 16 {
		s.sendLocked(cl, "reject", map[string]any{"reason": "玩家身份凭证无效"})
		return
	}
	if len(s.Clients) >= s.MaxPlayers {
		s.sendLocked(cl, "reject", map[string]any{"reason": "服务器已满"})
		return
	}
	// If server was empty, settle offline slow days before first player joins!
	if len(s.Clients) == 0 {
		s.catchupEmptyLocked(time.Now().Unix(), true)
	}

	var rec PlayerRecord
	loaded, _ := s.Store.LoadPlayer(uid, &rec)
	if loaded {
		if rec.AuthToken != "" && rec.AuthToken != token {
			s.sendLocked(cl, "reject", map[string]any{"reason": "身份令牌校验失败"})
			return
		}
	} else {
		rec = *s.defaultPlayer(uid, token, strField(d, "player_name"), strField(d, "player_gender"), strField(d, "player_outfit_style"), strField(d, "player_hair_style"))
	}
	// Kick duplicate login cleanly
	if oldPID, dup := s.PeerByUID[uid]; dup && oldPID != cl.PeerID {
		if oldCl, ok := s.Clients[oldPID]; ok {
			s.sendLocked(oldCl, "reject", map[string]any{"reason": "账号已在其他设备登录"})
			_ = oldCl.conn.Close()
		}
	}
	finalName, collided := s.Social.AllocateUniqueName(rec.PlayerName, uid)
	rec.PlayerName = finalName
	rec.FriendCode = s.Social.RegisterOrUpdate(uid, rec.FriendCode, rec.PlayerName, rec.PlayerGender, rec.PlayerOutfitStyle, rec.PlayerHairStyle)
	if rec.Inventory == nil {
		rec.Inventory = map[string]int{}
	}
	if rec.Skills == nil {
		rec.Skills = map[string]int{"farming": 0, "mining": 0, "foraging": 0, "fishing": 0, "combat": 0}
	}
	if rec.ClaimBox == nil {
		rec.ClaimBox = []claimbox.Entry{}
	}
	if rec.ShippingBin == nil {
		rec.ShippingBin = map[string]int{}
	}
	if rec.NpcFriendship == nil {
		rec.NpcFriendship = map[string]int{}
	}
	if rec.NpcGiftsToday == nil {
		rec.NpcGiftsToday = map[string]bool{}
	}
	if rec.FestivalClaims == nil {
		rec.FestivalClaims = map[string]bool{}
	}
	if rec.StoryEvents == nil {
		rec.StoryEvents = map[string]map[string]any{}
	}
	if rec.PersonalStoryFlags == nil {
		rec.PersonalStoryFlags = map[string]bool{}
	}
	if rec.RewardedEvents == nil {
		rec.RewardedEvents = map[string]bool{}
	}
	if rec.ToolLevels == nil {
		rec.ToolLevels = map[string]int{"axe": 0, "pickaxe": 0, "water": 0, "rod": 0, "shovel": 0, "sword": 0}
	}
	if len(rec.OwnedTools) == 0 {
		rec.OwnedTools = []string{"seed", "water", "harvest"}
	}
	if rec.ReservedItems == nil {
		rec.ReservedItems = map[string]bool{}
	}
	if s.World.PublicFacilities == nil {
		s.World.PublicFacilities = map[string]any{}
	}

	scene := rec.CurrentSceneID
	if scene == "" {
		scene = "cottage_yard"
		rec.CurrentSceneID = scene
	}
	farmOwner := ""
	if scene == "cottage_yard" || scene == "cottage_interior" {
		farmOwner = rec.CurrentFarmOwnerUID
		if farmOwner == "" {
			farmOwner = uid
		}
		f := s.GetOrLoadFarmLocked(farmOwner)
		_, ownerOnline := s.PeerByUID[farmOwner]
		if ok, _, _ := s.Farm.CanEnter(f, uid, s.Social.AreFriends(uid, farmOwner), ownerOnline); !ok {
			farmOwner = uid
		}
		rec.CurrentFarmOwnerUID = farmOwner
	}
	cl.UID = uid
	cl.Rec = &rec
	cl.ZoneKey = scene
	if scene == "mine" {
		cl.ZoneKey = fmt.Sprintf("mine:%d", max(1, rec.MineFloor))
	}
	cl.FarmOwner = farmOwner
	s.Clients[cl.PeerID] = cl
	s.PeerByUID[uid] = cl.PeerID
	_ = s.Store.SavePlayer(uid, cl.Rec)
	_ = s.Store.SaveSocial(s.Social)

	peers := []map[string]any{}
	for _, other := range s.Clients {
		if other.PeerID != cl.PeerID && s.peersShareZone(other, cl) {
			peers = append(peers, s.avatarState(other))
			s.sendLocked(other, "peer_joined", map[string]any{"peer_id": cl.PeerID, "avatar": s.avatarState(cl)})
		}
	}
	welcome := map[string]any{
		"peer_id":          cl.PeerID,
		"server_version":   ServerVersion,
		"protocol_version": ProtocolVersion,
		"world":            s.World,
		"player":           cl.Rec,
		"zone_key":         cl.ZoneKey,
		"zone_peers":       peers,
		"online_count":     len(s.Clients),
		"name_collided":    collided,
		"social":           s.Social.Snapshot(uid, s.onlineUIDSetLocked()),
		"claim_box":        cl.Rec.ClaimBox,
		"public_events": map[string]any{
			"ski_leaderboard": s.Events.SkiLeaderboard,
			"derby_active":    s.Events.DerbyActive,
			"festival_board":  s.Events.FestivalBoard,
		},
	}
	if farmOwner != "" {
		f := s.GetOrLoadFarmLocked(farmOwner)
		welcome["farm_owner_uid"] = farmOwner
		welcome["farm_view"] = s.buildFarmViewLocked(f, uid)
	}
	s.sendLocked(cl, "welcome", welcome)
	for _, other := range s.Clients {
		if other.PeerID != cl.PeerID {
			s.sendLocked(other, "online_count", map[string]any{"count": len(s.Clients)})
		}
	}
	log.Printf("[GoServer] Player '%s' (uid=%s, code=%s, peer=%d) joined %s (online=%d)",
		rec.PlayerName, uid, rec.FriendCode, cl.PeerID, cl.ZoneKey, len(s.Clients))
}

func (s *Server) Tick(nowUnix, nowMs int64) {
	s.mu.Lock()
	defer s.mu.Unlock()
	// 1. Poll 10-second farm evictions
	for _, ev := range s.Farm.PollExpiredEvictions(nowMs) {
		if cl, ok := s.Clients[ev.PeerID]; ok {
			for _, other := range s.Clients {
				if other.PeerID != cl.PeerID && s.peersShareZone(other, cl) {
					s.sendLocked(other, "peer_left", map[string]any{"peer_id": cl.PeerID})
				}
			}
			cl.ZoneKey = "cottage_yard"
			cl.FarmOwner = cl.UID
			cl.Rec.CurrentSceneID = "cottage_yard"
			cl.Rec.CurrentFarmOwnerUID = cl.UID
			cl.Live.X, cl.Live.Y = 240, 190
			cl.LastStateMs = 0
			home := s.GetOrLoadFarmLocked(cl.UID)
			s.sendLocked(cl, "private_farm_sync", map[string]any{
				"owner_uid":    cl.UID,
				"farm_view":    s.buildFarmViewLocked(home, cl.UID),
				"switch_scene": true,
			})
			s.sendLocked(cl, "player_delta", map[string]any{"_toast": "访问时间已结束，已返回你的私人农场（已获物品均已保留）"})
		}
	}
	// 2. Finish fishing derby if due
	if done, rewards := s.Events.FinishDerbyIfDue(nowUnix); done {
		for uid, rw := range rewards {
			s.DepositClaimBoxLocked(uid, "contest_reward", fmt.Sprintf("镜湖钓鱼大赛第 %d 名奖励", rw.Rank), rw.Coins, rw.Items)
		}
	}
	// 3. Empty-server slow time advancement OR live fixed server clock when players are online
	if len(s.Clients) == 0 {
		s.lastClockTickUnix = 0
		s.catchupEmptyLocked(nowUnix, false)
	} else {
		if s.lastClockTickUnix <= 0 {
			s.lastClockTickUnix = nowUnix
		} else if nowUnix-s.lastClockTickUnix >= 6 {
			steps := int((nowUnix - s.lastClockTickUnix) / 6)
			s.lastClockTickUnix += int64(steps) * 6
			s.World.ClockMinutes += steps * 10
			if s.World.ClockMinutes >= s.Cat.ClockEndMinutes {
				s.settleOnlineNewDayLocked()
			} else {
				for _, cl := range s.Clients {
					s.sendLocked(cl, "clock_sync", map[string]any{"clock_minutes": s.World.ClockMinutes})
				}
			}
		}
	}
}

// settleOnlineNewDayLocked advances the public server calendar, settles every
// private farm (respecting outdoor rain/season rules and offline protection),
// pays out shipping bins, clears daily gift flags, and broadcasts day_started.
func (s *Server) settleOnlineNewDayLocked() {
	s.World.CurrentYear, s.World.CurrentSeason, s.World.CurrentDay = s.Cat.NextDate(
		s.World.CurrentYear, s.World.CurrentSeason, s.World.CurrentDay,
	)
	s.World.ClockMinutes = s.Cat.ClockStartMinutes
	weathers := []string{"sunny", "sunny", "cloudy", "rainy"}
	if s.World.CurrentSeason == "winter" {
		weathers = []string{"sunny", "cloudy", "light_snow", "heavy_snow"}
	}
	s.World.CurrentWeather = weathers[s.rng.Intn(len(weathers))]
	s.settleAllFarmsLocked()
	_ = s.Store.SaveWorld(&s.World)

	worldSync := map[string]any{
		"current_year":    s.World.CurrentYear,
		"current_season":  s.World.CurrentSeason,
		"current_day":     s.World.CurrentDay,
		"current_weather": s.World.CurrentWeather,
		"clock_minutes":   s.World.ClockMinutes,
	}
	for _, cl := range s.Clients {
		if cl.Rec == nil {
			continue
		}
		earned := 0
		for itemID, qty := range cl.Rec.ShippingBin {
			if qty > 0 {
				earned += s.Cat.SellPrice(itemID) * qty
			}
		}
		cl.Rec.ShippingBin = map[string]int{}
		cl.Rec.NpcGiftsToday = map[string]bool{}
		if earned > 0 {
			cl.Rec.Coins += earned
		}
		if cl.Rec.MaxEnergy <= 0 {
			cl.Rec.MaxEnergy = 270
		}
		cl.Rec.Energy = cl.Rec.MaxEnergy
		if cl.Rec.MaxHealth <= 0 {
			cl.Rec.MaxHealth = 100
		}
		cl.Rec.Health = cl.Rec.MaxHealth
		if cl.Rec.Fullness < 100 {
			cl.Rec.Fullness = 100
		}
		_ = s.Store.SavePlayer(cl.UID, cl.Rec)
		s.sendLocked(cl, "day_started", map[string]any{
			"world_sync": worldSync,
			"personal_sync": map[string]any{
				"coins":    cl.Rec.Coins,
				"energy":   cl.Rec.Energy,
				"health":   cl.Rec.Health,
				"fullness": cl.Rec.Fullness,
			},
			"report": map[string]any{
				"coins_earned": earned,
				"year":         s.World.CurrentYear,
				"season":       s.World.CurrentSeason,
				"day":          s.World.CurrentDay,
			},
		})
		if cl.Rec.CurrentSceneID == "cottage_yard" && cl.FarmOwner != "" {
			f := s.GetOrLoadFarmLocked(cl.FarmOwner)
			s.sendLocked(cl, "private_farm_sync", map[string]any{
				"owner_uid":    cl.FarmOwner,
				"farm_view":    s.buildFarmViewLocked(f, cl.UID),
				"switch_scene": false,
			})
		}
	}
}

func (s *Server) SaveAll() {
	s.mu.Lock()
	defer s.mu.Unlock()
	_ = s.Store.SaveWorld(&s.World)
	_ = s.Store.SaveSocial(s.Social)
	_ = s.Store.SaveMarket(s.Market)
	_ = s.Store.SaveEvents(s.Events)
	for _, cl := range s.Clients {
		if cl.Rec != nil {
			_ = s.Store.SavePlayer(cl.UID, cl.Rec)
		}
	}
	for uid, f := range s.Farm.Farms {
		_ = s.Store.SaveFarm(uid, f)
	}
}

func (s *Server) serializeMonsters(mons map[string]*world.Monster) []map[string]any {
	out := make([]map[string]any, 0, len(mons))
	for _, m := range mons {
		out = append(out, map[string]any{
			"id":        m.ID,
			"archetype": m.Archetype,
			"is_boss":   m.IsBoss,
			"name":      m.Name,
			"x":         m.Pos.X,
			"y":         m.Pos.Y,
			"hp":        m.HP,
			"max_hp":    m.MaxHP,
			"alive":     m.Alive,
		})
	}
	return out
}

func (s *Server) HandleHealth(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Access-Control-Allow-Origin", "*")
	w.Header().Set("Access-Control-Allow-Methods", "GET, OPTIONS")
	w.Header().Set("Cache-Control", "no-store, max-age=0")
	if r.Method == http.MethodOptions {
		w.WriteHeader(http.StatusNoContent)
		return
	}
	w.Header().Set("Content-Type", "application/json; charset=utf-8")
	var ms runtime.MemStats
	runtime.ReadMemStats(&ms)
	s.mu.Lock()
	payload := map[string]any{
		"status":           "ok",
		"engine":           "cozyzone-go",
		"server_version":   ServerVersion,
		"protocol_version": ProtocolVersion,
		"online_players":   len(s.Clients),
		"max_players":      s.MaxPlayers,
		"year":             s.World.CurrentYear,
		"season":           s.World.CurrentSeason,
		"day":              s.World.CurrentDay,
		"clock_minutes":    s.World.ClockMinutes,
		"weather":          s.World.CurrentWeather,
		"listings_count":   len(s.Market.Listings),
		"anticheat_blocks": s.AntiCheatBlocks.Load(),
		"mem_alloc_mb":     float64(ms.Alloc) / 1048576.0,
		"uptime_sec":       int64(time.Since(s.startedAt).Seconds()),
	}
	s.mu.Unlock()
	_ = json.NewEncoder(w).Encode(payload)
}

func (s *Server) HandleStatusPage(w http.ResponseWriter, r *http.Request) {
	if r.URL.Path != "/" {
		http.NotFound(w, r)
		return
	}
	w.Header().Set("Content-Type", "text/html; charset=utf-8")
	w.Header().Set("Cache-Control", "no-store, max-age=0")
	_, _ = w.Write([]byte(statusPageHTML))
}

const statusPageHTML = `<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width, initial-scale=1.0" />
<title>微风山谷 · 公共服务器实时状态 — Cozy Zone</title>
<style>
  :root { --bg:#faf3e0; --card:#fffaf0; --oak:#4a2e1b; --muted:#6b4e37; --wood:#cfa976; --green:#2e6b4e; }
  * { box-sizing:border-box; }
  body { margin:0; min-height:100vh; display:flex; align-items:center; justify-content:center; padding:20px;
    font-family:"Noto Sans SC","Microsoft YaHei UI","PingFang SC",sans-serif; color:var(--oak);
    background:radial-gradient(circle at 18% 12%,rgba(244,190,79,.22),transparent 40%),
               radial-gradient(circle at 82% 88%,rgba(68,143,103,.18),transparent 42%),var(--bg); }
  .panel { width:min(440px,100%); background:var(--card); border:2.5px solid var(--wood); border-radius:20px;
    padding:22px 24px; box-shadow:0 16px 40px rgba(74,46,27,.14); }
  .head { display:flex; align-items:center; justify-content:space-between; gap:10px; margin-bottom:16px; }
  .title { font-size:1.08rem; font-weight:800; display:flex; align-items:center; gap:8px; }
  .dot { width:10px; height:10px; border-radius:50%; background:#22c55e; box-shadow:0 0 0 4px rgba(34,197,94,.22); flex-shrink:0; }
  .dot.warn { background:#f59e0b; box-shadow:0 0 0 4px rgba(245,158,11,.22); }
  .sub { font-size:.78rem; font-weight:700; color:var(--green); background:#e4f2e8; padding:3px 10px; border-radius:999px; }
  .players-row { display:flex; justify-content:space-between; font-size:.94rem; font-weight:700; margin-bottom:7px; }
  .bar { height:10px; border-radius:999px; background:#efe1c0; border:1px solid var(--wood); overflow:hidden; margin-bottom:16px; }
  .bar-fill { height:100%; width:0%; border-radius:999px; background:linear-gradient(90deg,#3c865f,#62b382); transition:width .45s ease; }
  .grid { display:grid; grid-template-columns:1fr 1fr; gap:10px; margin-bottom:14px; }
  .cell { background:var(--bg); border:1.5px solid rgba(207,169,118,.75); border-radius:12px; padding:10px 12px; }
  .cell label { display:block; font-size:.74rem; color:var(--muted); margin-bottom:2px; }
  .cell strong { font-size:.94rem; color:var(--oak); }
  .chips { display:flex; flex-wrap:wrap; gap:8px; margin-bottom:14px; }
  .chip { font-size:.78rem; font-weight:700; color:var(--muted); background:#f5ead0; border:1px solid rgba(207,169,118,.7); padding:3px 10px; border-radius:999px; }
  .foot { display:flex; align-items:center; justify-content:space-between; gap:10px; padding-top:12px; border-top:1px dashed var(--wood); font-size:.8rem; color:var(--muted); }
  .actions { display:flex; gap:8px; }
  button, a.btn { border:1.5px solid var(--wood); background:var(--card); color:var(--oak); font-weight:700;
    font-size:.8rem; padding:6px 12px; border-radius:8px; cursor:pointer; text-decoration:none; }
  button:hover, a.btn:hover { background:#f1e3c4; }
  .btn-go { background:var(--green); color:#fff; border-color:#1f4c34; }
  .btn-go:hover { background:#3c865f; }
</style>
</head>
<body>
  <main class="panel">
    <div class="head">
      <div class="title"><span class="dot warn" id="dot"></span><span id="title">微风山谷 · 公共服务器</span></div>
      <span class="sub" id="sub">检测中</span>
    </div>
    <div class="players-row"><span>👥 在线玩家</span><span id="players">— / —</span></div>
    <div class="bar"><div class="bar-fill" id="bar"></div></div>
    <div class="grid">
      <div class="cell"><label>游戏日期</label><strong id="date">读取中…</strong></div>
      <div class="cell"><label>当前天气</label><strong id="weather">读取中…</strong></div>
      <div class="cell"><label>游戏时间</label><strong id="clock">读取中…</strong></div>
      <div class="cell"><label>连续运行</label><strong id="uptime">读取中…</strong></div>
    </div>
    <div class="chips">
      <span class="chip" id="ac">🛡️ 反作弊拦截 —</span>
      <span class="chip" id="listings">🏪 集市寄售 —</span>
      <span class="chip" id="addr">直连 8.139.5.28:7778</span>
    </div>
    <div class="foot">
      <span id="meta">每 30 秒自动刷新</span>
      <div class="actions">
        <button id="refresh" type="button">↻ 刷新</button>
        <a class="btn btn-go" href="https://miatxxx.github.io/cozy-zone/">返回官网</a>
      </div>
    </div>
  </main>
<script>
const S = { spring:"🌸 春季", summer:"☀️ 夏季", autumn:"🍁 秋季", winter:"❄️ 冬季" };
const W = { sunny:"☀️ 晴天", cloudy:"⛅ 多云", rainy:"🌧️ 下雨", thunderstorm:"⛈️ 雷阵雨", light_snow:"❄️ 小雪", heavy_snow:"🌨️ 大雪" };
function fmtClock(m) {
  const n = Math.max(0, Number(m || 360));
  const h = Math.floor(n / 60) % 24, mm = n % 60;
  const tag = h < 6 ? "深夜" : h < 9 ? "清晨" : h < 12 ? "上午" : h < 17 ? "午后" : h < 20 ? "傍晚" : "夜晚";
  return String(h).padStart(2,"0") + ":" + String(mm).padStart(2,"0") + " " + tag;
}
function fmtUp(s) {
  s = Math.max(0, Math.floor(Number(s || 0)));
  const d = Math.floor(s / 86400), h = Math.floor((s % 86400) / 3600), m = Math.floor((s % 3600) / 60);
  if (d > 0) return "运行 " + d + " 天 " + h + " 小时";
  if (h > 0) return "运行 " + h + " 小时 " + m + " 分钟";
  return "运行 " + Math.max(1, m) + " 分钟";
}
async function load() {
  const dot = document.getElementById("dot");
  try {
    const r = await fetch("/health", { cache: "no-store" });
    if (!r.ok) throw new Error(r.status);
    const d = await r.json();
    const cur = d.online_players || 0, max = d.max_players || 200;
    dot.className = "dot";
    document.getElementById("sub").textContent = "运行正常";
    document.getElementById("players").textContent = cur + " / " + max;
    document.getElementById("bar").style.width = Math.min(100, (cur / Math.max(1, max)) * 100) + "%";
    document.getElementById("date").textContent = (S[d.season] || d.season) + "第 " + d.day + " 天";
    document.getElementById("weather").textContent = W[d.weather] || d.weather;
    document.getElementById("clock").textContent = fmtClock(d.clock_minutes);
    document.getElementById("uptime").textContent = fmtUp(d.uptime_sec);
    document.getElementById("ac").textContent = "🛡️ 反作弊拦截 " + (d.anticheat_blocks || 0) + " 次";
    document.getElementById("listings").textContent = "🏪 集市寄售 " + (d.listings_count || 0) + " 件";
    const t = new Date();
    document.getElementById("meta").textContent = "每 30 秒自动刷新 · " + t.toTimeString().slice(0,8);
  } catch (e) {
    dot.className = "dot warn";
    document.getElementById("sub").textContent = "暂不可达";
    document.getElementById("meta").textContent = "拉取失败，点击刷新重试";
  }
}
document.getElementById("refresh").addEventListener("click", load);
load();
setInterval(() => { if (!document.hidden) load(); }, 30000);
</script>
</body>
</html>`
