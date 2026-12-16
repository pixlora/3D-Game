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
4. **Remaining Verdant Vale Gaps:** All Phase 2 P0 tasks below (`TEX-001`..`007`, `CHR-003`, `MOD-001`..`004`, `ENV-001`..`006`, `TEC-001`..`004`, `INT-001`..`005`) are now `INTEGRATED` at vertical-slice/production P0 baseline; only optional high-res `2K` hero sculpt/Skin-SSS polish passes on `CHR-001`/`CHR-002` remain open for later polish.

---

## 2. Texture Artists

| Task ID | Description | Priority | Dependencies | Expected Output | Acceptance Criteria | Status | Assigned Contributor |
|---|---|---|---|---|---|---|---|
| `TEX-001` | Author seamless PBR map set for **Mossy Stone** (`MAT-STN-001`) | `P0` | `REFERENCE_PROMPTS.md` | `assets/textures/rock_mossy/rock_mossy_{albedo,normal,orm}.png` (`1K–2K`) | Zero visible tiling at 4m repeat; de-lit sRGB albedo; OpenGL `+Y` normal; packed ORM (`R=AO, G=Rough, B=Metal`); realistic matte moss vs. damp stone roughness. | `INTEGRATED` *(1K by AGY)* | Gemini AGY / Texture Artist |
| `TEX-002` | Author **Weathered Stone** (`MAT-STN-002`) real PBR maps | `P0` | `REFERENCE_PROMPTS.md` | `assets/textures/stone_ruins/stone_ruins_{albedo,normal,orm}.png` (`1K–2K`) | Replaces procedural noise cleanly; crisp ashlar/granite micro-detail; roughness `0.72–0.95`; calibrated under `AgX` in `TestGym.tscn`. | `INTEGRATED` *(1K by AGY)* | Gemini AGY / Texture Artist |
| `TEX-003` | Upgrade **Ancient Wood** (`MAT-WOD-001`) to real PBR timber/plank maps | `P0` | `REFERENCE_PROMPTS.md` | `assets/textures/wood_aged/wood_aged_{albedo,normal,orm}.png` (`1K–2K`) | Visible grain, knots, splits; roughness `0.68–0.92`; zero plastic sheen. | `INTEGRATED` *(1K `wood_aged` set + `.tres`)* | Gemini AGY / Texture Artist |
| `TEX-004` | Author seamless **Natural Forest Soil** (`MAT-TRN-001`) PBR set | `P0` | `REFERENCE_PROMPTS.md` | `assets/textures/soil_forest/soil_forest_{albedo,normal,orm}.png` (`1K–2K`) | Organic loam/pebbles/twigs; damp-vs-dry roughness breakup; seamless on terrain. | `INTEGRATED` *(1K by AGY)* | Gemini AGY / Texture Artist |
| `TEX-005` | Author **Forest Grass & Undergrowth** foliage atlas (`MAT-GRS-001`) | `P0` | `REFERENCE_PROMPTS.md` | `assets/textures/foliage_verdant/foliage_verdant_{albedo,normal,orm}.png` (`1K`) | Muted realistic temperate greens; crisp alpha scissor mask; zero neon saturation. | `INTEGRATED` *(1K atlas + `.tres`)* | Gemini AGY / Texture Artist |
| `TEX-006` | Author seamless **Ancient Tree Bark** (`MAT-BRK-001`) + oak leaf atlas | `P0` | `REFERENCE_PROMPTS.md` | `assets/textures/bark_ancient/*` + `assets/textures/foliage_oak/*` (`1K–2K`) | Deep furrowed normal relief; lichen/moss variation; clean alpha-tested leaf clusters. | `INTEGRATED` *(1K by AGY)* | Gemini AGY / Texture Artist |
| `TEX-007` | Upgrade **Forged Metal** (`MAT-MTL-001`) & **Worn Leather** (`MAT-LTH-001`) PBR sets | `P0` | `REFERENCE_PROMPTS.md` | `assets/textures/metal_steel_worn/*` & `assets/textures/leather_worn/*` (`1K–2K`) | Metal `metallic 0.90+` bare / `0.0` rust; leather pebble grain + creases (`roughness 0.48–0.82`). | `INTEGRATED` *(Metal, Leather, Cloth 1K sets)* | Gemini AGY / Texture Artist |

---

## 3. Character Artists

