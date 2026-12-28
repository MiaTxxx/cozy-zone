package catalog

import (
	_ "embed"
	"encoding/json"
	"strconv"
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

type SceneValidNodes struct {
	Gather    []string          `json:"gather"`
	Flowers   []string          `json:"flowers"`
	Chests    []string          `json:"chests"`
	Plots     []string          `json:"plots"`
	KindsByID map[string]string `json:"kinds_by_id"`
}

type RecipeDef struct {
	ID       string         `json:"id"`
	Name     string         `json:"name"`
	Cost     map[string]int `json:"cost"`
	Energy   int            `json:"energy,omitempty"`
	TVUnlock bool           `json:"tv_unlock,omitempty"`
	Desc     string         `json:"desc,omitempty"`
}

type Catalog struct {
	ProtocolVersion    int                        `json:"protocol_version"`
	FarmMaxStage       int                        `json:"farm_max_stage"`
	ClockStartMinutes  int                        `json:"clock_start_minutes"`
	ClockEndMinutes    int                        `json:"clock_end_minutes"`
	DaysPerSeason      int                        `json:"days_per_season"`
	Seasons            []string                   `json:"seasons"`
	FarmCrops          map[string]CropDef         `json:"farm_crops"`
	ItemNames          map[string]string          `json:"item_names"`
	ItemSellPrices     map[string]int             `json:"item_sell_prices"`
	SeedPrices         map[string]int             `json:"seed_prices"`
	ToolPurchasePrices map[string]int             `json:"tool_purchase_prices"`
	ToolUpgradeCoins   []int                      `json:"tool_upgrade_coins"`
	ToolUpgradeOres    []string                   `json:"tool_upgrade_ores"`
	ToolUpgradeOreCnt  []int                      `json:"tool_upgrade_ore_count"`
	CraftRecipes       []RecipeDef                `json:"craft_recipes"`
	CookRecipes        []RecipeDef                `json:"cook_recipes"`
	ValidStoryEvents   []string                   `json:"valid_story_events"`
	DefaultInventory   map[string]int             `json:"default_inventory"`
	Festivals          map[string]FestivalDef     `json:"festivals"`
	ValidNodes         map[string]SceneValidNodes `json:"valid_nodes"`
	storyEventSet      map[string]bool
	craftRecipeMap     map[string]RecipeDef
	cookRecipeMap      map[string]RecipeDef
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
	c.storyEventSet = make(map[string]bool, len(c.ValidStoryEvents))
	for _, eid := range c.ValidStoryEvents {
		c.storyEventSet[eid] = true
	}
	c.craftRecipeMap = make(map[string]RecipeDef, len(c.CraftRecipes))
	for _, r := range c.CraftRecipes {
		c.craftRecipeMap[r.ID] = r
	}
	c.cookRecipeMap = make(map[string]RecipeDef, len(c.CookRecipes))
	for _, r := range c.CookRecipes {
		c.cookRecipeMap[r.ID] = r
	}
	Default = &c
	return Default, nil
}

func (c *Catalog) IsValidStoryEvent(id string) bool {
	if len(c.storyEventSet) == 0 {
		return id != ""
	}
	return c.storyEventSet[id]
}

func (c *Catalog) GetCraftRecipe(id string) (RecipeDef, bool) {
	r, ok := c.craftRecipeMap[id]
	return r, ok
}

func (c *Catalog) GetCookRecipe(id string) (RecipeDef, bool) {
	r, ok := c.cookRecipeMap[id]
	return r, ok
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

// IsNodeAllowed checks valid_nodes.json (or procedural mine_<floor>_rock_<idx>) so a
// modified client cannot spoof nonexistent node IDs or harvest from another map.
func (c *Catalog) IsNodeAllowed(sceneID, nodeID, category string, mineFloor int) bool {
	if nodeID == "" {
		return false
	}
	if sceneID == "mine" {
		if category != "gather" {
			return false
		}
		parts := strings.Split(nodeID, "_")
		if len(parts) != 4 || parts[0] != "mine" || parts[2] != "rock" {
			return false
		}
		fl, err1 := strconv.Atoi(parts[1])
		idx, err2 := strconv.Atoi(parts[3])
		if err1 != nil || err2 != nil || fl != mineFloor {
			return false
		}
		maxRocks := 8 + min(8, max(1, mineFloor)/3)
		return idx >= 0 && idx < maxRocks
	}
	sc, ok := c.ValidNodes[sceneID]
	if !ok {
		return false
	}
	var list []string
	switch category {
	case "gather":
		list = sc.Gather
	case "flowers":
		list = sc.Flowers
	case "chests":
		list = sc.Chests
	case "plots":
		list = sc.Plots
	default:
		return false
	}
	for _, id := range list {
		if id == nodeID {
			return true
		}
	}
	return false
}

func (c *Catalog) NodeKind(sceneID, nodeID string) string {
	if sc, ok := c.ValidNodes[sceneID]; ok {
		return sc.KindsByID[nodeID]
	}
	return ""
}
