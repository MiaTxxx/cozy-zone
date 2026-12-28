package farm

import (
	"fmt"
	"math/rand"
	"slices"
	"time"

	"cozyzone-server/internal/catalog"
)

const EvictionDurationMs int64 = 10_000

type AccessConfig struct {
	Mode            string   `json:"mode"` // apply | open_friends | invite_only | closed
	PermanentPasses []string `json:"permanent_passes"`
}

type FriendPerms struct {
	CanVisit     bool `json:"can_visit"`
	CanWater     bool `json:"can_water"`
	CanPlant     bool `json:"can_plant"`
	CanHarvest   bool `json:"can_harvest"`
	CanDecorate  bool `json:"can_decorate"`
	AllowOffline bool `json:"allow_offline"`
}

type HarvestRule struct {
	Mode       string `json:"mode"`        // proxy | split | shared
	VisitorPct int    `json:"visitor_pct"` // 0..100
}

type PlotState struct {
	Crop      string  `json:"crop"`
	Stage     int     `json:"stage"`
	Growth    float64 `json:"growth"`
	Watered   bool    `json:"watered"`
	PlantedBy string  `json:"planted_by,omitempty"`
}

type ChestBucket struct {
	OwnerDep      int `json:"owner_dep"`
	FriendDep     int `json:"friend_dep"`
	SharedHarvest int `json:"shared_harvest"`
}

type SharedChest struct {
	Items map[string]*ChestBucket `json:"items"`
}

type Farm struct {
	OwnerUID        string                    `json:"owner_uid"`
	Access          AccessConfig              `json:"access"`
	FriendPerms     map[string]FriendPerms    `json:"friend_perms"`
	HarvestRules    map[string]HarvestRule    `json:"harvest_rules"`
	SplitRemainders map[string]map[string]int `json:"split_remainders"`
	SharedChests    map[string]*SharedChest   `json:"shared_chests"`
	FarmPlots       map[string]*PlotState     `json:"farm_plots"`
	TilledPlots     map[string]any            `json:"tilled_plots"`
	PlotFertilizers map[string]string         `json:"plot_fertilizers"`
	PlacedMachines  []map[string]any          `json:"placed_machines"`
	FarmhouseLevel  int                       `json:"farmhouse_level"`
	FarmBuildings   map[string]bool           `json:"farm_buildings"`
}

type Eviction struct {
	PeerID     int64
	OwnerUID   string
	VisitorUID string
	DeadlineMs int64
}

type Service struct {
	Farms         map[string]*Farm
	EntryTickets  map[string]map[string]int64 // owner -> visitor -> expiry unix
	Applications  map[string][]string         // owner -> visitor uids
	EvictingPeers map[int64]*Eviction
}

func New() *Service {
	return &Service{
		Farms:         map[string]*Farm{},
		EntryTickets:  map[string]map[string]int64{},
		Applications:  map[string][]string{},
		EvictingPeers: map[int64]*Eviction{},
	}
}

func DefaultFarm(ownerUID string) *Farm {
	return &Farm{
		OwnerUID:        ownerUID,
		Access:          AccessConfig{Mode: "apply", PermanentPasses: []string{}},
		FriendPerms:     map[string]FriendPerms{},
		HarvestRules:    map[string]HarvestRule{},
		SplitRemainders: map[string]map[string]int{},
		SharedChests:    map[string]*SharedChest{},
		FarmPlots:       map[string]*PlotState{},
		TilledPlots:     map[string]any{},
		PlotFertilizers: map[string]string{},
		PlacedMachines:  []map[string]any{},
		FarmhouseLevel:  1,
		FarmBuildings:   map[string]bool{},
	}
}

