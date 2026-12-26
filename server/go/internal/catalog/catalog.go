package catalog

import (
	_ "embed"
	"encoding/json"
	"strings"
)

//go:embed catalog.json
var embeddedCatalog []byte

type CropDef struct {
	Name        string `json:"name"`
	Short       string `json:"short"`
	SeedItem    string `json:"seed_item"`
	ProduceItem string `json:"produce_item"`
	Season      string `json:"season"`
	Regrow      int    `json:"regrow"`
}

type FestivalDef struct {
	Name  string `json:"name"`
	Day   int    `json:"day"`
	Scene string `json:"scene"`
	Gift  string `json:"gift"`
}

type Catalog struct {
	ProtocolVersion   int                     `json:"protocol_version"`
	FarmMaxStage      int                     `json:"farm_max_stage"`
	ClockStartMinutes int                     `json:"clock_start_minutes"`
	ClockEndMinutes   int                     `json:"clock_end_minutes"`
	DaysPerSeason     int                     `json:"days_per_season"`
	Seasons           []string                `json:"seasons"`
	FarmCrops         map[string]CropDef      `json:"farm_crops"`
	ItemNames         map[string]string       `json:"item_names"`
	ItemSellPrices    map[string]int          `json:"item_sell_prices"`
	DefaultInventory  map[string]int          `json:"default_inventory"`
	Festivals         map[string]FestivalDef  `json:"festivals"`
	ValidNodes        map[string]any          `json:"valid_nodes"`
}

var Default *Catalog

func Load() (*Catalog, error) {
	if Default != nil {
		return Default, nil
	}
	var c Catalog
	if err := json.Unmarshal(embeddedCatalog, &c); err != nil {
		return nil, err
	}
	if c.FarmMaxStage <= 0 {
		c.FarmMaxStage = 4
	}
	if c.ClockStartMinutes <= 0 {
		c.ClockStartMinutes = 360
	}
	if c.ClockEndMinutes <= 0 {
		c.ClockEndMinutes = 1560
	}
	if c.DaysPerSeason <= 0 {
		c.DaysPerSeason = 28
	}
	Default = &c
	return Default, nil
}

func (c *Catalog) ItemName(id string) string {
	if n, ok := c.ItemNames[id]; ok && n != "" {
		return n
	}
	return id
}

func (c *Catalog) SellPrice(id string) int {
	if p, ok := c.ItemSellPrices[id]; ok && p > 0 {
		return p
	}
	return 5
}

func (c *Catalog) IsValidItem(id string) bool {
	_, ok := c.DefaultInventory[id]
	if ok {
		return true
	}
	_, ok2 := c.ItemNames[id]
	return ok2
}

func (c *Catalog) IsFestivalDay(season string, day int) bool {
	f, ok := c.Festivals[season]
	return ok && f.Day == day
}

func (c *Catalog) NextDate(year int, season string, day int) (int, string, int) {
	day++
	if day <= c.DaysPerSeason {
		return year, season, day
	}
	day = 1
	idx := 0
	for i, s := range c.Seasons {
		if s == season {
			idx = i
			break
		}
	}
	idx++
	if idx >= len(c.Seasons) {
		idx = 0
		year++
	}
	return year, c.Seasons[idx], day
}

func (c *Catalog) IsOutdoorRainExposed(sceneID, plotID string) bool {
	if sceneID == "cottage_interior" || sceneID == "mine" {
		return false
	}
	return plotID != ""
}

func (c *Catalog) IsCrossSeasonProtected(plotID string, ownerOffline, hasGreenhouse bool) bool {
	if ownerOffline || hasGreenhouse {
		return true
	}
	return !strings.HasPrefix(plotID, "market_")
}
