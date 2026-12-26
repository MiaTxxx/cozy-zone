package market

import (
	"fmt"
	"sort"
	"strings"
	"sync/atomic"
	"time"

	"cozyzone-server/internal/catalog"
)

const (
	MaxStalls    = 8
	MaxUnitPrice = 99999
)

type Stall struct {
	StallID   string `json:"stall_id"`
	OwnerUID  string `json:"owner_uid"`
	OwnerName string `json:"owner_name"`
	Title     string `json:"title"`
}

type Listing struct {
	ListingID   string `json:"listing_id"`
	SellerUID   string `json:"seller_uid"`
	SellerName  string `json:"seller_name"`
	ItemID      string `json:"item_id"`
	Qty         int    `json:"qty"`
	UnitPrice   int    `json:"unit_price"`
	StallID     string `json:"stall_id"`
	CreatedUnix int64  `json:"created_unix"`
}

type ListingView struct {
	Listing
	RefPrice int    `json:"ref_price"`
	ItemName string `json:"item_name"`
}

type FaceTrade struct {
	TradeID    string         `json:"trade_id"`
	PeerA      int64          `json:"peer_a"`
	UIDA       string         `json:"uid_a"`
	NameA      string         `json:"name_a"`
	CoinsA     int            `json:"coins_a"`
	ItemsA     map[string]int `json:"items_a"`
	ConfirmedA bool           `json:"confirmed_a"`
	PeerB      int64          `json:"peer_b"`
	UIDB       string         `json:"uid_b"`
	NameB      string         `json:"name_b"`
	CoinsB     int            `json:"coins_b"`
	ItemsB     map[string]int `json:"items_b"`
	ConfirmedB bool           `json:"confirmed_b"`
	Closed     bool           `json:"closed,omitempty"`
	Committed  bool           `json:"committed,omitempty"`
}

type Service struct {
	Stalls     map[string]*Stall     `json:"stalls"`
	Listings   map[string]*Listing   `json:"listings"`
	FaceTrades map[string]*FaceTrade `json:"-"`
	seq        atomic.Int64
}

func New() *Service {
	s := &Service{
		Stalls:     map[string]*Stall{},
		Listings:   map[string]*Listing{},
		FaceTrades: map[string]*FaceTrade{},
	}
	s.EnsureMaps()
	return s
}

func (s *Service) EnsureMaps() {
	if s.Stalls == nil {
		s.Stalls = map[string]*Stall{}
	}
	for i := 0; i < MaxStalls; i++ {
		sid := fmt.Sprintf("stall_%d", i)
		if s.Stalls[sid] == nil {
			s.Stalls[sid] = &Stall{StallID: sid, Title: "空置摊位"}
		}
	}
	if s.Listings == nil {
		s.Listings = map[string]*Listing{}
	}
	if s.FaceTrades == nil {
		s.FaceTrades = map[string]*FaceTrade{}
	}
}

func (s *Service) ClaimStall(stallID, ownerUID, ownerName, title string) (bool, string) {
	s.EnsureMaps()
	st, ok := s.Stalls[stallID]
	if !ok {
		return false, "无效的摊位编号"
	}
	if st.OwnerUID != "" && st.OwnerUID != ownerUID {
		return false, fmt.Sprintf("该摊位已被 %s 布置使用", st.OwnerName)
	}
	for k, other := range s.Stalls {
		if k != stallID && other.OwnerUID == ownerUID {
			other.OwnerUID = ""
			other.OwnerName = ""
			other.Title = "空置摊位"
		}
	}
	clean := strings.TrimSpace(title)
	if clean == "" {
		clean = ownerName + "的小摊"
	}
	st.OwnerUID = ownerUID
	st.OwnerName = ownerName
	st.Title = clean
	for _, l := range s.Listings {
		if l.SellerUID == ownerUID {
			l.StallID = stallID
		}
	}
	return true, "摊位布置完成！"
}

