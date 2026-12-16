# AGENTS.md — AETHERION Development & Technical Standards

This file is the authoritative engineering, art-direction, and workflow specification for all AI coding agents and contributors working on **AETHERION**. Read this document in full before inspecting, creating, or modifying any project file.

---

## 1. Project Identity & Repository State

| Field | Specification |
|---|---|
| **Project Name** | AETHERION |
| **Genre** | 3D High Fantasy Action RPG, Hack and Slash, Semi Open World, Single Player |
| **Perspective** | Third-Person Real-Time Action Combat (default) |
| **Engine** | Godot Engine 4.x (Forward+ Renderer, Vulkan) |
| **Scripting** | GDScript (statically typed) |
| **3D Authoring** | Blender → GLB / glTF 2.0 interchange |
| **Version Control** | Git + GitHub + Git LFS |
| **Target Platform** | Windows 64-bit PC (baseline: NVIDIA RTX 4060 8 GB, 16 GB RAM, 1080p @ 60 FPS) |

### Current Repository State
- **Status:** Phase 1 (Foundation) and Phase 2 (Asset Library P0 Complete) landed (`project.godot`, Git + Git LFS, 10 seamless 1K PBR texture sets, `foliage_wind` & `stone_moss_triplanar` shaders, rigged `hero_warrior` + `corrupted_warrior` + elite `enemy_bramble_warden`, `Greatsword` + `Longsword` + `WeaponData`, full Verdant Vale trees/undergrowth/grass/boulders/ruins/statues/bridge/gatehouse kit, medieval props, `TorchFire` VFX, and `AssetShowcase`).
- **Godot Version Pinning:** Pinned to **Godot `4.7.2.stable`** (`config/features=PackedStringArray("4.7", "Forward Plus")`, `rendering/rendering_device/driver.windows="vulkan"`, `physics/3d/physics_engine="Jolt Physics"`). See `documentation/technical/engine_baseline.md` for full baseline configuration. Every agent must verify `project.godot` before relying on version-specific Godot 4 APIs (e.g., `AgX` tonemapping, `CompositorEffect`, `SkeletonModifier3D`, `PhysicsInterpolation`).

---

## 2. Visual Direction — Non-Negotiable

**Core Mandate: PHOTOREALISTIC, HIGH-FIDELITY, REALISTIC 3D GRAPHICS.**

AETHERION is a grounded, tactile, high-fidelity realistic fantasy world. Every environment, character, prop, and material must look physically plausible, weathered, and atmospheric.

### Visual Benchmarks (Quality & Atmosphere Only)
- *Black Myth: Wukong* — foliage density, natural stone/bark micro-detail, volumetric atmosphere.
- *Final Fantasy XVI* — grounded medieval-fantasy architecture, metal/fabric material response, dramatic lighting.
- *Elden Ring* — monumental silhouette composition, readable landmarks, painterly-yet-grounded lighting mood.

> **IP Rule:** Use these titles strictly as visual-quality and craft benchmarks. Never copy copyrighted characters, maps, silhouettes, textures, or designs.

### 2.1 PBR Material & Texture Standards

Use Godot's Physically Based Rendering (PBR) Metalness/Roughness workflow (`StandardMaterial3D` or custom `ShaderMaterial` for terrain/foliage/water/special surfaces).

- **Required Maps (as appropriate per surface):**
  - **Albedo (Base Color):** sRGB, free of baked directional lighting or harsh shadows.
  - **Normal Map:** OpenGL (+Y) tangent-space normal map with clear micro-surface detail.
  - **ORM Packed Map (preferred):** `R = Ambient Occlusion`, `G = Roughness`, `B = Metallic` (linear, no sRGB) to minimize texture fetches and VRAM.
  - **Height / Parallax / Detail Normal:** Use where silhouette or close-up depth benefits (stone walls, cobbled paths, hero surfaces).
  - **Emission:** Only for actual light-emitting elements (crystals, embers, runes, torches).
- **Surface Imperfection Rule:** High fidelity is **not** excessive smoothness. Every real material has roughness breakup, micro-scratches, edge wear, dirt/cavity accumulation, and subtle color variation.

