# Verdant Vale — Phase 3 Implementation Status

**Godot Engine Baseline:** `4.7.2.stable` (Forward+, Vulkan, Jolt Physics, `AgX` tonemapping)  
**Level Specification Authority:** [VERDANT_VALE_LEVEL_DESIGN.md](VERDANT_VALE_LEVEL_DESIGN.md)  
**Root Scene:** `res://scenes/maps/verdant_vale/VerdantVale.tscn` (`VerdantValeLevel extends BaseLevel`)

---

## 1. Modular Scene & Resource Tree

```text
scenes/maps/verdant_vale/
├── VerdantVale.tscn                        # Root VerdantValeLevel (PlayerSpawn, RegionExitTrigger, VerdantValeNavRegion)
├── terrain/
│   ├── VerdantTerrain.tscn                 # TerrainQuadrants + RiverRibbon + WaterfallSheet + WaterfallMist + RiverHazardArea + Cliffs blockout
│   ├── TerrainQuadrants.tscn               # 4 heightfield StaticBody3D quadrants (260 m x 270 m overall span, Layer 1 + 7)
│   └── meshes/
│       ├── vv_terrain_{sw,se,nw,ne}.res    # Externalized ArrayMesh quadrants (RGBA vertex splat + tangents)
│       ├── vv_terrain_{sw,se,nw,ne}_col.res# Externalized ConcavePolygonShape3D trimesh colliders
│       ├── vv_river_ribbon.res             # River flow ribbon ArrayMesh (Y = -4.75 m)
│       └── vv_waterfall_sheet.res          # Eastern waterfall cascade ArrayMesh
├── vegetation/
│   ├── ForestVegetation.tscn               # Twin northern landmark ancient trees + 30 AncientTree + mid-story SmallTree fills
│   └── GrassVegetation.tscn                # 196 MultiMeshInstance3D chunks (3,179 total grass/fern/bush instances, custom AABBs)
├── architecture/
│   ├── AncientGate.tscn                    # Zone 01 Entrance Gate & Zone 07 Exit Gate (with post-boss ExitBraziers)
│   ├── StoneBridge.tscn                    # Zone 03 BridgeStoneArched crossing + NorthBridgeheadArch + RiverRocks + Hidden Grotto blockout
│   └── AncientRuins.tscn                   # Zone 02 roadside ruins, Zone 04 temple courtyard/colonnade/dais, Zone 05 wall stubs
├── props/
│   └── ForestProps.tscn                    # 6 exploration ChestSupply chests, Longsword pickup prop, braziers, torches, shadow CampfirePit
├── enemies/
│   └── VerdantEnemySpawns.tscn             # 11 CorruptedWarrior, 2 BrambleWarden, Marker3D spawns, Patrol Path3Ds (Zones 02–05)
├── lighting/
│   └── VerdantValeLighting.tscn            # PhysicalSkyMaterial, AgX Environment, SunLight (PSSM 4 Splits), 3 FogVolumes, 3 ReflectionProbes, OccluderInstance3D
└── boss_arena/
    └── BossArena.tscn                      # Zone 06 Boss Sanctuary (45 m triplanar flagstone slab, perimeter walls/braziers, BossTriggerArea, BossFogGate, BossStandIn_BrambleWarden, BossArenaNavRegion)
```

---

## 2. Files Created & Modified

### Created
- **Shaders:**
  - `shaders/terrain_verdant_splat.gdshader` (`MAT-TRN-002` 4-channel RGBA splat shader + world-space UVs + damp mud response below `Y = -3.2 m`)
  - `shaders/water_river_pbr.gdshader` (`MAT-WAT-001` dual-normal animated river shader with refraction, Beer depth absorption, Fresnel specular, and shoreline foam)
  - `shaders/water_waterfall_pbr.gdshader` (cascading vertical foam sheet shader)
  - `shaders/boss_fog_gate.gdshader` (translucent swirling barrier shader)
- **Materials:**
  - `materials/mat_terrain_verdant.tres`
  - `materials/mat_water_river.tres`
  - `materials/mat_water_waterfall.tres`
  - `materials/mat_boss_fog_gate.tres`
  - `materials/mat_boss_arena_flagstone.tres` (triplanar mossy flagstone material for Zone 06 arena slab)
