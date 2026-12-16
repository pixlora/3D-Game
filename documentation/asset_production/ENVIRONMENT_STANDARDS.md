# AETHERION — Environment, Architecture & Prop Production Standards

> **Engine Baseline:** Godot `4.7.2.stable` (Forward+, Vulkan, Jolt Physics) | Blender `5.3.0` → `.glb`
> **Target Performance:** 1080p @ 60 FPS on RTX 4060 (8 GB VRAM) / 16 GB RAM.

---

## 1. Environment Art Direction

AETHERION's environments must feel **physical, weathered, overgrown, and monumental** (*Black Myth: Wukong*, *Elden Ring*, *Final Fantasy XVI*).

- **Macro → Meso → Micro Composition:**
  - **Macro:** Clear regional silhouettes and tall navigation landmarks (ancient trees, ruined spires, arched bridges, mountain peaks).
  - **Meso:** Modular architecture, cliff clusters, terrain elevation changes, water features, and combat-arena framing.
  - **Micro:** Moss seams, fallen leaves, root tendrils, chipped masonry, pebbles, grass tufts, and damp roughness puddles.
- **Anti-Tiling Mandate:** No large terrain, wall, cliff, or road may show obvious repeating texture grids. Combine world-space triplanar detail normals, macro albedo variation noise, decals, moss-mask vertex blending, and prop breakup.

---

## 2. Modular Grid, Scale & Texel Density

### 2.1 Architectural Snap Grid
All modular architectural kits (walls, floors, pillars, bridges, gates, castle pieces) must adhere to a strict metric grid so level artists can assemble scenes cleanly in Godot:
- **Horizontal Grid:** `2.0 m` and `4.0 m` increments (e.g., wall segments `4.0 m` wide, bridge deck `4.0 m` walkable width, gate openings `>= 4.0 m` wide × `4.5 m` tall for third-person camera clearance).
- **Vertical Grid:** `3.5 m` or `4.0 m` story height; step risers `0.18–0.22 m` (compatible with smooth `CharacterBody3D` traversal).
- **Pivot Placement:**
  - Walls & modular architecture: bottom-left-front corner `(0, 0, 0)` aligned to grid.
  - Pillars, statues, trees, rocks, standing props: bottom-center `(0, 0, 0)` sitting flush on ground (with `0.10–0.25 m` root/base skirt extending below `y = 0` on organic trees/rocks to prevent floating on sloped terrain).
  - Wall sconces/torches: mounting bracket backplate at `(0, 0, 0)`.

### 2.2 Texel Density Targets
Maintain consistent pixel density across neighboring assets so sharp props never sit next to blurry walls:
- **Hero Architecture / Landmarks / Close-Up Props:** `5.12–10.24 px/cm` (`512–1024 px/m`).
- **Standard Modular Walls / Bridges / Rocks:** `5.12 px/cm` (`512 px/m`, i.e., `1024×1024` tiles every `2.0 m`, or `2048×2048` every `4.0 m`).
- **Distant Cliffs / Mountains:** `1.28–2.56 px/cm` with layered triplanar detail normal.

---

## 3. Polygon, LOD & Instancing Budgets

| Asset Category | LOD0 Tris | LOD1 (~45%) | LOD2 (~20%) | Instancing / Visibility Strategy |
|---|---|---|---|---|
| **Large Ancient Tree** | `12,000–22,000` | `5,000–8,000` | `1,500–2,500` | Unique hero `.tscn`; `visibility_range_end = 180–250 m` |
| **Small / Mid Tree** | `4,500–9,000` | `1,800–3,500` | `600–1,000` | Reusable `.tscn` or `MultiMesh`; `visibility_range_end = 120–160 m` |
| **Bush / Fern** | `400–1,500` | `150–400` | — | `MultiMeshInstance3D`; `visibility_range_end = 45–65 m` |
| **Grass Clump** | `60–180` | `24–60` | — | `MultiMeshInstance3D`; `visibility_range_end = 30–45 m`; shadows OFF on distant batches |
| **Boulder / Rock** | `1,200–4,500` | `500–1,500` | `150–400` | Reusable `.tscn` + `MultiMesh` for small stones |
| **Modular Wall / Pillar** | `2,500–6,000` | `1,200–2,500` | `500–1,000` | Reusable `.tscn` with shared trim/tileable `.tres` |
| **Hero Landmark (Bridge / Statue / Gate)** | `8,000–20,000` | `4,000–9,000` | `1,500–3,500` | Unique `.tscn`; `visibility_range_end = 250+ m` |
| **Small Prop (Crate / Torch / Barrel)** | `500–2,800` | `250–1,000` | — | Reusable `.tscn`; `visibility_range_end = 40–60 m` |