func (f *Farm) EnsureMaps() {
	if f.Access.Mode == "" {
		f.Access.Mode = "apply"
	}
	if f.Access.PermanentPasses == nil {
		f.Access.PermanentPasses = []string{}
	}
	if f.FriendPerms == nil {
		f.FriendPerms = map[string]FriendPerms{}
	}
	if f.HarvestRules == nil {
		f.HarvestRules = map[string]HarvestRule{}
	}
	if f.SplitRemainders == nil {
		f.SplitRemainders = map[string]map[string]int{}
	}
	if f.SharedChests == nil {
		f.SharedChests = map[string]*SharedChest{}
	}
	if f.FarmPlots == nil {
		f.FarmPlots = map[string]*PlotState{}
	}
	if f.TilledPlots == nil {
		f.TilledPlots = map[string]any{}
	}
	if f.PlotFertilizers == nil {
		f.PlotFertilizers = map[string]string{}
	}
	if f.PlacedMachines == nil {
		f.PlacedMachines = []map[string]any{}
	}
	if f.FarmBuildings == nil {
		f.FarmBuildings = map[string]bool{}
	}
	if f.FarmhouseLevel <= 0 {
		f.FarmhouseLevel = 1
	}
}

func DefaultFriendPerms() FriendPerms {
	return FriendPerms{CanVisit: false, CanWater: true}
}

func (f *Farm) GetPerms(friendUID string) FriendPerms {
	f.EnsureMaps()
	if p, ok := f.FriendPerms[friendUID]; ok {
		return p
	}
	return DefaultFriendPerms()
}

func (f *Farm) GetHarvestRule(friendUID string) HarvestRule {
	f.EnsureMaps()
	if r, ok := f.HarvestRules[friendUID]; ok {
		return r
	}
	return HarvestRule{Mode: "proxy", VisitorPct: 0}
}

func (s *Service) SetAccessMode(f *Farm, mode string) {
	f.EnsureMaps()
	switch mode {
	case "open_friends", "apply", "invite_only", "closed":
		f.Access.Mode = mode
	}
}

func (s *Service) SetPermanentPass(f *Farm, friendUID string, granted bool) {
	f.EnsureMaps()
	if granted {
		if !slices.Contains(f.Access.PermanentPasses, friendUID) {
			f.Access.PermanentPasses = append(f.Access.PermanentPasses, friendUID)
		}
	} else {
		f.Access.PermanentPasses = slices.DeleteFunc(f.Access.PermanentPasses, func(x string) bool { return x == friendUID })
	}
}

func (s *Service) GrantTicket(ownerUID, visitorUID string) {
	if s.EntryTickets[ownerUID] == nil {
		s.EntryTickets[ownerUID] = map[string]int64{}
	}
	s.EntryTickets[ownerUID][visitorUID] = time.Now().Unix() + 1800
}

func (s *Service) RevokeTicket(ownerUID, visitorUID string) {
	if s.EntryTickets[ownerUID] != nil {
		delete(s.EntryTickets[ownerUID], visitorUID)
	}
}

func (s *Service) hasTicket(ownerUID, visitorUID string) bool {
	if s.EntryTickets[ownerUID] == nil {
		return false
	}
	exp, ok := s.EntryTickets[ownerUID][visitorUID]
	if !ok {
		return false
	}
	if time.Now().Unix() > exp {
		delete(s.EntryTickets[ownerUID], visitorUID)
		return false
	}
	return true
}

func (s *Service) CanEnter(f *Farm, visitorUID string, isFriend, ownerOnline bool) (bool, string, string) {
	f.EnsureMaps()
	if visitorUID == f.OwnerUID {
		return true, "owner", ""
	}
	if !isFriend {
		return false, "not_friend", "仅农场主的好友可以串门访问"
	}
	if f.Access.Mode == "closed" {
		return false, "closed", "农场主人当前已设为禁止访问"
	}
	perms := f.GetPerms(visitorUID)
	if !ownerOnline {
		// Permanent pass does NOT auto-grant offline entry!
		if !perms.AllowOffline {
			return false, "owner_offline", "农场主人离线，且未对你开放离线访问权限"
		}
		return true, "offline_allowed", ""
	}
	if slices.Contains(f.Access.PermanentPasses, visitorUID) {
		return true, "permanent_pass", ""
	}
	if f.Access.Mode == "open_friends" {
		return true, "open_friends", ""
	}
	if perms.CanVisit || s.hasTicket(f.OwnerUID, visitorUID) {
		return true, "approved", ""
	}
	if f.Access.Mode == "invite_only" {
		return false, "invite_only", "该农场仅限主人邀请进入"
	}
	return false, "need_apply", "需要向农场主人发送串门申请"
}