| Task ID | Description | Priority | Dependencies | Expected Output | Acceptance Criteria | Status | Assigned Contributor |
|---|---|---|---|---|---|---|---|
| `CHR-001` | Sculpt, retopo, UV, and texture **Main Warrior** (`CHR-PLR-001`) | `P0` | `CHARACTER_STANDARDS.md`, `TEX-007` | `assets/characters/hero_warrior/hero_warrior.glb` + `2K` PBR hero maps | `45K–65K` tris; `1.80–1.84 m` height; feet `(0,0,0)`; facing `-Z`; skin SSS mask; <= 5 material slots; verified in `AssetShowcase.tscn`. | `IN PROGRESS` *(Initial `hero_warrior.glb` integrated by AGY; high-res sculpt/2K polish pending)* | Gemini AGY / Character Artist |
| `CHR-002` | Sculpt, retopo, UV, and texture **Basic Forest Enemy** (`CHR-ENM-001`) | `P0` | `CHARACTER_STANDARDS.md` | `assets/characters/corrupted_warrior/corrupted_warrior.glb` + `2K` packed PBR sheet | `22K–32K` tris; `1.85–1.99 m`; <= 3 material slots; rusted armor + moss/bark fusion. | `IN PROGRESS` *(Initial `corrupted_warrior.glb` integrated by AGY; high-res polish pending)* | Gemini AGY / Character Artist |
| `CHR-003` | Sculpt, retopo, UV, and texture **Elite Forest Enemy** (`CHR-ENM-002`) | `P0` | `CHARACTER_STANDARDS.md` | `assets/characters/enemy_bramble_warden/enemy_bramble_warden.glb` + `BrambleWarden.tscn` | `35K–48K` tris; `2.35–2.54 m` height; imposing silhouette; oxidized plate + twisted oak roots + halberd; A-pose. | `INTEGRATED` *(`enemy_bramble_warden.glb` + `.tscn`)* | Gemini AGY / Character Artist |

---

## 4. 3D Modelers (Weapons & Props)

| Task ID | Description | Priority | Dependencies | Expected Output | Acceptance Criteria | Status | Assigned Contributor |
|---|---|---|---|---|---|---|---|
| `MOD-001` | Model, UV, bake, and texture **Forged Greatsword** (`WPN-SWD-001`) | `P0` | `CHARACTER_STANDARDS.md`, `TEX-007` | `assets/weapons/greatsword/greatsword.glb` + `Greatsword.tscn` + `WeaponData` | `4K–7.5K` tris; `1.49–1.55 m` length; grip at `(0,0,0)`; `TrailStart`/`TrailEnd` + Hitbox. | `INTEGRATED` | Gemini AGY / 3D Modeler |
| `MOD-002` | Model, UV, bake, and texture **Knight's Longsword** (`WPN-SWD-002`) | `P0` | `CHARACTER_STANDARDS.md`, `TEX-007` | `assets/weapons/longsword/longsword_knight.glb` + `Longsword.tscn` + `WeaponData` | `1.12 m` length; grip at `(0,0,0)`; diamond cross-section & leather grip + `TrailStart`/`TrailEnd`. | `INTEGRATED` | Gemini AGY / 3D Modeler |
| `MOD-003` | Model & texture **Wooden Crates & Barrels Kit** (`PRP-CNT-001`, 3 variants) | `P0` | `ENVIRONMENT_STANDARDS.md`, `TEX-003`, `TEX-007` | `assets/environment/props/{crate_wooden,chest_supply,barrel_wooden}.glb` + `.tscn` | Base `(0,0,0)`; uses shared `mat_wood_aged.tres` / `mat_metal_steel_worn.tres`; box/cylinder colliders. | `INTEGRATED` | Gemini AGY / 3D Modeler |
| `MOD-004` | Model & texture **Medieval Iron Torches & Standing Brazier** (`PRP-LGT-001`) | `P0` | `ENVIRONMENT_STANDARDS.md`, `TEX-007` | `assets/environment/props/{torch_wall,brazier_standing}.glb` + `.tscn` | Proper mount/base pivots; glowing coal emissive + `TorchFire.tscn`. | `INTEGRATED` | Gemini AGY / 3D Modeler |

---

## 5. Environment Artists