| Material Class | Required Physical Characteristics |
|---|---|
| **Stone** | Natural cracks, erosion, uneven roughness, crevice dirt/AO, moss/lichen in damp zones, visible mineral grain. |
| **Metal** | Accurate metallic reflectance (`0.85–1.0` on bare metal, `0.0` on rust/grime), fine scratches, micro-dents, oxidation/patina, worn edges, varied roughness. |
| **Wood** | Directional grain, knots, splits, surface scratches, moisture darkening near ground contact, uneven matte-to-satin roughness. |
| **Fabric** | Visible weave/fibers in normal + roughness, natural folds, stitching/seams, frayed hems, dirt near lower edges; zero plastic sheen. |
| **Skin** | Pore/micro-texture in normal map, realistic specular/roughness variation (oilier T-zone vs. drier cheeks), subtle Subsurface Scattering (`SSS` Skin mode in Forward+) where supported; never waxy or plastic. |
| **Nature** | Deeply furrowed bark, veined leaves with `Backlight` / translucency, varied grass blades, fractured irregular rock formations, layered soil/gravel/moss blending. |

### 2.2 Strictly Avoid

Never produce or integrate assets, shaders, or scenes exhibiting:
- Cartoon, stylized, cel-shaded, or anime aesthetics/proportions.
- Low-poly faceted geometry or flat-shaded surfaces.
- Plastic-looking, overly glossy, or uniformly smooth materials.
- Oversimplified silhouettes or generic mobile-game art quality.
- Flat, low-contrast lighting lacking shadow depth or atmospheric separation.
- Obvious repeating/tiling textures on terrain, cliffs, walls, or roads (use macro variation, triplanar/world-space detail, decals, or vertex blending).
- Unrealistic mirror-like reflections on non-metallic or rough surfaces.

### 2.3 Lighting & Atmosphere (Forward+ / Vulkan)

Verify every rendering feature against the project's actual Godot 4.x version before enabling it.

- **Sun & Shadows:** `DirectionalLight3D` with physically plausible color temperature, soft shadow blur, and `PSSM 4 Splits` (`directional_shadow_mode`) tuned to prevent shadow acne and Peter-Panning.
- **Global Illumination:** Choose per-scene based on budget and dynamism:
  - `LightmapGI` for static hubs/interiors (e.g., Elarion interiors, temples).
  - `VoxelGI` or `SDFGI` for dynamic outdoor regions (profile cost before locking in).
- **Ambient & Contact Detail:** `SSAO` and `SSIL` (when frame budget permits) to ground objects in crevices and foliage.
- **Atmosphere:** `WorldEnvironment` with physically based sky (`PhysicalSkyMaterial` / `ProceduralSkyMaterial` / HDRI `PanoramaSkyMaterial`), depth fog / aerial perspective, and `VolumetricFog` where it strengthens depth (forest shafts, snowstorms, cavern mist).
- **Reflections:** `ReflectionProbe`s placed per architectural/biome zone; `SSR` used selectively on water/wet stone if within GPU budget.
- **Tonemapping & Post:** Filmic tonemapping (`ACES` or `AgX` if supported by project Godot version), restrained `Glow`/bloom (high threshold so only genuine highlights/magic bloom), subtle per-biome color grading.
- **Performance Gate:** Never enable every expensive Forward+ effect simultaneously without profiling on the RTX 4060 baseline.

---

## 3. World Design — Semi Open World

The world is structured as **interconnected, independently loadable regions** rather than one monolithic open-world map. Regions connect via controlled transition points (gates, mountain passes, portals, roads) using asynchronous scene loading.

### 3.1 Elarion Kingdom — Central Hub
- **Environment:** Massive fortified castles, medieval stone/timber buildings, cobbled stone roads, marketplaces, bridges, fountains, NPC districts, blacksmith forge, merchant stalls, quest boards/locations.
- **Role:** Primary player hub — progression, crafting/equipment upgrades, merchant trading, NPC dialogue, quest management.

### 3.2 Verdant Vale — Enchanted Forest *(First Playable Region)*
- **Environment:** Dense ancient forests, layered realistic vegetation, rivers and waterfalls, moss-covered ancient ruins, stone bridges, abandoned structures, hidden caves, subtle magical landmarks.
- **Enemies:** Forest creatures, wolves, corrupted warriors, forest monsters, regional mini-boss / boss.