func (s *Service) StartEviction(peerID int64, ownerUID, visitorUID string, nowMs int64) int64 {
	if nowMs <= 0 {
		nowMs = time.Now().UnixMilli()
	}
	dl := nowMs + EvictionDurationMs
	s.EvictingPeers[peerID] = &Eviction{
		PeerID:     peerID,
		OwnerUID:   ownerUID,
		VisitorUID: visitorUID,
		DeadlineMs: dl,
	}
	return dl
}

func (s *Service) IsEvicting(peerID int64) bool {
	_, ok := s.EvictingPeers[peerID]
	return ok
}

func (s *Service) CancelEviction(peerID int64) {
	delete(s.EvictingPeers, peerID)
}

func (s *Service) PollExpiredEvictions(nowMs int64) []*Eviction {
	var expired []*Eviction
	for pid, ev := range s.EvictingPeers {
		if nowMs >= ev.DeadlineMs {
			expired = append(expired, ev)
			delete(s.EvictingPeers, pid)
		}
	}
	return expired
}

func (s *Service) CanPerform(f *Farm, actorUID string, peerID int64, perm string, isFriend bool) (bool, string) {
	if actorUID == f.OwnerUID {
		return true, ""
	}
	if s.IsEvicting(peerID) {
		return false, "你的进门权限已被撤销，无法继续操作"
	}
	if !isFriend {
		return false, "你不是该农场主的好友"
	}
	p := f.GetPerms(actorUID)
	ok := false
	label := perm
	switch perm {
	case "can_water":
		ok, label = p.CanWater, "浇水"
	case "can_plant":
		ok, label = p.CanPlant, "种植"
	case "can_harvest":
		ok, label = p.CanHarvest, "收获"
	case "can_decorate":
		ok, label = p.CanDecorate, "装修"
	}
	if !ok {
		return false, fmt.Sprintf("农场主人未向你开放「%s」权限", label)
	}
	return true, ""
}

type HarvestSettlement struct {
	Mode         string
	VisitorItems map[string]int
	VisitorCoins int
	OwnerItems   map[string]int
	OwnerCoins   int
	SharedItems  map[string]int
}

// SettleFriendHarvest applies exact integer remainder accumulation (proxy / split / shared).
// Seeds ALWAYS belong 100% to the farm owner.
func (s *Service) SettleFriendHarvest(f *Farm, friendUID, produceItem, seedItem string, produceQty, qualityCoins int) HarvestSettlement {
	f.EnsureMaps()
	rule := f.GetHarvestRule(friendUID)
	out := HarvestSettlement{
		Mode:         rule.Mode,
		VisitorItems: map[string]int{},
		OwnerItems:   map[string]int{},
		SharedItems:  map[string]int{},
	}
	if seedItem != "" && produceQty > 0 {
		out.OwnerItems[seedItem] += produceQty
	}
	switch rule.Mode {
	case "shared":
		s.DepositSharedHarvest(f, friendUID, produceItem, produceQty)
		out.SharedItems[produceItem] = produceQty
		out.OwnerCoins = qualityCoins
		return out
	case "split":
		pct := max(0, min(100, rule.VisitorPct))
		rem := f.SplitRemainders[friendUID]
		if rem == nil {
			rem = map[string]int{}
			f.SplitRemainders[friendUID] = rem
		}
		cropAcc := rem[produceItem] + produceQty*pct
		vCrop := cropAcc / 100
		rem[produceItem] = cropAcc % 100
		oCrop := produceQty - vCrop
		if vCrop > 0 {
			out.VisitorItems[produceItem] = vCrop
		}
		if oCrop > 0 {
			out.OwnerItems[produceItem] += oCrop
		}
		if qualityCoins > 0 {
			coinAcc := rem["__quality_coins"] + qualityCoins*pct
			vCoins := coinAcc / 100
			rem["__quality_coins"] = coinAcc % 100
			out.VisitorCoins = vCoins
			out.OwnerCoins = qualityCoins - vCoins
		}
		return out
	default: // "proxy"
		out.OwnerItems[produceItem] += produceQty
		out.OwnerCoins = qualityCoins
		return out
	}
}

