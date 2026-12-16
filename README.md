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

## Visual Showcase (In-Engine Forward+ / Vulkan Captures)

<p align="center">
  <img src="documentation/media/showcase_gameplay.png" alt="Third-person Hero Warrior with Greatsword in TestGym" width="100%" />
</p>

| Character & Weapon Showcase | Verdant Vale Environment Kit |
|---|---|
| ![Hero Warrior, Corrupted Warrior, and Greatsword](documentation/media/showcase_characters.png) | ![Ancient Oak Trees, Mossy Boulders, and Stone Ruins](documentation/media/showcase_environment.png) |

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
| **Phase 2** | **Asset Library** | Complete | Rigged `HeroWarrior` (6 clips), `Greatsword`, rigged `CorruptedWarrior` (4 clips), 6 seamless 1K PBR texture sets, Verdant Vale trees/boulders/ruins prefabs, `AssetShowcase` |
| **Phase 3** | **First Sample Map (Verdant Vale)** | Next | Modular terrain, `MultiMeshInstance3D` vegetation scatter, ruins/bridge layout, atmosphere & 60 FPS profiling |
| **Phase 4** | **Playable Prototype** | Planned | Combat state machine, light/heavy combos, hitbox/hurtbox components, poise/stagger, lock-on, `NavigationAgent3D` enemy AI |
| **Phase 5** | **Vertical Slice** | Planned | Minimal HUD, main/pause/settings menus, combat/ambient SFX, VFX pass, mini-boss encounter |
| **Phase 6** | **World Expansion** | Planned | Async region streaming, inventory/progression, NPCs/quests, save/load, Elarion, Frostfall, Solstice, Aether Sanctum |

---

## Implemented Features & Asset Library

### Core Systems & Gameplay Foundation
- **Scene Architecture (`Main.tscn`):** Persistent root `MainController` (`PROCESS_MODE_ALWAYS`) managing pausable `World` containers (`LevelRoot`, `EntityRoot`, `EffectRoot`) and deferred level switching (`BaseLevel`).
- **Third-Person Controller (`PlayerController`):** Camera-relative movement with horizontal Y-zero normalization (pitch-invariant speed), walk (`2.20 m/s`), run (`5.20 m/s`), sprint (`7.80 m/s`), jump with coyote time (`0.12 s`) and jump buffering (`0.12 s`), and smooth character facing alignment.
- **Collision-Aware Camera (`ThirdPersonCamera`):** Decoupled `top_level` orbit rig with exponential smoothing, mouse + right-stick support, and `SpringArm3D` (`SphereShape3D` excluding the player body).
- **Decoupled Animation (`PlayerAnimator`):** Signal-driven presentation layer driving crossfaded `Idle`, `Walk`, `Run`, `Sprint`, and `Jump` clips plus `BoneAttachment3D` weapon mounting (`WeaponSocket.R`).

### Phase 2 Assets & Materials
- **Characters & Weapon:** `hero_warrior.glb` (`1.84 m`, 24 bones), `greatsword.glb` (`1.49 m`), `corrupted_warrior.glb` (`1.99 m`, 24 bones).
- **Environment Kit (`assets/environment/verdant_vale/`):** `AncientTreeA/B`, `MossyBoulderA/B`, `RuinWallSegment`, `RuinArchway`, `RuinBrokenPillar` — each wrapped as a reusable `.tscn` prefab with simplified collisions and LOD visibility ranges.
- **1K Seamless PBR Texture Sets (`assets/textures/`):** `stone_ruins`, `bark_ancient`, `foliage_oak` (alpha cutout), `soil_forest`, `rock_mossy`, `metal_steel_worn` (BPTC VRAM compressed).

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
│   ├── characters/                # hero_warrior, corrupted_warrior, player_proxy (.glb)
│   ├── environment/               # verdant_vale kit & test_gym props (.glb + .tscn prefabs)
│   ├── textures/                  # 1K seamless Albedo, Normal, ORM PNG texture sets
│   └── weapons/                   # greatsword (.glb)
├── materials/                     # Shared StandardMaterial3D .tres library
├── scenes/
│   ├── main/Main.tscn             # Root game entry scene
│   ├── player/Player.tscn         # Third-person player + BoneAttachment3D + CameraRig
│   ├── combat/Greatsword.tscn     # Weapon prefab
│   ├── enemies/                   # CorruptedWarrior.tscn
│   └── maps/test_gym/             # TestGym.tscn, TestGymLighting.tscn, AssetShowcase.tscn
├── scripts/
│   ├── managers/main.gd           # Level & player lifecycle manager
│   ├── player/                    # player_controller.gd, third_person_camera.gd, player_animator.gd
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

# Launch playable Main scene (TestGym)
Godot_v4.7.2-stable_win64.exe --path . "res://scenes/main/Main.tscn"

# Or inspect the Phase 2 Asset Showcase
Godot_v4.7.2-stable_win64.exe --path . "res://scenes/maps/test_gym/AssetShowcase.tscn"
```

### Controls

| Action | Keyboard / Mouse | Gamepad |
|---|---|---|
| **Move** | `W` / `A` / `S` / `D` or Arrow Keys | Left Stick |
| **Orbit Camera** | Mouse Move | Right Stick |
| **Sprint** | Hold `Shift` | `B` / `RB` |
| **Toggle Walk** | `Alt` | — |
| **Jump** | `Space` | `A` |
| **Toggle Cursor** | `Esc` (Click to recapture) | — |

---

## Documentation

- [AGENTS.md](AGENTS.md) — Authoritative engineering, visual direction, and workflow standards
- [Engine Baseline](documentation/technical/engine_baseline.md) — Locked Godot settings, physics layers, and import defaults
- [Asset Licenses & Provenance](documentation/asset_list/licenses.md) — Asset tracking and attribution registry
