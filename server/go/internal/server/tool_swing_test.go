package server

import (
	"encoding/json"
	"testing"
)

func TestToolSwingRelay(t *testing.T) {
	s := &Server{Clients: make(map[int64]*Client)}
	add := func(id int64, zone, owner string) *Client {
		c := &Client{PeerID: id, ZoneKey: zone, FarmOwner: owner, Rec: &PlayerRecord{}, sendCh: make(chan []byte, 64)}
		s.Clients[id] = c
		return c
	}
	visitor := add(1, "cottage_yard", "a")
	host := add(2, "cottage_yard", "a")
	neighbor := add(3, "cottage_yard", "b")
	indoors := add(4, "cottage_interior", "a")
	swing := func(tool string, x float64) {
		s.handleMessage(visitor, Envelope{Type: "tool_swing", Payload: map[string]any{
			"peer_id": 99, "tool_id": tool, "x": x, "y": 0.0,
		}})
	}
	swing("unknown", 1)
	swing("water", 2)
	if len(host.sendCh) != 0 {
		t.Fatal("relayed invalid swing")
	}
	for i := 0; i < 45; i++ {
		swing("water", -1)
	}
	if len(host.sendCh) != 40 {
		t.Fatalf("expected 40 swings after rate limit, got %d", len(host.sendCh))
	}
	var msg Envelope
	if err := json.Unmarshal(<-host.sendCh, &msg); err != nil {
		t.Fatal(err)
	}
	if msg.Type != "remote_tool_swing" || msg.Payload["peer_id"] != 1.0 || msg.Payload["tool_id"] != "water" ||
		msg.Payload["x"] != -1.0 || msg.Payload["y"] != 0.0 {
		t.Fatalf("unexpected swing: %+v", msg)
	}
	for _, peer := range []*Client{visitor, neighbor, indoors} {
		if len(peer.sendCh) != 0 {
			t.Errorf("unexpected swing for peer %d", peer.PeerID)
		}
	}
}