### 3.3 Frostfall Peaks — Frozen Mountains
- **Environment:** Snow-covered alpine peaks, frozen lakes, ice caves, abandoned fortresses, snow-laden pine forests, ancient weathered temples.
- **Enemies:** Ice creatures, frost warriors, frozen monsters.

### 3.4 Solstice Desert — Ancient Desert Kingdom
- **Environment:** Vast sandstone formations and dunes, buried temples, carved sandstone architecture, ruined cities, underground chambers, oasis pockets.
- **Enemies:** Sand creatures, ancient guardians, desert monsters.

### 3.5 Aether Sanctum — Endgame Region
- **Environment:** Floating islands, monumental ancient arcane architecture, glowing crystalline formations, shattered ruins, grand final boss arena.
- **Role:** Endgame progression and final boss encounter.

---

## 4. Gameplay Design & Systems

AETHERION is a **third-person real-time action RPG** focused on weighty, responsive melee and magic combat.

### 4.1 Core Gameplay Pillars
- **Player Controller:**
  - Third-person camera-relative movement (`CharacterBody3D`), smooth orientation, walk/run/sprint, jump (where level traversal requires it), directional dodge/roll with invulnerability frames (i-frames).
  - Third-person `SpringArm3D` camera rig with smooth damping, collision avoidance, and optional target lock-on.
  - Core stats: Health, Stamina (sprint, attacks, dodge), Mana (skills, elemental magic).
- **Combat System:**
  - Light attack, heavy attack, multi-hit combo chains with input buffering and animation cancel windows.
  - Weapon-driven attacks with animation-synced hitbox activation (`Area3D` `HitboxComponent` / `HurtboxComponent`).
  - Damage calculation (base weapon damage, scaling, resistances, elemental modifiers).
  - Hit reactions, poise/stagger thresholds, hitstop/camera micro-shake for impact feel.
  - Active skills and elemental magic (fire, ice, arcane/aether).
  - Explicit combat state machine (idle, move, attack, dodge, stagger, cast, dead) — never tangled boolean flags.
- **Enemy AI & Encounters:**
  - Perception/detection (vision cone, proximity, aggro leash).
  - States: `Idle`, `Patrol`, `Chase`, `Attack`, `TakeDamage`, `Stagger`, `Death`.
  - Navigation via `NavigationRegion3D` / `NavigationAgent3D`.
  - Tiers: Basic enemies, Elite enemies, Mini-bosses, Main bosses (multi-phase patterns).
- **Player Progression:**
  - Weapons, armor slots, accessories, inventory, skills, health/stamina upgrades, experience/leveling.
  - Data-driven via custom Godot `Resource` classes (`.tres`).
- **Supporting Systems:**
  - Main menu, pause menu, HUD (health/stamina/mana bars, stamina regen, boss bar, weapon/skill slots), quest tracking, NPC interaction & dialogue, save/load serialization, async scene transitions, settings menu (graphics, audio, controls), audio bus management (`Master`, `Music`, `SFX`, `Ambience`, `Voice`).

### 4.2 Incremental Implementation Rule
**Do not build every meta-system before a playable core exists.** Follow the phased roadmap in Section 12. Menus, inventory, quests, and save/load come after movement, camera, combat, and enemy AI work cleanly in a playable test space.

---

## 5. 3D Asset Production Pipeline

**Primary Tooling:** Blender → `.glb` (glTF 2.0 binary) → Godot 4.

### 5.1 Production Flow
```
Concept Reference → 3D Modeling → UV Mapping → PBR Texturing → Material Setup
→ Rigging & Animation (if skeletal) → Export GLB → Import into Godot → Scene Integration → In-Engine Verification
```

### 5.2 Blender → Godot Technical Conventions
- **Scale & Units:** Metric (`1.0 Blender unit = 1.0 meter = 1.0 Godot unit`). Humanoid characters ~`1.75–1.85 m` tall.
- **Orientation:** Apply all transforms (`Ctrl+A` → Rotation & Scale) before export. Characters and weapons face Godot forward (`-Z` in Godot; Blender glTF exporter `+Y Up` enabled).
- **Origin / Pivot:**
  - Characters & creatures: `(0, 0, 0)` at feet center.
  - Props & architecture: logical placement pivot (bottom center or snap corner for modular kits).
  - Weapons: grip center aligned to hand attachment socket (`BoneAttachment3D`).
