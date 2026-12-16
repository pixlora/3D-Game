# AETHERION — Phase 2 Asset Production Task Board (Verdant Vale Collection)

> **Phase Scope:** Phase 2 — Asset Library (supporting Phase 3 Verdant Vale & Phase 4 Playable Prototype).
> **Repository Sync Baseline:** `main` @ `7e3c472` (`https://github.com/pixlora/3D-Game.git`).
> **Status Policy:** Never mark any task `COMPLETED` or `INTEGRATED` without verified files on disk and Godot `4.7.2` validation.

---

## 1. Collaboration Boundary & Handoff Protocol

| Owner | Responsibility | Files Owned |
|---|---|---|
| **Asset Production Director (This Track)** | Asset catalog, visual standards, PBR/Blender specs, reference prompts, QA checklists, task tracking | `documentation/asset_production/*`, `documentation/production/*` |
| **Art & 3D Contributors** | Modeling, sculpting, UVs, PBR textures, rigging, animations, `.glb` exports, license entries | `assets/*`, `materials/*` (texture upgrades), `documentation/asset_list/licenses.md` |
| **Gemini AGY (Godot Integration & Systems)** | `.tscn` scene wrappers, GDScript systems, `AnimationTree`, hitboxes/hurtboxes, AI, lookdev & runtime testing | `scenes/*`, `scripts/*`, `resources/*`, `project.godot`, `documentation/technical/*` |

### Observed Discrepancies / Notes for Gemini AGY (No Unapproved Edits Made)
1. **Live Phase 2 Progress Synchronized:** Gemini AGY landed initial Phase 2 assets directly into the working tree (`hero_warrior.glb`, `corrupted_warrior.glb`, `greatsword.glb`, `ancient_tree_a/b`, `mossy_boulder_a/b`, `ruin_wall_segment`, `ruin_archway`, `ruin_broken_pillar`, 6× 1K PBR texture sets + `.tres` materials, and `AssetShowcase.tscn`). Task statuses below reflect these verified deliverables.
2. **Naming Alignment:** AGY established `WeaponSocket.R` (bone socket), `assets/textures/<surface>/<surface>_{albedo,normal,orm}.png`, `materials/mat_env_<surface>.tres`, and co-located `.tscn` wrappers under `assets/environment/verdant_vale/`. Remaining Phase 2 tasks should align with these live repo conventions.
3. **Unwrap Cache Files:** `*.unwrap_cache` sidecar files exist next to every imported `.glb`. Confirm whether `*.unwrap_cache` should be added to `.gitignore`.
4. **Remaining Verdant Vale Gaps:** Elite Forest Enemy, Longsword, Small Trees, Bushes/Ferns, Grass Clumps, Broken Statues, Medieval Stone Bridge, Wooden Crates/Barrels, Torches/Braziers, Torch Fire VFX, and PBR sets for Ancient Wood, Forest Grass, and Worn Leather remain `PLANNED`.

---

## 2. Texture Artists

