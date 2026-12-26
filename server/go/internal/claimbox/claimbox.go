package claimbox

import (
	"fmt"
	"sync/atomic"
	"time"
)

type Entry struct {
	EntryID     string         `json:"entry_id"`
	Source      string         `json:"source"`
	Note        string         `json:"note"`
	Coins       int            `json:"coins"`
	Items       map[string]int `json:"items"`
	CreatedUnix int64          `json:"created_unix"`
}

var seq atomic.Int64

func NewEntry(source, note string, coins int, items map[string]int) Entry {
	cleanItems := map[string]int{}
	for k, v := range items {
		if k != "" && v > 0 {
			cleanItems[k] = v
		}
	}
	if coins < 0 {
		coins = 0
	}
	id := fmt.Sprintf("cb_%d_%d", time.Now().Unix(), seq.Add(1))
	return Entry{
		EntryID:     id,
		Source:      source,
		Note:        note,
		Coins:       coins,
		Items:       cleanItems,
		CreatedUnix: time.Now().Unix(),
	}
}

type ClaimResult struct {
	OK           bool
	ClaimedCount int
	Coins        int
	Items        map[string]int
	Remaining    []Entry
}

func Claim(entries []Entry, targetID string) ClaimResult {
	res := ClaimResult{
		Items:     map[string]int{},
		Remaining: make([]Entry, 0, len(entries)),
	}
	all := targetID == "" || targetID == "__all__"
	for _, e := range entries {
		if all || e.EntryID == targetID {
			res.ClaimedCount++
			res.Coins += e.Coins
			for k, v := range e.Items {
				if v > 0 {
					res.Items[k] += v
				}
			}
		} else {
			res.Remaining = append(res.Remaining, e)
		}
	}
	res.OK = res.ClaimedCount > 0
	return res
}