- **UVs:** Clean non-overlapping UVs for unique assets; consistent texel density across modular environment kits; generate UV2 if the asset will receive baked `LightmapGI`.
- **Shading & Topology:** Clean quads/tris, weighted normals / explicit sharp edges (no flat-faceted shading on organic/curved forms).
- **Export Format:** `.glb` with tangents exported, modifiers applied, only required animations/armatures included, and no stray cameras or lights unless intentionally authored.

### 5.3 Asset Categories
- **Characters:** Main warrior, NPCs, merchants, blacksmith, basic enemies, elite enemies, mini-bosses, main bosses.
- **Weapons:** Longsword, greatsword, dual blades, magic staff, shield, special/boss weapons.
- **Armor:** Helmet, chest armor, gloves, boots, accessories.
- **Environment:** Trees, rocks, grass, bushes, flowers, cliffs, mountains, rivers, waterfalls, ruins, stone walls, pillars, buildings, bridges, gates, statues.
- **Props:** Barrels, crates, torches, lanterns, furniture, containers, decorative dressing.
- **VFX:** Sword trails, magic projectiles, fire, ice, hit impacts, healing, ambient magical particles, boss telegraphs/effects.

### 5.4 Strict Asset Classification
Agents must explicitly distinguish between:
1. **Concept images** (2D reference art — never usable as 3D geometry).
2. **Raw 3D models** (untextured or unrigged meshes — not game-ready).
3. **Textures** (PBR image maps).
4. **Game-ready assets** (imported `.glb` + verified `.tres` materials + collision + LODs + `.tscn` wrapper ready for placement).

Never treat a concept image as a 3D model, and never drop unverified raw meshes directly into production maps without collision, scale, and material checks.

### 5.5 Third-Party Assets
Before integrating any external asset:
1. Verify license terms (CC0, CC-BY, MIT, commercial license).
2. Confirm commercial-use permission.
3. Record source URL, author, license, and attribution text in `documentation/asset_list/licenses.md`.
4. Inspect topology, scale, PBR maps, and visual fit against Section 2 (reject stylized/low-poly/plastic assets).

---

## 6. Godot Project Architecture

### 6.1 Target Directory Layout
```text
AETHERION/
├── project.godot
├── AGENTS.md
├── assets/
│   ├── characters/
│   ├── environment/
│   ├── weapons/
│   ├── armor/
│   ├── animations/
│   ├── materials/
│   ├── textures/
│   ├── vfx/
│   ├── audio/
│   └── ui/
├── scenes/
│   ├── main/
│   ├── player/
│   ├── enemies/
│   ├── npcs/
│   ├── maps/
│   ├── combat/
│   └── ui/
├── scripts/
│   ├── player/
│   ├── enemies/
│   ├── combat/
│   ├── systems/
│   └── managers/
├── resources/
│   ├── items/
│   ├── weapons/
│   ├── skills/
│   └── enemies/
├── materials/
├── shaders/
└── documentation/
    ├── game_design/
    ├── map_design/
    ├── asset_list/
    └── technical/
```

> **Adaptation Rule:** Once directories and conventions are established in the repo, follow them. Never reorganize existing folders or move tracked scenes/resources without a clear technical reason and full reference migration.

### 6.2 Architectural Patterns
- **Composition Over Inheritance:** Build entities from focused reusable child components (e.g., `HealthComponent`, `StaminaComponent`, `HitboxComponent`, `HurtboxComponent`, `StateMachine`) rather than deep class hierarchies.
- **Data-Driven Design:** Define weapons, armor, items, skills, and enemy stats as `Resource` subclasses in `resources/` so designers can tune values without editing code.
- **Signal-Up, Call-Down:** Parents call methods on direct children; children emit signals to notify parents or decoupled systems.
- **Minimal Autoloads:** Keep singletons few and narrowly scoped (e.g., `GameManager`, `SceneManager`, `AudioManager`, `SaveManager`). Do not dump gameplay logic into global autoloads.
- **Visual/Logic Separation:** Gameplay scripts manage state, hitboxes, stats, and timing; visual/audio nodes react via signals or dedicated controller calls.

