package server

import (
	"math"
	"strings"
)

const (
	MaxWSMessageBytes int64   = 16 * 1024 // 16 KB max frame (prevents JSON OOM flood)
	MaxWorldPos       float64 = 4096.0
	MaxTrustedSpeed   float64 = 380.0 // px/s (matches buffed Godot movement + sprint/coffee)
	MoveCheckSlack    float64 = 1.65
	MoveCheckMinDt    float64 = 0.08
	StateRelayMinMs   int64   = 35
	ChatCooldownMs    int64   = 500
	MaxChatRunes      int     = 120
	MaxMineFloorNum   int     = 999
)

type RateLimiter struct {
	stamps map[string][]int64
}

func NewRateLimiter() *RateLimiter {
	return &RateLimiter{stamps: map[string][]int64{}}
}

// Allow checks a sliding time window (windowMs) for bucket with at most limit hits.
func (rl *RateLimiter) Allow(bucket string, nowMs, windowMs int64, limit int) bool {
	if rl.stamps == nil {
		rl.stamps = map[string][]int64{}
	}
	cur := rl.stamps[bucket]
	kept := cur[:0]
	cutoff := nowMs - windowMs
	for _, ts := range cur {
		if ts > cutoff {
			kept = append(kept, ts)
		}
	}
	if len(kept) >= limit {
		rl.stamps[bucket] = kept
		return false
	}
	kept = append(kept, nowMs)
	rl.stamps[bucket] = kept
	return true
}

func ClampWorldPos(x, y float64) (float64, float64) {
	if math.IsNaN(x) || math.IsInf(x, 0) {
		x = 240.0
	}
	if math.IsNaN(y) || math.IsInf(y, 0) {
		y = 190.0
	}
	return max(-MaxWorldPos, min(MaxWorldPos, x)), max(-MaxWorldPos, min(MaxWorldPos, y))
}

// ValidateMove enforces relay cadence and speed/teleport limits.
// Returns (acceptedPosX, acceptedPosY, relayAllowed, violatedSpeed).
func ValidateMove(prevX, prevY float64, prevMs int64, newX, newY float64, nowMs int64) (float64, float64, bool, bool) {
	cx, cy := ClampWorldPos(newX, newY)
	if prevMs > 0 && nowMs-prevMs < StateRelayMinMs {
		return prevX, prevY, false, false
	}
	if prevMs > 0 {
		dt := max(float64(nowMs-prevMs)/1000.0, MoveCheckMinDt)
		maxStep := MaxTrustedSpeed * dt * MoveCheckSlack
		dist := math.Hypot(cx-prevX, cy-prevY)
		if dist > maxStep {
			// Reject teleport/speedhack: retain server-trusted position!
			return prevX, prevY, true, true
		}
	}
	return cx, cy, true, false
}

// SanitizeChat strips newlines, C0/C1 control characters, bidi overrides, and zero-width chars.
func SanitizeChat(raw string) string {
	var b strings.Builder
	count := 0
	for _, r := range raw {
		if count >= MaxChatRunes {
			break
		}
		// Strip bidi overrides & zero-width joiners
		if (r >= 0x200B && r <= 0x200F) || (r >= 0x202A && r <= 0x202E) || (r >= 0x2066 && r <= 0x2069) || r == 0xFEFF {
			continue
		}
		if r < 32 || (r >= 0x7F && r <= 0x9F) {
			b.WriteByte(' ')
		} else {
			b.WriteRune(r)
		}
		count++
	}
	return strings.TrimSpace(b.String())
}
