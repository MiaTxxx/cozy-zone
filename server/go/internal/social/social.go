package social

import (
	"crypto/rand"
	"fmt"
	"strings"
	"time"
)

const crockford = "23456789ABCDEFGHJKMNPQRSTUVWXYZ"

type Profile struct {
	PlayerUID    string `json:"player_uid"`
	FriendCode   string `json:"friend_code"`
	DisplayName  string `json:"display_name"`
	Gender       string `json:"gender"`
	OutfitStyle  string `json:"outfit_style"`
	HairStyle    string `json:"hair_style"`
	LastSeenUnix int64  `json:"last_seen_unix"`
}

type ProfileCard struct {
	PlayerUID   string `json:"player_uid"`
	FriendCode  string `json:"friend_code"`
	DisplayName string `json:"display_name"`
	Gender      string `json:"gender"`
	OutfitStyle string `json:"outfit_style"`
	HairStyle   string `json:"hair_style"`
	Online      bool   `json:"online"`
	Relation    string `json:"relation"`
}

type FriendRequest struct {
	FromUID     string `json:"from_uid"`
	CreatedUnix int64  `json:"created_unix"`
}

type Service struct {
	Directory       map[string]*Profile        `json:"directory"`
	CodeToUID       map[string]string          `json:"code_to_uid"`
	Friends         map[string][]string        `json:"friends"`
	PendingRequests map[string][]FriendRequest `json:"pending_requests"`
	NameOwner       map[string]string          `json:"name_owner"`
}

func New() *Service {
	return &Service{
		Directory:       map[string]*Profile{},
		CodeToUID:       map[string]string{},
		Friends:         map[string][]string{},
		PendingRequests: map[string][]FriendRequest{},
		NameOwner:       map[string]string{},
	}
}

func (s *Service) EnsureMaps() {
	if s.Directory == nil {
		s.Directory = map[string]*Profile{}
	}
	if s.CodeToUID == nil {
		s.CodeToUID = map[string]string{}
	}
	if s.Friends == nil {
		s.Friends = map[string][]string{}
	}
	if s.PendingRequests == nil {
		s.PendingRequests = map[string][]FriendRequest{}
	}
	if s.NameOwner == nil {
		s.NameOwner = map[string]string{}
	}
}

func NormalizeCode(raw string) string {
	up := strings.ToUpper(strings.TrimSpace(raw))
	var b strings.Builder
	for _, r := range up {
		if (r >= 'A' && r <= 'Z') || (r >= '0' && r <= '9') {
			b.WriteRune(r)
		}
	}
	alnum := b.String()
	alnum = strings.TrimPrefix(alnum, "CZ")
	if len(alnum) != 8 {
		return ""
	}
	return "CZ-" + alnum[:4] + "-" + alnum[4:]
}

func (s *Service) genUniqueCode() string {
	buf := make([]byte, 8)
	for range 64 {
		_, _ = rand.Read(buf)
		var b strings.Builder
		b.WriteString("CZ-")
		for i := 0; i < 8; i++ {
			if i == 4 {
				b.WriteByte('-')
			}
			b.WriteByte(crockford[int(buf[i])%len(crockford)])
		}
		code := b.String()
		if _, exists := s.CodeToUID[code]; !exists {
			return code
		}
	}
	return fmt.Sprintf("CZ-%04X-%04X", time.Now().UnixNano()&0xFFFF, (time.Now().UnixNano()>>16)&0xFFFF)
}

func (s *Service) AllocateUniqueName(desired, uid string) (string, bool) {
	s.EnsureMaps()
	base := strings.ReplaceAll(strings.TrimSpace(desired), "#", "")
	if base == "" {
		base = "旅人"
	}
	runes := []rune(base)
	if len(runes) > 16 {
		base = string(runes[:16])
	}
	// Release old name owned by this uid if different
	for k, owner := range s.NameOwner {
		if owner == uid && k != strings.ToLower(base) {
			delete(s.NameOwner, k)
		}
	}
	if owner, ok := s.NameOwner[strings.ToLower(base)]; !ok || owner == uid {
		s.NameOwner[strings.ToLower(base)] = uid
		return base, false
	}
	for n := 2; n < 9999; n++ {
		cand := fmt.Sprintf("%s#%d", base, n)
		key := strings.ToLower(cand)
		if owner, ok := s.NameOwner[key]; !ok || owner == uid {
			s.NameOwner[key] = uid
			return cand, true
		}
	}
	return base, true
}

func (s *Service) RegisterOrUpdate(uid, existingCode, name, gender, outfit, hair string) string {
	s.EnsureMaps()
	code := NormalizeCode(existingCode)
	if p, ok := s.Directory[uid]; ok && p.FriendCode != "" {
		code = p.FriendCode
	}
	if code == "" {
		code = s.genUniqueCode()
	}
	s.CodeToUID[code] = uid
	if gender != "girl" {
		gender = "boy"
	}
	if outfit != "sunnyside" {
		outfit = "classic"
	}
	if hair == "" {
		hair = "curlyhair"
	}
	s.Directory[uid] = &Profile{
		PlayerUID:    uid,
		FriendCode:   code,
		DisplayName:  name,
		Gender:       gender,
		OutfitStyle:  outfit,
		HairStyle:    hair,
		LastSeenUnix: time.Now().Unix(),
	}
	return code
}

func (s *Service) DisplayName(uid string) string {
	if p, ok := s.Directory[uid]; ok && p.DisplayName != "" {
		return p.DisplayName
	}
	if len(uid) > 8 {
		return uid[:8]
	}
	return uid
}