---

## 7. GDScript Coding Standards

- **Godot Compatibility:** Write GDScript strictly compatible with the Godot 4.x version declared in `project.godot`.
- **Static Typing:** Annotate variables, parameters, return types, and typed arrays (`var health: float = 100.0`, `var items: Array[ItemData] = []`, `func apply_damage(amount: float) -> void:`).
- **Naming Conventions:**
  - `PascalCase` for `class_name`, node names, and `.tscn` scene files (or consistent `snake_case` filenames if established — pick one per repo and stay consistent; GDScript `.gd` files use `snake_case`).
  - `snake_case` for variables, functions, signals, and `.gd` scripts.
  - `SCREAMING_SNAKE_CASE` for constants and enum members.
  - `_prefix` for private methods/variables and unused callback parameters.
- **Single Responsibility:** Keep scripts concise and focused. Split unrelated responsibilities into components or helper classes; avoid monolithic god-scripts.
- **No Duplication:** Extract shared combat math, state-machine bases, or interaction interfaces rather than copy-pasting across player and enemies.
- **Inspector Exports:** Use `@export` (and `@export_group` / `@export_range`) for designer-tunable values.
- **Safe Node References:** Prefer `@export` node/resource references or scene-unique names (`%AnimationTree`) over brittle relative paths (`get_node("../../...")`).
- **Null & Lifecycle Safety:** Guard external/dynamic references with `if target and is_instance_valid(target):` and handle invalid scene states cleanly without silent failures.
- **Comments:** Explain *why* (non-obvious invariants, frame-timing constraints, engine workarounds), never narrate what the line obviously does.
- **Inspect Before Editing:** Always read existing scripts and scenes before modifying them. Never invent node names, methods, signals, resource paths, or project settings without verifying they exist.
- **Preserve Working Code:** Never silently delete or disable existing functionality. Check whether a system already exists before creating a new one.

---

## 8. Map & Environment Design Standards

Maps must be **modular** and composed from smaller reusable sub-scenes so multiple contributors can work without `.tscn` merge conflicts.

### 8.1 Regional Scene Structure Example
```text
scenes/maps/verdant_vale/
├── VerdantVale.tscn        # Root assembly scene
├── terrain/                # Terrain meshes/chunks & collision
├── vegetation/             # MultiMesh foliage layers & hero trees
├── architecture/           # Ruins, bridges, gates, structures
├── props/                  # Interactive & storytelling dressing
├── enemies/                # Encounter spawners & patrol paths
├── lighting/               # WorldEnvironment, sun, ReflectionProbes, fog volumes
└── boss_arena/             # Self-contained boss arena sub-scene
```

### 8.2 Level Design Requirements
Every playable region must intentionally author:
- **Spawn & Checkpoint Locations:** Clear, safe entry points with sightlines toward the first landmark.
- **Visual Landmarks:** Towering silhouettes (ruined spires, massive ancient trees, distant castles, glowing crystals) for intuitive navigation without relying solely on minimaps.
- **Exploration Paths & Loops:** Primary routes, side paths, verticality, and shortcuts.
- **Combat Spaces:** Readable arenas with clean camera clearance, varied cover/hazards, and fair footing.
- **Enemy Placement:** Purposeful encounter composition (scouts, patrols, ambushes, elite guards) — never random scattering.
- **Loot & Secret Areas:** Rewarding off-path discoveries tied to environmental storytelling.
- **Boss Arenas:** Distinct entrance, clear boundary geometry, dramatic lighting, camera-safe scale.
- **Region Exits:** Explicit transition triggers/gates connecting to adjacent regions.

---

## 9. Performance & Optimization

**Hardware Baseline:** Windows 64-bit, **NVIDIA RTX 4060 (8 GB VRAM)**, **16 GB RAM**.
**Performance Target:** **1080p @ 60 FPS** (16.6 ms total frame budget), verified via profiling as scenes grow.