| Task ID | Description | Priority | Dependencies | Expected Output | Acceptance Criteria | Status | Assigned Contributor |
|---|---|---|---|---|---|---|---|
| `TEX-001` | Author seamless PBR map set for **Mossy Stone** (`MAT-STN-001`) | `P0` | `REFERENCE_PROMPTS.md` | `assets/textures/rock_mossy/rock_mossy_{albedo,normal,orm}.png` (`1K–2K`) | Zero visible tiling at 4m repeat; de-lit sRGB albedo; OpenGL `+Y` normal; packed ORM (`R=AO, G=Rough, B=Metal`); realistic matte moss vs. damp stone roughness. | `INTEGRATED` *(1K by AGY)* | Gemini AGY / Texture Artist |
| `TEX-002` | Author **Weathered Stone** (`MAT-STN-002`) real PBR maps | `P0` | `REFERENCE_PROMPTS.md` | `assets/textures/stone_ruins/stone_ruins_{albedo,normal,orm}.png` (`1K–2K`) | Replaces procedural noise cleanly; crisp ashlar/granite micro-detail; roughness `0.72–0.95`; calibrated under `AgX` in `TestGym.tscn`. | `INTEGRATED` *(1K by AGY)* | Gemini AGY / Texture Artist |
| `TEX-003` | Upgrade **Ancient Wood** (`MAT-WOD-001`) to real PBR timber/plank maps | `P0` | `REFERENCE_PROMPTS.md` | `assets/textures/wood_aged/wood_aged_{albedo,normal,orm}.png` (`1K–2K`) | Visible grain, knots, splits; roughness `0.68–0.92`; zero plastic sheen. | `PLANNED` | Texture Artist |
| `TEX-004` | Author seamless **Natural Forest Soil** (`MAT-TRN-001`) PBR set | `P0` | `REFERENCE_PROMPTS.md` | `assets/textures/soil_forest/soil_forest_{albedo,normal,orm}.png` (`1K–2K`) | Organic loam/pebbles/twigs; damp-vs-dry roughness breakup; seamless on terrain. | `INTEGRATED` *(1K by AGY)* | Gemini AGY / Texture Artist |
| `TEX-005` | Author **Forest Grass & Undergrowth** foliage atlas (`MAT-GRS-001`) | `P0` | `REFERENCE_PROMPTS.md` | `assets/textures/foliage_verdant/foliage_verdant_{albedo,normal,orm}.png` (`1K`) | Muted realistic temperate greens; crisp alpha scissor mask; zero neon saturation. | `PLANNED` | Texture Artist |
| `TEX-006` | Author seamless **Ancient Tree Bark** (`MAT-BRK-001`) + oak leaf atlas | `P0` | `REFERENCE_PROMPTS.md` | `assets/textures/bark_ancient/*` + `assets/textures/foliage_oak/*` (`1K–2K`) | Deep furrowed normal relief; lichen/moss variation; clean alpha-tested leaf clusters. | `INTEGRATED` *(1K by AGY)* | Gemini AGY / Texture Artist |
| `TEX-007` | Upgrade **Forged Metal** (`MAT-MTL-001`) & **Worn Leather** (`MAT-LTH-001`) PBR sets | `P0` | `REFERENCE_PROMPTS.md` | `assets/textures/metal_steel_worn/*` & `assets/textures/leather_worn/*` (`1K–2K`) | Metal `metallic 0.90+` bare / `0.0` rust; leather pebble grain + creases (`roughness 0.48–0.82`). | `IN PROGRESS` *(Metal `INTEGRATED`; Leather `PLANNED`)* | Gemini AGY / Texture Artist |

---

## 3. Character Artists

| Task ID | Description | Priority | Dependencies | Expected Output | Acceptance Criteria | Status | Assigned Contributor |
|---|---|---|---|---|---|---|---|
| `CHR-001` | Sculpt, retopo, UV, and texture **Main Warrior** (`CHR-PLR-001`) | `P0` | `CHARACTER_STANDARDS.md`, `TEX-007` | `assets/characters/hero_warrior/hero_warrior.glb` + `2K` PBR hero maps | `45K–65K` tris; `1.80–1.84 m` height; feet `(0,0,0)`; facing `-Z`; skin SSS mask; <= 5 material slots; verified in `AssetShowcase.tscn`. | `IN PROGRESS` *(Initial `hero_warrior.glb` integrated by AGY; high-res sculpt/2K polish pending)* | Gemini AGY / Character Artist |
| `CHR-002` | Sculpt, retopo, UV, and texture **Basic Forest Enemy** (`CHR-ENM-001`) | `P0` | `CHARACTER_STANDARDS.md` | `assets/characters/corrupted_warrior/corrupted_warrior.glb` + `2K` packed PBR sheet | `22K–32K` tris; `1.85–1.99 m`; <= 3 material slots; rusted armor + moss/bark fusion. | `IN PROGRESS` *(Initial `corrupted_warrior.glb` integrated by AGY; high-res polish pending)* | Gemini AGY / Character Artist |
| `CHR-003` | Sculpt, retopo, UV, and texture **Elite Forest Enemy** (`CHR-ENM-002`) | `P0` | `CHARACTER_STANDARDS.md` | `assets/characters/enemy_bramble_warden/enemy_bramble_warden.glb` + `2K` PBR + subtle emissive mask | `35K–48K` tris; `2.35 m` height; imposing silhouette; oxidized fluted plate + twisted oak roots; A-pose. | `PLANNED` | Character Artist |

---

## 4. 3D Modelers (Weapons & Props)