func (s *Service) AreFriends(a, b string) bool {
	if a == "" || b == "" || a == b {
		return false
	}
	for _, f := range s.Friends[a] {
		if f == b {
			return true
		}
	}
	return false
}

func (s *Service) relationState(viewer, target string) string {
	if viewer == target {
		return "self"
	}
	if s.AreFriends(viewer, target) {
		return "friend"
	}
	for _, r := range s.PendingRequests[target] {
		if r.FromUID == viewer {
			return "outgoing"
		}
	}
	for _, r := range s.PendingRequests[viewer] {
		if r.FromUID == target {
			return "incoming"
		}
	}
	return "none"
}

func (s *Service) BuildCard(targetUID, viewerUID string, online map[string]bool) *ProfileCard {
	p, ok := s.Directory[targetUID]
	if !ok {
		return nil
	}
	return &ProfileCard{
		PlayerUID:   p.PlayerUID,
		FriendCode:  p.FriendCode,
		DisplayName: p.DisplayName,
		Gender:      p.Gender,
		OutfitStyle: p.OutfitStyle,
		HairStyle:   p.HairStyle,
		Online:      online[targetUID],
		Relation:    s.relationState(viewerUID, targetUID),
	}
}

func (s *Service) Lookup(viewerUID, queryType, value string, online map[string]bool) []ProfileCard {
	s.EnsureMaps()
	q := strings.TrimSpace(value)
	if q == "" {
		return []ProfileCard{}
	}
	out := make([]ProfileCard, 0, 8)
	switch queryType {
	case "code":
		norm := NormalizeCode(q)
		if uid, ok := s.CodeToUID[norm]; ok {
			if c := s.BuildCard(uid, viewerUID, online); c != nil {
				out = append(out, *c)
			}
		}
	case "uid":
		if c := s.BuildCard(q, viewerUID, online); c != nil {
			out = append(out, *c)
		}
	default: // "name"
		lq := strings.ToLower(q)
		for uid, p := range s.Directory {
			if strings.Contains(strings.ToLower(p.DisplayName), lq) || strings.EqualFold(p.FriendCode, q) {
				if c := s.BuildCard(uid, viewerUID, online); c != nil {
					out = append(out, *c)
				}
				if len(out) >= 20 {
					break
				}
			}
		}
	}
	return out
}

func (s *Service) SendRequest(fromUID, toUID string) (bool, string) {
	s.EnsureMaps()
	if fromUID == "" || toUID == "" || fromUID == toUID {
		return false, "不能添加自己为好友"
	}
	if _, ok := s.Directory[toUID]; !ok {
		return false, "未找到该玩家"
	}
	if s.AreFriends(fromUID, toUID) {
		return false, "你们已经是好友了"
	}
	for _, r := range s.PendingRequests[toUID] {
		if r.FromUID == fromUID {
			return false, "已发送过好友申请，请等待对方回应"
		}
	}
	// Mutual request auto-accepts!
	for _, r := range s.PendingRequests[fromUID] {
		if r.FromUID == toUID {
			return s.RespondRequest(fromUID, toUID, true)
		}
	}
	s.PendingRequests[toUID] = append(s.PendingRequests[toUID], FriendRequest{
		FromUID:     fromUID,
		CreatedUnix: time.Now().Unix(),
	})
	return true, "好友申请已发送"
}

func (s *Service) RespondRequest(receiverUID, fromUID string, accept bool) (bool, string) {
	s.EnsureMaps()
	reqs := s.PendingRequests[receiverUID]
	kept := make([]FriendRequest, 0, len(reqs))
	found := false
	for _, r := range reqs {
		if r.FromUID == fromUID {
			found = true
			continue
		}
		kept = append(kept, r)
	}
	s.PendingRequests[receiverUID] = kept
	if !found {
		return false, "该好友申请已失效"
	}
	if !accept {
		return true, "已拒绝好友申请"
	}
	if !s.AreFriends(receiverUID, fromUID) {
		s.Friends[receiverUID] = append(s.Friends[receiverUID], fromUID)
		s.Friends[fromUID] = append(s.Friends[fromUID], receiverUID)
	}
	return true, fmt.Sprintf("已与 %s 成为好友！", s.DisplayName(fromUID))
}

func (s *Service) RemoveFriend(a, b string) (bool, string) {
	s.EnsureMaps()
	if !s.AreFriends(a, b) {
		return false, "你们目前不是好友"
	}
	filter := func(list []string, target string) []string {
		out := make([]string, 0, len(list))
		for _, x := range list {
			if x != target {
				out = append(out, x)
			}
		}
		return out
	}
	s.Friends[a] = filter(s.Friends[a], b)
	s.Friends[b] = filter(s.Friends[b], a)
	return true, fmt.Sprintf("已解除与 %s 的好友关系（若有共享仓库将自动清算至待领箱）", s.DisplayName(b))
}

func (s *Service) Snapshot(uid string, online map[string]bool) map[string]any {
	s.EnsureMaps()
	friends := make([]ProfileCard, 0, len(s.Friends[uid]))
	for _, fid := range s.Friends[uid] {
		if c := s.BuildCard(fid, uid, online); c != nil {
			friends = append(friends, *c)
		}
	}
	incoming := make([]ProfileCard, 0, len(s.PendingRequests[uid]))
	for _, r := range s.PendingRequests[uid] {
		if c := s.BuildCard(r.FromUID, uid, online); c != nil {
			incoming = append(incoming, *c)
		}
	}
	myCode := ""
	if p, ok := s.Directory[uid]; ok {
		myCode = p.FriendCode
	}
	return map[string]any{
		"my_code":           myCode,
		"friends":           friends,
		"incoming_requests": incoming,
	}
}
