# Shared world art

`atlas_v1.png` was generated with the built-in ImageGen tool using the current station screenshot as a style reference. The original generated image is retained, including its transparency. No existing map image was overwritten.

The atlas contains sixteen isolated objects in a four-by-four grid. `atlas_v1.json` records the alpha bounds inside each cell. `scripts/world/world_art.gd` uses clipped atlas regions and a bottom-centre origin, keeping gameplay hosts, collision sizes and interaction areas independent of sprite scaling.

Prompt direction was a warm, detailed, top-down pixel farming RPG kit with consistent upper-left lighting, timber grain, mossy stone, sage plants and tight contact shadows. The objects are an awning bench, stone drain, stepping stones, water gauge, notice lectern, produce crates, seedlings, planters, ferns, reeds, shale, mine bracing, ski markers, bookshelf, wildflowers and a stone lantern. The complete generation prompt is stored in `prompt.txt`.

Review every placement at the normal camera zoom. Seasonal tinting must affect foliage without recolouring paper, water gauges or lantern light. Decorative art does not create new rewards or collection events.

The other generated asset in this batch is `assets/maps/starlight_hill_quality_v1.png`. Its complete prompt and integration notes are in [starlight_hill_quality_v1.txt](../../../maps/starlight_hill_quality_v1.txt). Both assets used the built-in ImageGen tool. The sprite atlas prompt is available in [prompt.txt](prompt.txt).


The second layout pass adds `station_buildings_v2.png` with two clipped AtlasTexture resources, and the repeating paving material `cobble_v2.png`. Both use the built-in ImageGen tool. Complete prompts and integration notes are in [station_buildings_v2.txt](station_buildings_v2.txt) and [cobble_v2.txt](cobble_v2.txt). Gameplay footprints are authored separately in `scripts/world/map_composition.gd`.

## Remaining districts

The third pass adds the following original built-in ImageGen outputs. PNGs and generated alpha remain intact. Atlas regions and runtime texture extraction do not overwrite the source art.

- [materials_v3.png](materials_v3.png), oak, pine litter, sidewalk material and a snow reference, with [complete prompt](materials_v3.txt).
- [shops_v3.png](shops_v3.png), four identifiable stamp-room facades, with [complete prompt](shops_v3.txt).
- [furniture_v3.png](furniture_v3.png), bed, wardrobe, range and storage sideboard, with [complete prompt](furniture_v3.txt).
- [mine_floor_v3.png](mine_floor_v3.png), reusable underground floor, with [complete prompt](mine_floor_v3.txt).
- [meadow_v3.png](meadow_v3.png), muted meadow ground, with [complete prompt](meadow_v3.txt).

`district_composition.gd` owns route and facade anchors, `district_surface.gd` owns surfaces and understorey, and `interior_furniture.gd` owns furniture art and physical footprints. Town side streets and the alpine background retain the existing coordinated artwork. The snow swatch remains available as a material reference; the ski scene keeps its existing detailed snow background.