| Task ID | Description | Priority | Dependencies | Expected Output | Acceptance Criteria | Status | Assigned Contributor |
|---|---|---|---|---|---|---|---|
| `ENV-001` | Author **Large Ancient Trees** (3 variants, `ENV-TRE-001`) & **Small Trees** (3 variants, `ENV-TRE-002`) | `P0` | `ENVIRONMENT_STANDARDS.md`, `TEX-006` | `assets/environment/verdant_vale/ancient_tree_{a,b,c}.glb`, `small_tree_{a,b,c}.glb` | Wind vertex colors (`R/G/B`); trunk colliders; `visibility_range` configured. | `INTEGRATED` | Gemini AGY / Environment Artist |
| `ENV-002` | Author **Bushes/Ferns** (`ENV-FOL-001`, 4 variants) & **Grass Clumps** (`ENV-FOL-002`, 3 variants) | `P0` | `ENVIRONMENT_STANDARDS.md`, `TEX-005` | `assets/environment/verdant_vale/{fern_clump_a,b,bush_forest_a,bush_bramble_b,grass_clump_a,b,c}.glb` | Curved non-planar cards; upward normals; wind vertex colors; `MultiMesh`-ready. | `INTEGRATED` | Gemini AGY / Environment Artist |
| `ENV-003` | Sculpt & export **Natural Rocks** (`ENV-RCK-001`, 3 variants) & **Mossy Stones** (`ENV-RCK-002`, 4 variants) | `P0` | `ENVIRONMENT_STANDARDS.md`, `TEX-001`, `TEX-002` | `assets/environment/verdant_vale/mossy_boulder_{a..d}.glb`, `rock_granite_{a..c}.glb` | Watertight 360° meshes; base at `y=0`; world-up mossy stone & granite materials. | `INTEGRATED` | Gemini AGY / Environment Artist |
| `ENV-004` | Build **Ancient Stone Walls Kit** (`ARC-RUN-001`, 4 segments) & **Ruined Pillars Kit** (`ARC-RUN-002`, 3 variants) | `P0` | `ENVIRONMENT_STANDARDS.md`, `TEX-001`, `TEX-002` | `assets/environment/verdant_vale/ruin_wall_*.glb`, `ruin_*_pillar*.glb` | Modular grid pieces; clean UV2 lightmap readiness; Layer 1 + 7 colliders. | `INTEGRATED` | Gemini AGY / Environment Artist |
| `ENV-005` | Sculpt & export **Broken Ancient Statues** (`ARC-RUN-003`, 2 landmark variants) | `P0` | `ENVIRONMENT_STANDARDS.md`, `TEX-001` | `assets/environment/verdant_vale/{statue_guardian_broken,statue_kneeling_mossy}.glb` + `.tscn` | Strong landmark silhouettes; world-up mossy stone; Layer 1 + 7 colliders. | `INTEGRATED` | Gemini AGY / Environment Artist |
| `ENV-006` | Build **Medieval Arched Stone Bridge** (`ARC-BRG-001`) & **Ancient Ruined Gatehouse** (`ARC-GAT-001`) | `P0` | `ENVIRONMENT_STANDARDS.md`, `TEX-001`, `TEX-002`, `TEX-007` | `assets/environment/verdant_vale/{bridge_stone_arched,gate_ancient_ruined}.glb` + `.tscn` | Walkable bridge deck (`<= 22°` slope); `4.2 m × 4.6 m` gate clearance; Layer 1 + 7 colliders. | `INTEGRATED` | Gemini AGY / Environment Artist |

---

## 6. Animators & Riggers

| Task ID | Description | Priority | Dependencies | Expected Output | Acceptance Criteria | Status | Assigned Contributor |
|---|---|---|---|---|---|---|---|
| `ANM-001` | Rig & skin **Main Warrior** (`CHR-PLR-001`) + core locomotion & combat animation suite | `P0` | `CHR-001`, `CHARACTER_STANDARDS.md` | `hero_warrior.glb` (30 bones + `WeaponSocket.R/L`, `BackWeaponSocket`, `HeadSocket`) | 13 clips (`Idle`, `Walk`, `Run`, `Sprint`, `Jump`, `Fall`, `Dodge`, `AttackLight`, `AttackLight2`, `AttackHeavy`, `HitReact`, `Stagger`, `Death`). | `INTEGRATED` | Gemini AGY / Rigger |
| `ANM-002` | Rig, skin & animate **Basic Forest Enemy** (`CHR-ENM-001`) | `P0` | `CHR-002`, `CHARACTER_STANDARDS.md` | `corrupted_warrior.glb` (30 bones) | 8 clips (`Idle`, `Walk`, `Chase`, `Attack`, `LungeAttack`, `HitReact`, `Stagger`, `Death`). | `INTEGRATED` | Gemini AGY / Rigger |
| `ANM-003` | Rig, skin & animate **Elite Forest Enemy** (`CHR-ENM-002`) | `P0` | `CHR-003`, `CHARACTER_STANDARDS.md` | `enemy_bramble_warden.glb` (30 bones) | 7 clips (`Idle`, `Walk`, `Charge`, `AttackCleave`, `AttackSweep`, `Stagger`, `Death`). | `INTEGRATED` | Gemini AGY / Rigger |

---

## 7. Technical Artists