- **Automatic vs. Authored LODs:** `project.godot` enables `meshes/generate_lods = true` for general hard-surface/rock meshes. Foliage canopies and complex hero landmarks should have clean silhouette-preserving topology (or custom authored LOD meshes) so automatic decimation does not thin out leaf cards prematurely.

---

## 4. Foliage & Vegetation Standards

- **No Flat Cross-Planes:** Author grass tufts, ferns, and tree branch clusters with gently curved, multi-angled leaf cards so they catch directional sunlight and backlight naturally from any camera angle.
- **Shading & Normals:**
  - Transfer/blend vertex normals outward (spherical normal transfer for tree canopies; upward-blended normals for grass bases) to eliminate harsh dark card seams.
  - Use **`Alpha Scissor`** (`alpha_scissor_threshold = 0.5`) or **`Alpha Hash`** — never `Alpha Blend` — to avoid depth-sorting glitches and massive overdraw.
  - Enable **`Backlight`** (warm olive-yellow tint `0.35–0.55`) on foliage materials so sunlight glows realistically through leaves.
- **Wind Vertex Color Convention:** Paint vertex colors on all vegetation meshes for Godot wind shaders:
  - `R` channel: Primary trunk/branch sway weight (`0.0` at roots → `1.0` at canopy tips).
  - `G` channel: Fine leaf-edge flutter amplitude.
  - `B` channel: Per-branch/clump random phase offset.

---

## 5. Collision & Physics Rules (Jolt Physics)

Physics layers locked in `project.godot` (`documentation/technical/engine_baseline.md`):
- **Layer 1 (`World`):** All solid walkable terrain, architecture, rocks, tree trunks, bridges, and rigid props.
- **Layer 7 (`CameraOccluder`):** Walls, pillars, large boulders, bridges, gates, and thick tree trunks that should pull `SpringArm3D` inward so the camera never clips inside solid geometry.
- **No Collision:** Grass clumps, ferns, small bushes, small pebbles, hanging vines, and decorative decals.

### Collision Geometry Rules
- **Primitives First:** Use `BoxShape3D`, `CylinderShape3D`, or `CapsuleShape3D` for crates, barrels, walls, pillars, and tree trunks.
- **Convex Hulls:** Use simplified `ConvexPolygonShape3D` (<= 64–128 verts) for boulders, broken statues, and irregular ruins.
- **Trimesh (`ConcavePolygonShape3D`):** Strictly reserved for static terrain and simplified bridge/stair collision proxies — never use raw 20K-tri visual meshes as physics colliders.
- **Blender Collision Suffixes:** When exporting dedicated simplified collision geometry inside a `.glb`, use Godot 4's native suffixes:
  - `-colonly`: Static trimesh collision only (mesh hidden).
  - `-convcolonly`: Static convex hull collision only (mesh hidden).
  - `-occ`: Baked occlusion mesh for `OccluderInstance3D` (use simple low-poly interior boxes inside solid walls/cliffs).

---

## 6. Lighting, Lightmaps & Occlusion Preparation

- **UV2 for Static Lightmaps:** `project.godot` sets `meshes/light_baking = 2` (`Static Lightmaps`, `lightmap_texel_size = 0.2`). Ensure all static architecture meshes have clean, non-overlapping UVs (or let Godot unwrap UV2 cleanly on import) without zero-area degenerate faces.
- **Material Reuse:** Environment assets must reference shared `.tres` materials in `materials/` (e.g., `mat_stone_weathered.tres`, `mat_stone_mossy.tres`, `mat_wood_aged.tres`) rather than creating duplicate embedded materials per `.glb`.
- **Map Sub-Scene Modularity:** Never place hundreds of raw `.glb` meshes directly into one giant map `.tscn`. Group every region into modular sub-scenes (`terrain/`, `vegetation/`, `architecture/`, `props/`, `enemies/`, `lighting/`, `boss_arena/`).