- **VFX Sub-Scenes:**
  - `scenes/vfx/WaterfallMist.tscn`
  - `scenes/vfx/ForestSpores.tscn`
  - `scenes/vfx/BossFogGate.tscn`
- **Scripts:**
  - `scripts/levels/boss_fog_gate.gd` (`BossFogGate`)
  - `scripts/levels/verdant_vale_level.gd` (`VerdantValeLevel`)
- **Scenes & Meshes:**
  - All 12 `.tscn` files and 10 `.res` mesh/collision resources under `scenes/maps/verdant_vale/`.

### Modified (Documentation Only — Existing Working Gameplay Scenes Preserved)
- `README.md`, `documentation/asset_production/ASSET_CATALOG.md`, `documentation/asset_list/licenses.md` (`Main.tscn` left untouched pointing to `TestGym.tscn` so Phase 1/2 tests remain unaffected; `VerdantVale.tscn` swaps in cleanly via `MainController.request_level_change()`).

---

## 3. Temporary Blockouts & Missing Blender Dependencies

All `PLANNED` Phase 3 GLB items in [ASSET_CATALOG.md](../asset_production/ASSET_CATALOG.md) that do not yet exist as bespoke Blender exports are explicitly represented with clearly named Godot temporary blockouts so the region is fully navigable and ready for drop-in replacement:

| Catalog ID | Blockout Implementation in Scene | Swap-In Replacement Path |
|---|---|---|
| `VV_Terrain_{SW,SE,NW,NE}.glb` | Procedural heightfield `ArrayMesh` + `ConcavePolygonShape3D` quadrants in `TerrainQuadrants.tscn` (`vv_terrain_*.res`, `step = 1.75 m`) | Export sculpted `.glb` quadrants from Blender and swap mesh/collision refs inside `TerrainQuadrants.tscn` |
| `ENV-CLF-001` | `VerdantTerrain/PerimeterCliffBlockouts_Temp` (grounded `MossyBoulder` meshes with triplanar `mat_stone_mossy.tres`) | Replace children of `PerimeterCliffBlockouts_Temp` with sculpted layered cliff `.tscn` assets |
| `ENV-CAV-001` | `StoneBridge/HiddenGrottoBlockout_Temp` (`GrottoRock_*` + `GrottoRoofArch` leaving `>= 2.6 m` headroom) | Replace with modular cave entrance & interior tunnel `.tscn` kit |
| `ENV-WAT-001` | Procedural `vv_river_ribbon.res` + `vv_waterfall_sheet.res` using production `MAT-WAT-001` & `WaterfallMist.tscn` | Replace mesh resources on `RiverRibbon` and `WaterfallSheet` if bespoke Blender UVs/foam rings are exported |
| `ARC-TMP-001` | `AncientRuins/Zone04_TempleCourtyard/TempleDaisBlockout_Temp` (with jitter-free sloped ramp collider) and `BossArena/BossTempleSlabBlockout_Temp` | Swap with carved temple dais/step/flagstone `.glb` scenes keeping `nav_source` persistent group |
| `PRP-CMP-001` | `ForestProps/Zone05_CampProps/CampfirePitBlockout_Temp` + crate/barrel barricades | Add lashed timber barricades, defensive stakes, tattered banners, and stone campfire ring GLBs |
| `PRP-LOR-001` | `ForestProps/Zone01_EntranceProps/LoreShieldBlockout_Temp` | Replace with broken knight equipment and carved lore waystone GLBs |
| `CHR-BOS-001` | `BossArena/BossStandIn_BrambleWarden` (`BrambleWarden.tscn` scaled `1.25x`) | Swap `BossStandIn_BrambleWarden` in `BossArena.tscn` once bespoke Verdant Vale mini-boss scene lands; no boss AI changes required in Phase 3 |

---

## 4. Verification & Benchmark Results

### Automated Headless Functional & Navigation Checks
Command: `Godot_v4.7.2-stable_win64_console.exe --headless --fixed-fps 60 --path . --script <test>`