func (f *Farm) ensureChest(friendUID string) *SharedChest {
	f.EnsureMaps()
	ch := f.SharedChests[friendUID]
	if ch == nil {
		ch = &SharedChest{Items: map[string]*ChestBucket{}}
		f.SharedChests[friendUID] = ch
	}
	if ch.Items == nil {
		ch.Items = map[string]*ChestBucket{}
	}
	return ch
}

func (s *Service) DepositSharedHarvest(f *Farm, friendUID, itemID string, qty int) {
	if qty <= 0 || itemID == "" {
		return
	}
	ch := f.ensureChest(friendUID)
	b := ch.Items[itemID]
	if b == nil {
		b = &ChestBucket{}
		ch.Items[itemID] = b
	}
	b.SharedHarvest += qty
}

func (s *Service) DepositChest(f *Farm, actorUID, friendUID, itemID string, qty int) (bool, string) {
	if actorUID != f.OwnerUID && actorUID != friendUID {
		return false, "你无权存取此双人共享仓库"
	}
	if qty <= 0 {
		return false, "数量无效"
	}
	ch := f.ensureChest(friendUID)
	b := ch.Items[itemID]
	if b == nil {
		b = &ChestBucket{}
		ch.Items[itemID] = b
	}
	if actorUID == f.OwnerUID {
		b.OwnerDep += qty
	} else {
		b.FriendDep += qty
	}
	return true, ""
}

// WithdrawChest follows approved withdrawal order: shared_harvest first, then withdrawer's own deposit.
// Partner's personal deposit is strictly protected.
func (s *Service) WithdrawChest(f *Farm, actorUID, friendUID, itemID string, qty int) (bool, int, string) {
	if actorUID != f.OwnerUID && actorUID != friendUID {
		return false, 0, "你无权存取此双人共享仓库"
	}
	if qty <= 0 {
		return false, 0, "数量无效"
	}
	ch := f.ensureChest(friendUID)
	b := ch.Items[itemID]
	if b == nil {
		return false, 0, "仓库中没有该物品"
	}
	isOwner := actorUID == f.OwnerUID
	ownDep := b.FriendDep
	if isOwner {
		ownDep = b.OwnerDep
	}
	avail := b.SharedHarvest + ownDep
	if avail <= 0 {
		return false, 0, "该格剩余为对方个人存入物品，无法取走"
	}
	take := min(qty, avail)
	fromShared := min(take, b.SharedHarvest)
	fromOwn := take - fromShared
	b.SharedHarvest -= fromShared
	if isOwner {
		b.OwnerDep -= fromOwn
	} else {
		b.FriendDep -= fromOwn
	}
	if b.OwnerDep+b.FriendDep+b.SharedHarvest <= 0 {
		delete(ch.Items, itemID)
	}
	return true, take, ""
}