| Task ID | Description | Priority | Dependencies | Expected Output | Acceptance Criteria | Status | Assigned Contributor |
|---|---|---|---|---|---|---|---|
| `MOD-001` | Model, UV, bake, and texture **Forged Greatsword** (`WPN-SWD-001`) | `P0` | `CHARACTER_STANDARDS.md`, `TEX-007` | `assets/weapons/greatsword/greatsword.glb` + `1K–2K` PBR maps | `4K–7.5K` tris; `1.49–1.55 m` length; grip at `(0,0,0)`; realistic forged fuller/edge wear. | `INTEGRATED` *(Landed by AGY in `Greatsword.tscn`; 2K hero bake polish optional)* | Gemini AGY / 3D Modeler |
| `MOD-002` | Model, UV, bake, and texture **Knight's Longsword** (`WPN-SWD-002`) | `P0` | `CHARACTER_STANDARDS.md`, `TEX-007` | `assets/weapons/longsword/longsword_knight.glb` + `1K–2K` PBR maps | `3K–5.5K` tris; `1.12 m` length; grip at `(0,0,0)`; clean diamond cross-section & leather grip. | `PLANNED` | 3D Modeler |
| `MOD-003` | Model & texture **Wooden Crates & Barrels Kit** (`PRP-CNT-001`, 3 variants) | `P0` | `ENVIRONMENT_STANDARDS.md`, `TEX-003`, `TEX-007` | `assets/environment/props/crates_barrels_*.glb` | `500–1,400` tris each; base `(0,0,0)`; uses shared `MAT-WOD-001` / `MAT-MTL-001`; simple box/cylinder collider specs. | `PLANNED` | 3D Modeler |
| `MOD-004` | Model & texture **Medieval Iron Torches & Standing Brazier** (`PRP-LGT-001`) | `P0` | `ENVIRONMENT_STANDARDS.md`, `TEX-007` | `assets/environment/props/torch_wall.glb`, `brazier_standing.glb` | `1.2K–2.8K` tris; proper mount/base pivots; glowing ember coal emissive slot. | `PLANNED` | 3D Modeler |

---

## 5. Environment Artists

| Task ID | Description | Priority | Dependencies | Expected Output | Acceptance Criteria | Status | Assigned Contributor |
|---|---|---|---|---|---|---|---|
| `ENV-001` | Author **Large Ancient Trees** (3 variants, `ENV-TRE-001`) & **Small Trees** (3 variants, `ENV-TRE-002`) | `P0` | `ENVIRONMENT_STANDARDS.md`, `TEX-006` | `assets/environment/verdant_vale/ancient_tree_*.glb`, `small_tree_*.glb` | Large `12K–22K` tris (`14–22 m`), Small `4.5K–9K` (`5–10 m`); spherical canopy normals; wind vertex colors (`R/G/B`); trunk colliders. | `IN PROGRESS` *(`ancient_tree_a/b` landed by AGY; 3rd large & 3 small trees `PLANNED`)* | Gemini AGY / Environment Artist |
| `ENV-002` | Author **Bushes/Ferns** (`ENV-FOL-001`, 4 variants) & **Grass Clumps** (`ENV-FOL-002`, 3 variants) | `P0` | `ENVIRONMENT_STANDARDS.md`, `TEX-005` | `assets/environment/verdant_vale/bush_*.glb`, `grass_clump_*.glb` | Curved non-planar cards; grass `60–180` tris; bushes `400–1,500` tris; upward-blended normals; wind vertex colors; `MultiMesh`-ready. | `PLANNED` | Environment Artist |
| `ENV-003` | Sculpt & export **Natural Rocks** (`ENV-RCK-001`, 5 variants) & **Mossy Stones** (`ENV-RCK-002`, 4 variants) | `P0` | `ENVIRONMENT_STANDARDS.md`, `TEX-001`, `TEX-002` | `assets/environment/verdant_vale/mossy_boulder_*.glb`, `rock_*.glb` | Watertight 360° meshes (`1K–4.5K` tris); `-convcolonly` convex hulls; shared stone materials. | `IN PROGRESS` *(`mossy_boulder_a/b` landed by AGY; remaining rock variants `PLANNED`)* | Gemini AGY / Environment Artist |
| `ENV-004` | Build **Ancient Stone Walls Kit** (`ARC-RUN-001`, 4 segments) & **Ruined Pillars Kit** (`ARC-RUN-002`, 3 variants) | `P0` | `ENVIRONMENT_STANDARDS.md`, `TEX-001`, `TEX-002` | `assets/environment/verdant_vale/ruin_wall_*.glb`, `ruin_*_pillar.glb` | Snaps to `2 m / 4 m` grid; `2.5K–6K` tris; clean UV2 lightmap unwrap; `-colonly`/`-occ` hulls included. | `IN PROGRESS` *(`ruin_wall_segment` & `ruin_broken_pillar` landed by AGY; remaining variants `PLANNED`)* | Gemini AGY / Environment Artist |
| `ENV-005` | Sculpt & export **Broken Ancient Statues** (`ARC-RUN-003`, 2 landmark variants) | `P0` | `ENVIRONMENT_STANDARDS.md`, `TEX-001` | `assets/environment/verdant_vale/ruins/statue_broken_01..02.glb` + `2K` hero bakes | `8K–14K` tris; `3.5–5.0 m` tall; strong landmark silhouette; `-convcolonly` hull. | `PLANNED` | Environment Artist |
| `ENV-006` | Build **Medieval Arched Stone Bridge** (`ARC-BRG-001`) & **Ancient Ruined Gatehouse** (`ARC-GAT-001`) | `P0` | `ENVIRONMENT_STANDARDS.md`, `TEX-001`, `TEX-002`, `TEX-007` | `assets/environment/verdant_vale/architecture/bridge_stone_arched.glb`, `gate_ancient_ruined.glb` | Bridge `14 m` span × `4.0 m` walkable deck (slope `<= 35°`); Gate `>= 4.0 m × 4.5 m` camera-safe opening; UV2 ready; simplified deck/pillar colliders. | `PLANNED` | Environment Artist |

