package store

import (
	"encoding/json"
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"sync"
)

var safeUIDRe = regexp.MustCompile(`[^a-zA-Z0-9_-]`)

type DiskStore struct {
	mu      sync.Mutex
	baseDir string
}

func New(baseDir string) (*DiskStore, error) {
	for _, sub := range []string{"", "players", "farms"} {
		if err := os.MkdirAll(filepath.Join(baseDir, sub), 0o755); err != nil {
			return nil, err
		}
	}
	return &DiskStore{baseDir: baseDir}, nil
}

func SanitizeUID(uid string) string {
	s := safeUIDRe.ReplaceAllString(strings.TrimSpace(uid), "")
	if len(s) > 64 {
		s = s[:64]
	}
	return s
}

func (s *DiskStore) atomicWriteJSON(relPath string, v any) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	full := filepath.Join(s.baseDir, relPath)
	if err := os.MkdirAll(filepath.Dir(full), 0o755); err != nil {
		return err
	}
	data, err := json.MarshalIndent(v, "", "  ")
	if err != nil {
		return err
	}
	tmp := full + ".tmp"
	if err := os.WriteFile(tmp, data, 0o644); err != nil {
		return err
	}
	return os.Rename(tmp, full)
}

func (s *DiskStore) readJSON(relPath string, dst any) (bool, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	full := filepath.Join(s.baseDir, relPath)
	data, err := os.ReadFile(full)
	if err != nil {
		if os.IsNotExist(err) {
			return false, nil
		}
		return false, err
	}
	if err := json.Unmarshal(data, dst); err != nil {
		return false, err
	}
	return true, nil
}

func (s *DiskStore) SaveWorld(v any) error           { return s.atomicWriteJSON("world.json", v) }
func (s *DiskStore) LoadWorld(dst any) (bool, error) { return s.readJSON("world.json", dst) }

func (s *DiskStore) SaveSocial(v any) error           { return s.atomicWriteJSON("social.json", v) }
func (s *DiskStore) LoadSocial(dst any) (bool, error) { return s.readJSON("social.json", dst) }

func (s *DiskStore) SaveMarket(v any) error           { return s.atomicWriteJSON("market.json", v) }
func (s *DiskStore) LoadMarket(dst any) (bool, error) { return s.readJSON("market.json", dst) }

func (s *DiskStore) SaveEvents(v any) error           { return s.atomicWriteJSON("events.json", v) }
func (s *DiskStore) LoadEvents(dst any) (bool, error) { return s.readJSON("events.json", dst) }

func (s *DiskStore) SavePlayer(uid string, v any) error {
	clean := SanitizeUID(uid)
	if clean == "" {
		return nil
	}
	return s.atomicWriteJSON(filepath.Join("players", clean+".json"), v)
}

func (s *DiskStore) LoadPlayer(uid string, dst any) (bool, error) {
	clean := SanitizeUID(uid)
	if clean == "" {
		return false, nil
	}
	return s.readJSON(filepath.Join("players", clean+".json"), dst)
}

func (s *DiskStore) SaveFarm(ownerUID string, v any) error {
	clean := SanitizeUID(ownerUID)
	if clean == "" {
		return nil
	}
	return s.atomicWriteJSON(filepath.Join("farms", clean+".json"), v)
}

func (s *DiskStore) LoadFarm(ownerUID string, dst any) (bool, error) {
	clean := SanitizeUID(ownerUID)
	if clean == "" {
		return false, nil
	}
	return s.readJSON(filepath.Join("farms", clean+".json"), dst)
}

func (s *DiskStore) ListFarmUIDs() []string {
	s.mu.Lock()
	defer s.mu.Unlock()
	entries, err := os.ReadDir(filepath.Join(s.baseDir, "farms"))
	if err != nil {
		return nil
	}
	out := make([]string, 0, len(entries))
	for _, e := range entries {
		if e.IsDir() || !strings.HasSuffix(e.Name(), ".json") {
			continue
		}
		out = append(out, strings.TrimSuffix(e.Name(), ".json"))
	}
	return out
}