func (s *Service) ChestView(f *Farm, actorUID, friendUID string) (bool, map[string]any, string) {
	if actorUID != f.OwnerUID && actorUID != friendUID {
		return false, nil, "无权查看他人的双人共享仓库"
	}
	ch := f.ensureChest(friendUID)
	items := make([]map[string]any, 0, len(ch.Items))
	for iid, b := range ch.Items {
		tot := b.OwnerDep + b.FriendDep + b.SharedHarvest
		if tot <= 0 {
			continue
		}
		items = append(items, map[string]any{
			"item_id":        iid,
			"total":          tot,
			"owner_dep":      b.OwnerDep,
			"friend_dep":     b.FriendDep,
			"shared_harvest": b.SharedHarvest,
		})
	}
	return true, map[string]any{
		"ok":         true,
		"owner_uid":  f.OwnerUID,
		"friend_uid": friendUID,
		"items":      items,
	}, ""
}

type Liquidation struct {
	HasItems    bool           `json:"has_items"`
	OwnerItems  map[string]int `json:"owner_items"`
	FriendItems map[string]int `json:"friend_items"`
}

func (s *Service) PreviewLiquidation(f *Farm, friendUID string) Liquidation {
	f.EnsureMaps()
	res := Liquidation{OwnerItems: map[string]int{}, FriendItems: map[string]int{}}
	ch := f.SharedChests[friendUID]
	if ch == nil {
		return res
	}
	for iid, b := range ch.Items {
		shFriend := b.SharedHarvest / 2
		shOwner := b.SharedHarvest - shFriend // Odd +1 goes to farm owner!
		oTot := b.OwnerDep + shOwner
		fTot := b.FriendDep + shFriend
		if oTot > 0 {
			res.OwnerItems[iid] = oTot
		}
		if fTot > 0 {
			res.FriendItems[iid] = fTot
		}
	}
	res.HasItems = len(res.OwnerItems) > 0 || len(res.FriendItems) > 0
	return res
}

func (s *Service) ExecuteLiquidation(f *Farm, friendUID string) Liquidation {
	res := s.PreviewLiquidation(f, friendUID)
	delete(f.SharedChests, friendUID)
	return res
}

// SettleDay advances one game day for a single private farm (M3 offline crop protection & outdoor rain).
func SettleDay(f *Farm, cat *catalog.Catalog, season, weather string, ownerOffline bool, rng *rand.Rand) {
	f.EnsureMaps()
	hasGH := f.FarmBuildings["greenhouse"]
	hasSprinkler := false
	for _, m := range f.PlacedMachines {
		id, _ := m["id"].(string)
		if id == "sprinkler" || id == "quality_sprinkler" {
			hasSprinkler = true
			break
		}
	}
	isRainy := weather == "rainy" || weather == "storm"

	for pid, plot := range f.FarmPlots {
		if plot == nil {
			continue
		}
		crop, ok := cat.FarmCrops[plot.Crop]
		if !ok {
			continue
		}
		// Cross-season check: offline crops NEVER wither across seasons!
		protected := cat.IsCrossSeasonProtected(pid, ownerOffline, hasGH)
		if !protected && crop.Season != "" && crop.Season != season {
			delete(f.FarmPlots, pid)
			continue
		}
		// Mature crops are preserved until harvested.
		if plot.Stage >= cat.FarmMaxStage {
			plot.Watered = false
			continue
		}
		// Grow if watered; pause growth if dry.
		if plot.Watered {
			fert := f.PlotFertilizers[pid]
			step := 1.0
			if fert == "speed_gro" {
				step = 1.35
			}
			plot.Growth += step
			for plot.Growth >= 1.0 && plot.Stage < cat.FarmMaxStage {
				plot.Growth -= 1.0
				plot.Stage++
			}
		}
		// Prepare watering for the new morning: retaining soil / outdoor rain / sprinkler
		keepWet := false
		if f.PlotFertilizers[pid] == "retaining_soil" && rng != nil && rng.Float64() < 0.60 {
			keepWet = true
		}
		if isRainy && cat.IsOutdoorRainExposed("cottage_yard", pid) {
			keepWet = true
		}
		if hasSprinkler {
			keepWet = true
		}
		plot.Watered = keepWet
	}
}