---

## 6. Animators & Riggers

| Task ID | Description | Priority | Dependencies | Expected Output | Acceptance Criteria | Status | Assigned Contributor |
|---|---|---|---|---|---|---|---|
| `ANM-001` | Rig & skin **Main Warrior** (`CHR-PLR-001`) + core locomotion & combat animation suite | `P0` | `CHR-001`, `CHARACTER_STANDARDS.md` | Rigged `main_warrior.glb` + `assets/animations/main_warrior/*.glb` | `SkeletonProfileHumanoid`-compatible; `socket_weapon_r/l/back`; max 4 weights/vert; Idle/Walk/Run/Sprint/Jump/Dodge/Light 1–3/Heavy 1–2/Hit/Stagger/Death + frame timing sheet for AGY. | `PLANNED` | Animator / Rigger |
| `ANM-002` | Rig, skin & animate **Basic Forest Enemy** (`CHR-ENM-001`) | `P0` | `CHR-002`, `CHARACTER_STANDARDS.md` | Rigged `enemy_vale_stalker.glb` + animation library | Humanoid rig + `socket_weapon_r`; Idle, Patrol, Chase, Slash, Lunge, Hit React, Stagger, Death + hitbox frame sheet. | `PLANNED` | Animator / Rigger |
| `ANM-003` | Rig, skin & animate **Elite Forest Enemy** (`CHR-ENM-002`) | `P0` | `CHR-003`, `CHARACTER_STANDARDS.md` | Rigged `enemy_bramble_warden.glb` + animation library | Heavy rig + weapon sockets + cloak chain; Idle, Patrol, Charge, Overhead Cleave, Sweep, Bash, Stagger, Death + frame sheet. | `PLANNED` | Animator / Rigger |

---

## 7. Technical Artists