| Task ID | Description | Priority | Dependencies | Expected Output | Acceptance Criteria | Status | Assigned Contributor |
|---|---|---|---|---|---|---|---|
| `TEC-001` | Author Godot 4.7 **Wind Foliage Shader** (trees, bushes, grass) | `P0` | `TEX-005`, `TEX-006` | `shaders/foliage_wind.gdshader` + `materials/mat_grass_verdant.tres` + `mat_env_foliage_oak.tres` | Uses `R/G/B` vertex wind channels; `Alpha Scissor`; `Backlight`; zero shader compile warnings in Forward+ Vulkan. | `INTEGRATED` | Gemini AGY / Technical Artist |
| `TEC-002` | Author Godot 4.7 **World-Up Triplanar Mossy Stone Shader** | `P0` | `TEX-001`, `TEX-002` | `shaders/stone_moss_triplanar.gdshader` + `materials/mat_stone_mossy.tres` | Blends moss dynamically on `+Y` world normals regardless of rock/ruin rotation; breaks up UV tiling; maintains 60 FPS budget. | `INTEGRATED` | Gemini AGY / Technical Artist |
| `TEC-003` | Build **Torch Fire & Ambient Spores VFX** (`VFX-FIR-001`) | `P0` | `MOD-004` | `assets/vfx/fire/*` + `scenes/vfx/TorchFire.tscn` | Realistic flickering flame flipbook + embers; restrained `AgX` bloom; low overdraw (`GPUParticles3D`). | `INTEGRATED` | Gemini AGY / Technical Artist |
| `TEC-004` | Perform **Lookdev & Performance QA** on all Phase 2 `.glb` + PBR deliveries in `TestGym.tscn` / `AssetShowcase.tscn` | `P0` | `TEX-*`, `CHR-*`, `MOD-*`, `ENV-*` | Updated statuses (`INTEGRATED`) in `ASSET_CATALOG.md` & `licenses.md` | Every asset passes `BLENDER_TO_GODOT.md` Section 5 checklist (scale, pivot, normal orientation, BPTC compression, LODs, collision layers, license entry). | `INTEGRATED` | Gemini AGY / Technical Artist |

---

## 8. Godot Integrators (Gemini AGY)

| Task ID | Description | Priority | Dependencies | Expected Output | Acceptance Criteria | Status | Assigned Contributor |
|---|---|---|---|---|---|---|---|
| `INT-001` | Upgrade `materials/mat_*.tres` to reference Phase 2 PBR texture maps | `P0` | `TEX-001`–`TEX-007` | Shared `.tres` files in `materials/` | Zero broken references in `TestGym.tscn`/`AssetShowcase.tscn`; calibrated under `AgX`; VRAM compressed (BPTC). | `INTEGRATED` | Gemini AGY |
| `INT-002` | Swap `PlayerProxy` in `scenes/player/Player.tscn` with rigged **Main Warrior** (`CHR-PLR-001`) + wire animation controller | `P0` | `CHR-001`, `ANM-001`, `TEC-004` | Updated `Player.tscn` + `player_animator.gd` + `WeaponSocket.R` | Smooth locomotion blending; matches `CapsuleShape3D` (`1.80 m`); zero console errors. | `INTEGRATED` | Gemini AGY |
| `INT-003` | Create reusable weapon `.tscn` scenes (`WPN-SWD-001`, `WPN-SWD-002`) + `WeaponData` `.tres` resources | `P0` | `MOD-001`, `MOD-002`, `TEC-004` | `scenes/combat/Greatsword.tscn`, `Longsword.tscn`, `resources/weapons/*.tres` | Mounted cleanly to `WeaponSocket.R`; `Hitbox` on Layer 4; `TrailStart`/`TrailEnd` markers present. | `INTEGRATED` | Gemini AGY |
| `INT-004` | Create reusable Verdant Vale environment & prop `.tscn` prefabs (`ENV-*`, `ARC-*`, `PRP-*`) | `P0` | `ENV-001`–`ENV-006`, `MOD-003`, `MOD-004`, `TEC-001`–`TEC-004` | Modular `.tscn` prefabs (`assets/environment/verdant_vale/*.tscn`, `assets/environment/props/*.tscn`) | Layer 1 (`World`) & Layer 7 (`CameraOccluder`) verified; LODs & `visibility_range` configured; `MultiMesh` ready. | `INTEGRATED` | Gemini AGY |
| `INT-005` | Assemble **Basic & Elite Forest Enemy** `.tscn` rigs (`CHR-ENM-001`, `CHR-ENM-002`) | `P0` | `CHR-002`, `CHR-003`, `ANM-002`, `ANM-003`, `TEC-004` | `scenes/enemies/CorruptedWarrior.tscn`, `BrambleWarden.tscn` | Layer 3 (`Enemy`), Layer 5 (`Hurtbox`), Layer 4 (`Hitbox`), `NavigationAgent3D`, `AnimationTree` ready for Phase 4 AI. | `INTEGRATED` | Gemini AGY |