| Suite | Result | Measured Metrics |
|---|---|---|
| `verify_phase2_complete.gd` | `PHASE2_P0_VERIFY_PASS` (`EXIT 0`) | `run0=5.20`, `run60=5.20`, `sprint=7.80`, `walk=2.20` |
| `verify_hero_cloth.gd` | `HERO_CLOTH_VERIFY_PASS` (`EXIT 0`) | `tip_y=0.625`, `spread_LR=0.506`, `Cape_C_04=0.902rad`, `Tabard_03=0.549rad` |
| `verify_verdant_vale.gd` | `VERDANT_VALE_VERIFY_PASS` (`EXIT 0`) | `VerdantValeNavRegion`: 1,844 polys / 1,266 verts; `BossArenaNavRegion`: 30 polys / 32 verts; `max_trail_surface_deg=23.50`, `max_trail_grade_deg=23.29` (`<= 35 deg`); `mmi_chunks=196`, `total_instances=3179`; 11 `CorruptedWarrior`, 2 field + 1 boss stand-in `BrambleWarden`, 6 `ChestSupply`; all 4 nav paths valid (bridge crossing 40 pts, `0.24 m` end accuracy; boss arena `0.40 m`); `BossTriggerArea`, `BossFogGate`, `complete_boss_encounter()`, `ExitBraziers`, `RegionExitTrigger`, `RiverHazardArea`, and Zone 06->07 causeway sightline clear all passed |

### Vulkan Forward+ 1080p Benchmark
**Test Conditions:** Windows 64-bit, `NVIDIA GeForce RTX 4060 Laptop GPU`, Vulkan `1.4.357` Forward+, `--resolution 1920x1080` (`window=1920x1055`, `viewport=1965x1080`), 1.2 s steady-state camera warmup + 30-frame sample window before PNG capture (`60 FPS` target / `< 14.0 ms` GPU frame budget / `< 1,500` draw calls).

| Zone View | Steady FPS (`1000/ms`) | Monitor FPS | Avg Frame (ms) | Draw Calls | Primitives | VRAM Used |
|---|---|---|---|---|---|---|
| **Zone 01 — Forest Entrance** | `116.3` | `105.0` | `8.60` | `692` | `649,738` | `903.8 MB` |
| **Zone 03 — River & Bridge** | `118.1` | `111.0` | `8.46` | `372` | `365,282` | `903.8 MB` |
| **Zone 04 — Ancient Ruins** | `127.6` | `95.0` | `7.83` | `550` | `471,960` | `903.8 MB` |
| **Zone 05 — Enemy Camp** | `128.6` | `67.0` | `7.77` | `669` | `654,103` | `903.8 MB` |
| **Zone 06 — Boss Arena** | `126.5` | `69.0` | `7.90` | `375` | `295,616` | `903.8 MB` |
| **Zone 07 — Frontier Exit** | `143.9` | `136.0` | `6.95` | `239` | `220,106` | `903.8 MB` |

---

## 5. Known Issues & Recommended Next Tasks

### Known Issues
- **Pre-existing Vulkan shutdown warning:** Exiting non-headless GUI script prints `WARNING: 7 RIDs of type "Texture" were leaked` from Godot's Vulkan RD driver teardown (observed before shutdown on `Main.tscn` runs).
- **NavMesh voxel rounding warnings:** `NavigationServer3D` logs informational `agent_max_climb` / `agent_radius` voxel-snap warnings against `cell_height = 0.2` and `cell_size = 0.25`.
- **Deep gorge shadow illumination:** Under the low `-28 deg` sun angle, the Zone 03 riverbed sits mostly in hillside shadow until local ambient/sky reflection or light-shaft fill is tuned further in Phase 5.
- **Occasional minor vegetation overlap:** One small fern clump sits slightly adjacent to the Zone 04 dais ramp stairs (visual only; non-colliding).

### Recommended Next Tasks
1. **Phase 4 — Playable Combat Prototype:** Wire melee hitboxes, weapon swing state machine, stamina/health, enemy `NavigationAgent3D` chase/attack AI, and hook boss defeat directly to `VerdantValeLevel.complete_boss_encounter()`.
2. **Author Pending Blender 3D Assets:** Produce bespoke `ENV-CLF-001` cliffs, `ENV-CAV-001` grotto tunnel pieces, `ARC-TMP-001` carved temple flagstones/steps, `PRP-CMP-001`/`PRP-LOR-001` props, and `CHR-BOS-001` Elder Root-Stag mini-boss (`Phase 5`), then swap out `*_Temp` blockouts.