| Task ID | Description | Priority | Dependencies | Expected Output | Acceptance Criteria | Status | Assigned Contributor |
|---|---|---|---|---|---|---|---|
| `TEC-001` | Author Godot 4.7 **Wind Foliage Shader** (trees, bushes, grass) | `P0` | `TEX-005`, `TEX-006` | `shaders/foliage_wind.gdshader` + `materials/mat_grass_verdant.tres` | Uses `R/G/B` vertex wind channels; `Alpha Scissor`; `Backlight`; zero shader compile warnings in Forward+ Vulkan. | `PLANNED` | Technical Artist |
| `TEC-002` | Author Godot 4.7 **World-Up Triplanar Mossy Stone Shader** | `P0` | `TEX-001`, `TEX-002` | `shaders/stone_moss_triplanar.gdshader` + `materials/mat_stone_mossy.tres` | Blends moss dynamically on `+Y` world normals regardless of rock/ruin rotation; breaks up UV tiling; maintains 60 FPS budget. | `PLANNED` | Technical Artist |
| `TEC-003` | Build **Torch Fire & Ambient Spores VFX** (`VFX-FIR-001`) | `P0` | `MOD-004` | `assets/vfx/fire/*` + `scenes/vfx/TorchFire.tscn` | Realistic flickering flame flipbook + embers; restrained `AgX` bloom; low overdraw (`GPUParticles3D`). | `PLANNED` | Technical Artist |
| `TEC-004` | Perform **Lookdev & Performance QA** on all Phase 2 `.glb` + PBR deliveries in `TestGym.tscn` | `P0` | `TEX-*`, `CHR-*`, `MOD-*`, `ENV-*` | Updated statuses (`READY FOR REVIEW` → `COMPLETED`) in `ASSET_CATALOG.md` & `licenses.md` | Every asset passes `BLENDER_TO_GODOT.md` Section 5 checklist (scale, pivot, normal orientation, BPTC compression, LODs, collision layers, license entry). | `PLANNED` | Technical Artist |

---

## 8. Godot Integrators (Gemini AGY)

| Task ID | Description | Priority | Dependencies | Expected Output | Acceptance Criteria | Status | Assigned Contributor |
|---|---|---|---|---|---|---|---|
| `INT-001` | Upgrade `materials/mat_*.tres` to reference Phase 2 PBR texture maps | `P0` | `TEX-001`–`TEX-007` | Shared `.tres` files in `materials/` | Zero broken references in `TestGym.tscn`/`AssetShowcase.tscn`; calibrated under `AgX`; VRAM compressed (BPTC). | `IN PROGRESS` *(6 of 9 sets integrated by AGY; Wood, Grass, Leather pending)* | Gemini AGY |
| `INT-002` | Swap `PlayerProxy` in `scenes/player/Player.tscn` with rigged **Main Warrior** (`CHR-PLR-001`) + wire animation controller | `P0` | `CHR-001`, `ANM-001`, `TEC-004` | Updated `Player.tscn` + `player_animator.gd` + `WeaponSocket.R` | Smooth locomotion blending; matches `CapsuleShape3D` (`1.80 m`); zero console errors. | `INTEGRATED` *(Landed by AGY; full combat state `AnimationTree` expansion in Phase 4)* | Gemini AGY |
| `INT-003` | Create reusable weapon `.tscn` scenes (`WPN-SWD-001`, `WPN-SWD-002`) + `WeaponData` `.tres` resources | `P0` | `MOD-001`, `MOD-002`, `TEC-004` | `scenes/combat/Greatsword.tscn`, `Longsword.tscn`, `resources/weapons/*.tres` | Mounted cleanly to `WeaponSocket.R`; `Hitbox` on Layer 4; `TrailStart`/`TrailEnd` markers present. | `IN PROGRESS` *(`Greatsword.tscn` landed by AGY; Longsword & `WeaponData` pending)* | Gemini AGY |
| `INT-004` | Create reusable Verdant Vale environment & prop `.tscn` prefabs (`ENV-*`, `ARC-*`, `PRP-*`) | `P0` | `ENV-001`–`ENV-006`, `MOD-003`, `MOD-004`, `TEC-001`–`TEC-004` | Modular `.tscn` prefabs (`assets/environment/verdant_vale/*.tscn` / `scenes/maps/verdant_vale/`) | Layer 1 (`World`) & Layer 7 (`CameraOccluder`) verified; LODs & `visibility_range` configured; `MultiMesh` ready. | `IN PROGRESS` *(7 initial `.tscn` prefabs + `AssetShowcase.tscn` landed by AGY)* | Gemini AGY |
| `INT-005` | Assemble **Basic & Elite Forest Enemy** `.tscn` rigs (`CHR-ENM-001`, `CHR-ENM-002`) | `P0` | `CHR-002`, `CHR-003`, `ANM-002`, `ANM-003`, `TEC-004` | `scenes/enemies/CorruptedWarrior.tscn`, `BrambleWarden.tscn` | Layer 3 (`Enemy`), Layer 5 (`Hurtbox`), Layer 4 (`Hitbox`), `NavigationAgent3D`, `AnimationTree` ready for Phase 4 AI. | `IN PROGRESS` *(`CorruptedWarrior.tscn` landed by AGY; `BrambleWarden.tscn` pending)* | Gemini AGY |