func (s *Service) CreateListing(cat *catalog.Catalog, sellerUID, sellerName string, inv map[string]int, itemID string, qty, unitPrice int, stallID string) (bool, *Listing, string) {
	s.EnsureMaps()
	if !cat.IsValidItem(itemID) {
		return false, nil, "该物品不可上架交易"
	}
	if qty <= 0 || inv[itemID] < qty {
		return false, nil, "背包中该物品数量不足"
	}
	price := max(1, min(MaxUnitPrice, unitPrice))
	if stallID != "" {
		st, ok := s.Stalls[stallID]
		if !ok || st.OwnerUID != sellerUID {
			stallID = ""
		}
	}
	if stallID == "" {
		for sid, st := range s.Stalls {
			if st.OwnerUID == sellerUID {
				stallID = sid
				break
			}
		}
	}
	// Escrow items immediately from seller's inventory!
	inv[itemID] -= qty
	lid := fmt.Sprintf("ls_%d_%d", time.Now().Unix(), s.seq.Add(1))
	l := &Listing{
		ListingID:   lid,
		SellerUID:   sellerUID,
		SellerName:  sellerName,
		ItemID:      itemID,
		Qty:         qty,
		UnitPrice:   price,
		StallID:     stallID,
		CreatedUnix: time.Now().Unix(),
	}
	s.Listings[lid] = l
	return true, l, ""
}

type BuyResult struct {
	OK        bool
	SellerUID string
	ItemID    string
	Qty       int
	TotalCost int
	Message   string
}

func (s *Service) BuyListing(buyerUID string, buyerCoins *int, buyerInv map[string]int, listingID string, qty int) BuyResult {
	s.EnsureMaps()
	l, ok := s.Listings[listingID]
	if !ok || l.Qty <= 0 {
		return BuyResult{Message: "商品已售罄或已下架"}
	}
	if l.SellerUID == buyerUID {
		return BuyResult{Message: "不能购买自己上架的商品"}
	}
	if qty <= 0 || qty > l.Qty {
		return BuyResult{Message: "库存不足，已被其他玩家买走"}
	}
	cost := qty * l.UnitPrice
	if *buyerCoins < cost {
		return BuyResult{Message: fmt.Sprintf("金币不足，需要 %d G", cost)}
	}
	*buyerCoins -= cost
	buyerInv[l.ItemID] += qty
	l.Qty -= qty
	if l.Qty <= 0 {
		delete(s.Listings, listingID)
	}
	return BuyResult{
		OK:        true,
		SellerUID: l.SellerUID,
		ItemID:    l.ItemID,
		Qty:       qty,
		TotalCost: cost,
	}
}

func (s *Service) CancelListing(sellerUID, listingID string) (bool, string, int, string) {
	s.EnsureMaps()
	l, ok := s.Listings[listingID]
	if !ok {
		return false, "", 0, "挂单不存在或已售罄"
	}
	if l.SellerUID != sellerUID {
		return false, "", 0, "只能撤回自己上架的商品"
	}
	itemID, qty := l.ItemID, l.Qty
	delete(s.Listings, listingID)
	return true, itemID, qty, ""
}

func (s *Service) Search(cat *catalog.Catalog, query, stallFilter, sortBy string) []ListingView {
	s.EnsureMaps()
	q := strings.ToLower(strings.TrimSpace(query))
	out := make([]ListingView, 0, len(s.Listings))
	for _, l := range s.Listings {
		if l.Qty <= 0 {
			continue
		}
		if stallFilter != "" && l.StallID != stallFilter {
			continue
		}
		nm := cat.ItemName(l.ItemID)
		if q != "" && !strings.Contains(strings.ToLower(nm), q) && !strings.Contains(strings.ToLower(l.ItemID), q) && !strings.Contains(strings.ToLower(l.SellerName), q) {
			continue
		}
		out = append(out, ListingView{
			Listing:  *l,
			RefPrice: cat.SellPrice(l.ItemID),
			ItemName: nm,
		})
	}
	sort.Slice(out, func(i, j int) bool {
		switch sortBy {
		case "price_desc":
			return out[i].UnitPrice > out[j].UnitPrice
		case "newest":
			return out[i].CreatedUnix > out[j].CreatedUnix
		default:
			return out[i].UnitPrice < out[j].UnitPrice
		}
	})
	return out
}

func (s *Service) StallsSnapshot() []map[string]any {
	s.EnsureMaps()
	out := make([]map[string]any, 0, MaxStalls)
	for i := 0; i < MaxStalls; i++ {
		sid := fmt.Sprintf("stall_%d", i)
		st := s.Stalls[sid]
		cnt := 0
		feat := ""
		for _, l := range s.Listings {
			if l.StallID == sid {
				cnt++
				if feat == "" {
					feat = l.ItemID
				}
			}
		}
		out = append(out, map[string]any{
			"stall_id":      st.StallID,
			"owner_uid":     st.OwnerUID,
			"owner_name":    st.OwnerName,
			"title":         st.Title,
			"listing_count": cnt,
			"featured_item": feat,
		})
	}
	return out
}

// ---------------- Anti-Scam Face-to-Face Trade ----------------