### 9.1 Texture Resolution Guidelines (Starting Targets)
| Asset Tier | Starting Resolution | Notes |
|---|---|---|
| **Main Character** | Up to 2K (`2048×2048`) | Split by logical material sets if needed; keep VRAM lean. |
| **Hero Weapons** | 1K–2K (`1024–2048`) | Close to camera during combat/inspection. |
| **Environment Assets** | 1K (`1024×1024`) | Tileables + trim sheets; upscale to 2K only for hero focal pieces. |
| **Small Props** | 512px–1K (`512–1024`) | Share texture atlases/trim sheets where practical. |

- Enable desktop **VRAM Compression** (`VRAM Compressed` / BPTC) and **Mipmaps** on 3D textures.
- Upscale textures only when screen-space detail justifies the VRAM cost.

### 9.2 Rendering & Physics Discipline
- **Material Reuse:** Share `.tres` materials and shaders across assets; never duplicate identical materials per instance.
- **LODs & Visibility Ranges:** Enable mesh LOD generation on import (or author custom LODs for hero foliage/architecture) and configure `visibility_range_begin` / `visibility_range_end` with fade margins for props and foliage.
- **Instancing:** Use `MultiMeshInstance3D` for grass, bushes, small rocks, and repeated environmental dressing.
- **Occlusion Culling:** Bake `OccluderInstance3D` data for dense hubs (Elarion), ruins, caves, and interior spaces.
- **Lighting Budget:** Keep real-time shadow-casting `OmniLight3D` / `SpotLight3D` counts tight; enable distance fade on local lights; bake static lighting (`LightmapGI`) where geometry and lights do not move.
- **Transparency:** Minimize alpha-blended overdraw; use `Alpha Scissor` or `Alpha Hash` for foliage and hair cards.
- **Collision & Physics:** Use primitive shapes (`BoxShape3D`, `CapsuleShape3D`, `SphereShape3D`) or simplified `ConvexPolygonShape3D` for props, characters, and weapons. Reserve `ConcavePolygonShape3D` strictly for static terrain and simplified architectural collision meshes.
- **Profile, Never Guess:** Use Godot's Profiler, Monitors (draw calls, primitives, VRAM, physics time), and GPU timing before optimizing or adding heavy effects.

---

## 10. Git & GitHub Collaboration

- **Branching:** Keep `main` playable and buildable. Develop on focused branches (`feature/<name>`, `fix/<name>`, `art/<name>`, `map/<name>`) and merge via Pull Requests.
- **Commits:** Write clear, scoped commit messages describing *what* changed and *why*.
- **Git LFS:** Configure `.gitattributes` with Git LFS before committing binary assets:
  - 3D/Art: `*.glb`, `*.blend`, `*.fbx`, `*.psd`, `*.exr`, `*.hdr`, `*.tga`, `*.png`, `*.jpg`
  - Audio: `*.wav`, `*.ogg`, `*.mp3`
- **Godot Files in Git:**
  - **Commit:** `project.godot`, `*.tscn`, `*.tres`, `*.gd`, `*.gdshader`, `*.import` sidecar files (preserve import settings across contributors).
  - **Ignore:** `.godot/` (local cache), build/export directories, OS/IDE temp files, Blender backup files (`*.blend1`, `*.blend2`).
- **`.gitignore` Safety:** Inspect existing `.gitignore` before making any edits; never overwrite it blindly.
- **Scene Conflict Avoidance:** Never have two contributors edit the same `.tscn` or `.tres` file simultaneously. Decompose maps and complex scenes into modular sub-scenes and document ownership in PRs/issues.
- **Consistent Naming:** Follow shared folder, material, and asset naming conventions across all branches.

---

## 11. Mandatory AI Agent Behavior

Every AI coding agent working on AETHERION **must** follow these rules without exception:

1. **Read `AGENTS.md` first** before planning or modifying any file.
2. **Inspect the current project structure** before proposing or making edits.
3. **Understand existing implementations** before modifying or replacing them.
4. **Preserve the photorealistic visual direction** (Section 2) across all shaders, lighting, environments, and asset integrations.
5. **Prioritize realistic PBR material quality** over simplistic, flat, or cartoon-like results.
6. **Build modular, reusable scenes and components** rather than monolithic scenes or copy-pasted scripts.
7. **Avoid unnecessary dependencies and addons.**
8. **Never install plugins/addons without first explaining their exact purpose, maintenance risk, and why native Godot 4 features are insufficient.**
9. **Verify compatibility** of all GDScript APIs, nodes, resources, shaders, and paths against the project's actual Godot 4.x version.
10. **Test relevant scenes and scripts** after implementing changes whenever the environment allows.
11. **Report all created and modified files** clearly at the end of the task.
12. **Explicitly disclose anything incomplete, stubbed, or unverified** — never hide gaps.
13. **Never claim something works or compiles without verifying it.** If runtime/Godot execution is unavailable in the environment, state that explicitly.
14. **Prefer small, controlled, reviewable changes** over large unverified rewrites.

### Scope & Conflict Handling
- **Architecture Conflicts:** If a request conflicts with established architecture, state the conflict clearly and propose the least disruptive path before rewriting existing systems.
- **Strict Scope:** Never auto-generate unrelated assets, maps, or systems outside the requested task. Finish the assigned feature cleanly before expanding.

---

## 12. Development Priorities & Roadmap

Execute phases in order. **Do not expand to additional world regions before Verdant Vale and the core playable loop are stable.**

| Phase | Name | Scope & Deliverables | Exit Criteria |
|---|---|---|---|
| **Phase 1** | **Foundation** | Initialize `project.godot` (Forward+, Vulkan), Git + Git LFS + `.gitignore`, folder structure, rendering baseline, GLB import preset, basic player `CharacterBody3D` + third-person `SpringArm3D` camera in a test gym. | Project opens cleanly in Godot 4 with zero errors; player moves and camera orbits smoothly. |
| **Phase 2** | **Asset Library** | Warrior model + rig, greatsword, basic enemy model + rig, realistic trees, rocks, ruins kit, core PBR environment materials (stone, bark, foliage, soil, metal). | All assets imported via GLB with verified scale, collisions, LODs, and realistic PBR materials. |
| **Phase 3** | **First Sample Map (Verdant Vale)** | Modular Verdant Vale terrain, vegetation (`MultiMeshInstance3D`), ruins/bridges, lighting & atmospheric fog, combat clearing, boss arena layout. | Map runs near 60 FPS @ 1080p on baseline hardware with clear landmarks and visual parity to Section 2. |
| **Phase 4** | **Playable Prototype** | Full movement/sprint/dodge, camera + lock-on, light/heavy attacks, combo system, hitboxes/hurtboxes, enemy AI state machine, health/stamina/damage/stagger/death. | End-to-end playable combat loop in Verdant Vale from spawn to defeating enemies. |
| **Phase 5** | **Vertical Slice** | Environmental storytelling pass, HUD + pause/main/settings menus, combat & ambient SFX, mini-boss encounter, lighting/VFX/feel polish. | Self-contained, polished playable slice representing final game quality bar. |
| **Phase 6** | **World Expansion** | Elarion Kingdom (hub, NPCs, blacksmith, quests, save/load), Frostfall Peaks, Solstice Desert, Aether Sanctum. | Regions interconnected via async transitions with full progression loop. |

---

## 13. Agent Decision-Making Principles

When resolving technical or design tradeoffs, apply this priority hierarchy:

1. **Visual Quality** — grounded photorealism, material fidelity, atmospheric depth.
2. **Gameplay Quality** — responsive controls, readable combat, fair hitboxes and AI.
3. **Maintainability** — modular scenes, typed GDScript, clean separation of concerns.
4. **Performance** — disciplined 1080p/60 FPS budget on RTX 4060 / 16 GB RAM.
5. **Scalability** — region modularity and `Resource`-driven content ready for 5 regions.
6. **Development Simplicity** — prefer boring, native Godot 4 solutions over over-engineered abstractions.

### Decision Guardrails
- **Functionality Floor:** Never break or sacrifice core gameplay functionality for an optional visual flourish.
- **Autonomy:** Make reasonable minor technical decisions (naming, local helper structure, sensible export defaults) without repeatedly asking for confirmation.
- **Architecture Records:** For substantial architectural decisions (e.g., GI strategy, terrain solution, save schema, combat state framework), document the choice and rationale in `documentation/technical/`.
