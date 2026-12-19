<div align="center">

# AETHERION

**3D High-Fantasy Action RPG Built with Godot 4.7 (Forward+ / Vulkan)**

[![Engine](https://img.shields.io/badge/Godot-4.7.2.stable-478CBF?style=for-the-badge&logo=godotengine&logoColor=white)](https://godotengine.org/)
[![Renderer](https://img.shields.io/badge/Renderer-Forward%2B%20Vulkan-E04A2B?style=for-the-badge&logo=vulkan&logoColor=white)](#technical-architecture--baseline)
[![Physics](https://img.shields.io/badge/Physics-Jolt%20Physics-2E7D32?style=for-the-badge)](#technical-architecture--baseline)
[![3D Pipeline](https://img.shields.io/badge/3D%20Pipeline-Blender%205.3%20%E2%86%92%20GLB-F5792A?style=for-the-badge&logo=blender&logoColor=white)](#phase-2--asset-library)
[![LFS](https://img.shields.io/badge/Git%20LFS-Enabled-F05032?style=for-the-badge&logo=git&logoColor=white)](#getting-started)

*A grounded, photorealistic single-player third-person action RPG featuring weighty melee combat, weathered medieval-fantasy architecture, and five interconnected regions.*

</div>

---

## Play Verdant Vale

Press **F5** in Godot and choose **Mulai Permainan**. Follow the gold marker through the forest, cross the bridge, defeat Bramble Warden and reach the north gate. **Esc** pauses the game. Settings persist locally. Returning to the title ends the current run.

![Verdant Vale title scene](documentation/media/vale_title.png)

![Entrance and gameplay HUD](documentation/media/vale_playing.png)

See [the playable prototype notes](documentation/technical/verdant_playable.md) for tests, limitations and file changes.

## Phase 3 Visual Showcase (In-Engine Forward+ / Vulkan Captures)

<p align="center">
  <img src="documentation/media/verdant_vale_entrance.png" alt="Zone 01 Forest Entrance - Sculpted Hero Warrior facing Ancient Gatehouse in Verdant Vale" width="100%" />
</p>

| Zone 04 — Ancient Temple Ruins | Zone 03 — Stone Bridge, River Gorge & Waterfall |
|---|---|
| ![Zone 04 Ancient Temple Ruins courtyard, colossus dais, statues, and patrolling guards](documentation/media/verdant_vale_ancient_ruins.png) | ![Zone 03 Stone Bridge arched crossing, misty river gorge, and cascading waterfall](documentation/media/verdant_vale_river_bridge.png) |

| Zone 05 — Corrupted Enemy Camp | Zone 06 — Boss Sanctuary Arena |
|---|---|
| ![Zone 05 Corrupted Enemy Camp with campfire lighting, braziers, and BrambleWarden leader](documentation/media/verdant_vale_enemy_camp.png) | ![Zone 06 Boss Sanctuary Arena triplanar stone plaza framed by perimeter braziers and Heart-Trees](documentation/media/verdant_vale_boss_arena.png) |

<p align="center">
  <img src="documentation/media/verdant_vale_exit_gate.png" alt="Zone 07 Northern Frontier Exit Gatehouse framed by ruined columns and lush woodland foliage" width="100%" />
</p>

---

## Project Overview

**AETHERION** is a semi-open-world 3D Action RPG designed around deliberate, responsive third-person melee and magic combat inside physically plausible, atmospheric fantasy environments. Rather than a single monolithic map, the world is organized into five independently loadable regions linked by controlled transition points:

1. **Verdant Vale** *(First Playable Region)* — Ancient oak forests, mossy boulders, rivers, and overgrown stone ruins.
2. **Elarion Kingdom** *(Central Hub)* — Fortified castle district, blacksmith forge, merchants, and quest hub.
3. **Frostfall Peaks** — Alpine peaks, frozen lakes, ice caves, and weathered mountain fortresses.
4. **Solstice Desert** — Sandstone formations, buried temples, ruined cities, and oasis pockets.
5. **Aether Sanctum** *(Endgame)* — Floating islands, arcane monoliths, crystalline ruins, and final boss arena.

### Visual Direction

- **Strictly Photorealistic PBR:** Full Metalness/Roughness workflow (`sRGB` Albedo, `+Y` OpenGL Normal, linear packed `ORM` maps: `R=AO`, `G=Roughness`, `B=Metallic`).
- **Grounded Materials:** Surface micro-detail, edge wear, oxidation/patina, crevice ambient occlusion, and triplanar world-space mapping on environment terrain and stonework.
- **Natural Atmosphere:** `PhysicalSkyMaterial`, `AgX` tonemapping, `PSSM 4 Splits` directional shadows, `SSAO`, box-projected `ReflectionProbe`, depth fog, and `VolumetricFog`.

---

## Development Roadmap

| Phase | Milestone | Status | Key Deliverables |
|---|---|---|---|
| **Phase 1** | **Foundation** | Complete | `project.godot` (Forward+, Vulkan, Jolt), Git LFS, typed GDScript core, `Player` + `SpringArm3D` rig, PBR lookdev baseline, `TestGym` |
| **Phase 2** | **Asset Library (P0)** | Complete | Sculpted `HeroWarrior` (46 bones incl. 19 cloth bones + `HeroClothController`, 14 clips + `RESET`), upgraded gothic `Greatsword`, `Longsword`, `WeaponData`, rigged `CorruptedWarrior` & elite `BrambleWarden`, 10 seamless 1K PBR texture sets, `foliage_wind` & `stone_moss_triplanar` shaders, `TorchFire` VFX, 5 props, 26 Verdant Vale prefabs, `AssetShowcase` |
| **Phase 3** | **First Sample Map (Verdant Vale)** | Complete (Blockout Terrain/Cliffs/Grotto + Production Props/Vegetation/Lighting/Nav/Encounters) | Modular 12-scene `VerdantVale.tscn` hierarchy (260 m x 270 m), 7 zones + Hidden Riverbank Grotto, animated river & waterfall (`MAT-WAT-001` / `WaterfallMist`), 196 `MultiMeshInstance3D` chunks (`3,179` grass/undergrowth instances), `PhysicalSkyMaterial` + `AgX` + `VolumetricFog`, baked `NavigationRegion3D`s (`1,844 + 30` polys), 11 `CorruptedWarrior` + 2 `BrambleWarden` + boss stand-in, `116-144 FPS` 1080p Vulkan benchmark |
| **Phase 4** | **Playable Prototype** | Playable in Verdant Vale | Combat state machine, light/heavy combos, hitbox/hurtbox components, poise/stagger, lock-on, `NavigationAgent3D` enemy AI |
| **Phase 5** | **Vertical Slice** | In progress | HUD, main/pause/settings menus, combat/ambient sound and Bramble Warden encounter implemented. Final environment, boss art and VFX pending. |
| **Phase 6** | **World Expansion** | Planned | Async region streaming, inventory/progression, NPCs/quests, save/load, Elarion, Frostfall, Solstice, Aether Sanctum |

---

## Implemented Features & Asset Library

### Core Systems & Gameplay Foundation
- **Scene Architecture (`Main.tscn`):** Persistent root `MainController` (`PROCESS_MODE_ALWAYS`) managing pausable `World` containers (`LevelRoot`, `EntityRoot`, `EffectRoot`) and deferred level switching (`BaseLevel`).
- **Third-Person Controller (`PlayerController`):** Camera-relative movement with horizontal Y-zero normalization (pitch-invariant speed), walk (`2.20 m/s`), run (`5.20 m/s`), sprint (`7.80 m/s`), jump with coyote time (`0.12 s`) and jump buffering (`0.12 s`), and smooth character facing alignment.
- **Collision-Aware Camera (`ThirdPersonCamera`):** Decoupled `top_level` orbit rig with exponential smoothing, mouse + right-stick support, and `SpringArm3D` (`SphereShape3D` excluding the player body).
- **Decoupled Animation & Cloth Physics (`PlayerAnimator` / `HeroClothController`):** Signal-driven presentation layer driving crossfaded `Idle`, `Walk`, `Run`, `Sprint`, and `Jump` clips, `BoneAttachment3D` weapon mounting (`WeaponSocket.R`), and real-time 6-chain `SpringBoneSimulator3D` cloth simulation with leg/torso collision capsules.

### Phase 2 Assets, Shaders & Materials
- **Characters & Weapons:** Sculpted `hero_warrior.glb` (`1.82 m`, 46 bones incl. 19 cloth bones, 14 clips + `RESET`), `greatsword.glb` (`1.525 m`), `longsword_knight.glb` (`1.12 m`), `WeaponData` resources, `corrupted_warrior.glb` (`1.99 m`, 30 bones, 8 clips + `RESET`), and elite `enemy_bramble_warden.glb` (`2.54 m`, 30 bones, 7 clips + `RESET`).
- **Environment Kit & Props:** 26 Verdant Vale `.tscn` prefabs (`AncientTreeA/B/C`, `SmallTreeA/B/C`, `FernClumpA/B`, `BushForestA`, `BushBrambleB`, `GrassClumpA/B/C`, `MossyBoulderA..D`, `RockGraniteA..C`, `RuinWall*`, `RuinArchway`, `RuinPillar*`, `StatueGuardianBroken`, `StatueKneelingMossy`, `BridgeStoneArched`, `GateAncientRuined`) + 5 medieval props (`CrateWooden`, `ChestSupply`, `BarrelWooden`, `TorchWall`, `BrazierStanding`) and `TorchFire.tscn` GPU particle VFX.
- **Shaders & 1K PBR Texture Sets:** `foliage_wind.gdshader`, `stone_moss_triplanar.gdshader`, `terrain_verdant_splat.gdshader`, `water_river_pbr.gdshader`, `water_waterfall_pbr.gdshader`, `boss_fog_gate.gdshader`, and 10 seamless Albedo/Normal/ORM sets (`stone_ruins`, `bark_ancient`, `foliage_oak`, `foliage_verdant`, `soil_forest`, `rock_mossy`, `metal_steel_worn`, `wood_aged`, `leather_worn`, `cloth_linen`).

### Phase 3 — Verdant Vale Environment (`scenes/maps/verdant_vale/VerdantVale.tscn`)
- **Modular Level Hierarchy:** 12 modular sub-scenes covering `terrain/` (`TerrainQuadrants` + `VerdantTerrain`), `vegetation/` (`ForestVegetation` + 196-chunk `MultiMeshInstance3D` `GrassVegetation` totaling `3,179` instances), `architecture/` (`AncientGate`, `StoneBridge`, `AncientRuins`), `props/` (`ForestProps` incl. 6 `ChestSupply` chests & campfire), `enemies/` (`VerdantEnemySpawns`), `lighting/` (`VerdantValeLighting`), and `boss_arena/` (`BossArena`).
- **Zones & Navigation:** All 7 zones (`Entrance`, `Forest Path`, `River Gorge & Bridge`, `Ancient Ruins`, `Enemy Camp`, `Boss Arena`, `Exit Gate`) + `Hidden Riverbank Grotto`, baked `NavigationRegion3D` meshes (`1,844` main polygons + `30` boss arena polygons), max playable trail slope `<= 23.5 deg`, `BossTriggerArea` / `BossFogGate` / `RegionExitTrigger` / `RiverHazardArea` wired via `VerdantValeLevel`.
- **Vulkan Forward+ 1080p Verified Performance (RTX 4060 Laptop GPU):** `116.3–143.9` steady FPS (`6.95–8.60 ms` avg frame time, `239–692` draw calls, `903.8 MB` VRAM across all sampled zones). See [Verdant Vale Implementation Status](documentation/map_design/VERDANT_VALE_IMPLEMENTATION_STATUS.md).

---

## Technical Architecture & Baseline

| Specification | Configuration |
|---|---|
| **Engine** | Godot `4.7.2.stable` (`Forward Plus`) |
| **Graphics Driver** | Vulkan (`fallback_to_opengl3=false`) |
| **Physics Engine** | Jolt Physics (`common/physics_interpolation=true`) |
| **Tonemapping** | `AgX` (`tonemap_mode = 4`) |
| **Scripting** | Statically typed GDScript (`snake_case` scripts, `PascalCase` scenes) |
| **Target Hardware** | Windows 64-bit, NVIDIA RTX 4060 (8 GB VRAM), 16 GB RAM (`1080p @ 60 FPS`) |
| **Audio Buses** | `Master` -> `Music`, `SFX`, `Ambience`, `Voice` (`default_bus_layout.tres`) |

---

## Repository Structure

```text
ProjectPixlora/
├── project.godot                  # Godot 4.7 Forward+ / Vulkan / Jolt configuration
├── default_bus_layout.tres        # Audio bus routing
├── AGENTS.md                      # Authoritative engineering & art standards
├── assets/
│   ├── characters/                # hero_warrior, corrupted_warrior, enemy_bramble_warden, player_proxy (.glb)
│   ├── environment/               # verdant_vale kit, props, & test_gym (.glb + .tscn prefabs)
│   ├── textures/                  # 10 seamless 1K Albedo, Normal, ORM PNG texture sets
│   ├── vfx/                       # Fire flipbook & ember sprites
│   └── weapons/                   # greatsword, longsword (.glb)
├── charAssets/                    # Source warrior sculpt & concept reference
├── materials/                     # Shared StandardMaterial3D & ShaderMaterial library
├── resources/                     # WeaponData .tres definitions
├── shaders/                       # foliage_wind, stone_moss_triplanar, terrain_verdant_splat, water_*, boss_fog_gate.gdshader
├── scenes/
│   ├── main/Main.tscn             # Root game entry scene
│   ├── player/Player.tscn         # Third-person player + BoneAttachment3D + HeroClothController + CameraRig
│   ├── combat/                    # Greatsword.tscn, Longsword.tscn
│   ├── enemies/                   # CorruptedWarrior.tscn, BrambleWarden.tscn
│   ├── vfx/                       # TorchFire.tscn, WaterfallMist.tscn, ForestSpores.tscn, BossFogGate.tscn
│   └── maps/
│       ├── test_gym/              # TestGym.tscn, TestGymLighting.tscn, AssetShowcase.tscn
│       └── verdant_vale/          # VerdantVale.tscn + 11 modular environment sub-scenes
├── scripts/
│   ├── combat/                    # weapon_data.gd
│   ├── levels/                    # verdant_vale_level.gd, boss_fog_gate.gd
│   ├── managers/main.gd           # Level & player lifecycle manager
│   ├── player/                    # player_controller.gd, third_person_camera.gd, player_animator.gd, hero_cloth_controller.gd
│   └── systems/base_level.gd      # Reusable level base & spawn contract
└── documentation/
    ├── technical/                 # engine_baseline.md
    ├── asset_list/                # licenses.md
    ├── asset_production/          # Production standards & Blender-to-Godot guides
    └── media/                     # In-engine showcase captures
```

---

## Getting Started

### Prerequisites
- **Godot Engine `4.7.2.stable`** (Standard / non-.NET)
- **Git** + **Git LFS** (required for `.glb` models and `.png` textures)
- *(Optional for 3D authoring)* **Blender `5.3+`**

### Clone & Launch

```powershell
git lfs install
git clone https://github.com/pixlora/3D-Game.git
cd 3D-Game
git lfs pull
```

Open the project in Godot `4.7.2.stable` or run directly from the CLI:

```powershell
# Import assets first on a fresh clone
Godot_v4.7.2-stable_win64_console.exe --headless --path . --import

# Launch the title screen and play Verdant Vale
Godot_v4.7.2-stable_win64.exe --path . "res://scenes/main/Main.tscn"

# Inspect the environment alone. Main supplies the player, AI activation and UI.
Godot_v4.7.2-stable_win64.exe --path . "res://scenes/maps/verdant_vale/VerdantVale.tscn"

# Or inspect the Phase 2 Asset Showcase
Godot_v4.7.2-stable_win64.exe --path . "res://scenes/maps/test_gym/AssetShowcase.tscn"
```

### Controls

| Action | Keyboard / Mouse | Gamepad |
|---|---|---|
| **Move** | `W` / `A` / `S` / `D` or Arrow Keys | Left Stick |
| **Orbit Camera** | Mouse Move | Right Stick |
| **Sprint** | Hold `Shift` | `B` / Left stick click |
| **Toggle Walk** | `Alt` | — |
| **Jump** | `Space` | `A` |
| **Light / heavy attack** | Left / right click | X / Y |
| **Dodge** | Q | LB |
| **Lock target** | Middle click | Right stick click |
| **Heal** | R | D-pad up |
| **Combat stance** | C / Tab | - |
| **Pause / resume** | Esc | Start |
| **Performance overlay** | F3 | - |

---

## Documentation

- [AGENTS.md](AGENTS.md) — Authoritative engineering, visual direction, and workflow standards
- [Verdant Vale Level Design](documentation/map_design/VERDANT_VALE_LEVEL_DESIGN.md) — Phase 3 layout, zones, navigation, and lighting specification
- [Verdant Vale Implementation Status](documentation/map_design/VERDANT_VALE_IMPLEMENTATION_STATUS.md) — Phase 3 file inventory, blockouts, test metrics, and 1080p benchmark
- [Engine Baseline](documentation/technical/engine_baseline.md) — Locked Godot settings, physics layers, and import defaults
- [Asset Licenses & Provenance](documentation/asset_list/licenses.md) — Asset tracking and attribution registry