func (s *Service) OpenFaceTrade(peerA int64, uidA, nameA string, peerB int64, uidB, nameB string) (bool, *FaceTrade, string) {
	s.EnsureMaps()
	if uidA == uidB || peerA == peerB {
		return false, nil, "不能与自己发起面对面交易"
	}
	for _, t := range s.FaceTrades {
		if t.PeerA == peerA || t.PeerB == peerA || t.PeerA == peerB || t.PeerB == peerB {
			return false, nil, "有一方正在进行面对面交易中"
		}
	}
	tid := fmt.Sprintf("tr_%d_%d", time.Now().Unix(), s.seq.Add(1))
	ft := &FaceTrade{
		TradeID: tid,
		PeerA:   peerA, UIDA: uidA, NameA: nameA, ItemsA: map[string]int{},
		PeerB: peerB, UIDB: uidB, NameB: nameB, ItemsB: map[string]int{},
	}
	s.FaceTrades[tid] = ft
	return true, ft, ""
}

// UpdateFaceOffer resets BOTH confirmed_a and confirmed_b on ANY edit!
func (s *Service) UpdateFaceOffer(tradeID string, peerID int64, playerCoins int, playerInv map[string]int, coins int, items map[string]int) (bool, *FaceTrade, string) {
	ft, ok := s.FaceTrades[tradeID]
	if !ok {
		return false, nil, "交易会话已关闭"
	}
	cleanCoins := max(0, min(coins, playerCoins))
	cleanItems := map[string]int{}
	for k, v := range items {
		if v > 0 && playerInv[k] >= v {
			cleanItems[k] = v
		}
	}
	if peerID == ft.PeerA {
		ft.CoinsA = cleanCoins
		ft.ItemsA = cleanItems
	} else if peerID == ft.PeerB {
		ft.CoinsB = cleanCoins
		ft.ItemsB = cleanItems
	} else {
		return false, nil, "无权操作此交易"
	}
	// Anti-scam invariant: any edit resets BOTH sides' confirmations!
	ft.ConfirmedA = false
	ft.ConfirmedB = false
	return true, ft, ""
}

func (s *Service) ConfirmFaceTrade(tradeID string, peerID int64, coinsA *int, invA map[string]int, coinsB *int, invB map[string]int) (ok bool, committed bool, ft *FaceTrade, msg string) {
	ft, exists := s.FaceTrades[tradeID]
	if !exists {
		return false, false, nil, "交易会话已关闭"
	}
	if peerID == ft.PeerA {
		ft.ConfirmedA = true
	} else if peerID == ft.PeerB {
		ft.ConfirmedB = true
	} else {
		return false, false, nil, "无权操作此交易"
	}
	if !ft.ConfirmedA || !ft.ConfirmedB {
		return true, false, ft, ""
	}
	// Final atomic balance verification before swap
	if *coinsA < ft.CoinsA || *coinsB < ft.CoinsB {
		ft.ConfirmedA, ft.ConfirmedB = false, false
		return false, false, ft, "金币不足，请重新确认"
	}
	for k, v := range ft.ItemsA {
		if invA[k] < v {
			ft.ConfirmedA, ft.ConfirmedB = false, false
			return false, false, ft, "物品数量不足，请重新确认"
		}
	}
	for k, v := range ft.ItemsB {
		if invB[k] < v {
			ft.ConfirmedA, ft.ConfirmedB = false, false
			return false, false, ft, "物品数量不足，请重新确认"
		}
	}
	// Atomic swap!
	*coinsA = *coinsA - ft.CoinsA + ft.CoinsB
	*coinsB = *coinsB - ft.CoinsB + ft.CoinsA
	for k, v := range ft.ItemsA {
		invA[k] -= v
		invB[k] += v
	}
	for k, v := range ft.ItemsB {
		invB[k] -= v
		invA[k] += v
	}
	ft.Closed = true
	ft.Committed = true
	delete(s.FaceTrades, tradeID)
	return true, true, ft, "面对面交易完成！"
}

func (s *Service) CancelFaceTrade(tradeID string) *FaceTrade {
	ft, ok := s.FaceTrades[tradeID]
	if !ok {
		return nil
	}
	ft.Closed = true
	ft.Committed = false
	delete(s.FaceTrades, tradeID)
	return ft
}

func (s *Service) FindTradeForPeer(peerID int64) *FaceTrade {
	for _, ft := range s.FaceTrades {
		if ft.PeerA == peerID || ft.PeerB == peerID {
			return ft
		}
	}
	return nil
}
