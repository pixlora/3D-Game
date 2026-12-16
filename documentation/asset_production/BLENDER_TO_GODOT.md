# AETHERION — Blender 5.3 to Godot 4.7 Asset Pipeline

> **Locked Toolchain:** Blender `5.3.0` → glTF 2.0 Binary (`.glb`) → Godot `4.7.2.stable` (Forward+, Vulkan, Jolt Physics).
> **Locked `project.godot` Importer Defaults:**
> - `scene`: `gltf/naming_version = 2`, `materials/extract = 0`, `meshes/create_shadow_meshes = true`, `meshes/generate_lods = true`, `meshes/light_baking = 2` (Static Lightmaps), `meshes/lightmap_texel_size = 0.2`, `nodes/import_as_skeleton_bones = false`.
> - `texture`: `compress/mode = 2` (VRAM Compressed / BPTC), `compress/high_quality = true`, `mipmaps/generate = true`, `process/size_limit = 2048`.

---

## 1. Pre-Export Preparation in Blender

Complete every item below before exporting any `.glb`:

### 1.1 Scene Units & Scale
- Set Blender Scene Properties → Units → **Metric**, Unit Scale **`1.0`**.
- Verify real-world dimensions in the N-panel (`Item → Dimensions`):
  - Main Warrior: `~1.80 m` tall.
  - Doorways / Gates: `>= 4.0 m` wide × `>= 4.5 m` tall.
  - Modular Walls: `4.0 m` wide × `3.5 m` tall.
- Select all export objects → `Ctrl+A` → **Apply Rotation & Scale** (so Scale is `(1.0, 1.0, 1.0)` and Rotation is `(0°, 0°, 0°)`).

### 1.2 Origin, Pivot & Orientation
- **Forward Direction:** Author characters, enemies, and directional props facing Blender **`-Y`** (or `+Y` depending on export axis; verify in Godot that the front of the character faces **`-Z`**, matching `assets/characters/player_proxy/player_proxy.glb`).
- **Pivot Placement:**
  - Characters / Trees / Pillars / Rocks / Standing Props: `(0, 0, 0)` at bottom-center on ground plane.
  - Modular Architecture: `(0, 0, 0)` at bottom-left-front snap corner.
  - Weapons: `(0, 0, 0)` at primary hand grip center (blade along `+Y`, cutting edge along `-Z`).

### 1.3 Mesh Cleanup & UVs
- Delete unused vertex groups, stray cameras, preview lights, and hidden reference empties.
- Check face orientation (`Overlays → Face Orientation`): all exterior surfaces must be **blue** (outward normals). Recalculate (`Shift+N`) any flipped red faces.
- Apply non-armature modifiers (`Mirror`, `Bevel`, `WeightedNormal`, `Array`) before export. **Do NOT apply** the `Armature` modifier on skeletal meshes.
- Verify **UVMap (UV0)** exists, has zero stretched/collapsed islands, and maintains target texel density.
- Verify shading: Smooth shading with Weighted Normals / marked sharp edges where appropriate. Zero flat-shaded organic/curved meshes.

### 1.4 Collision & Occluder Meshes (Environment Assets)
If authoring custom simplified collision or occlusion inside Blender, parent them to the visual mesh or root empty with Godot 4 suffixes:
- `<MeshName>-colonly` — Static trimesh collider (visuals hidden).
- `<MeshName>-convcolonly` — Static convex hull collider (preferred for rocks, ruins, statues).
- `<MeshName>-occ` — Simple low-poly box/hull for Godot `OccluderInstance3D`.

---

## 2. Material Configuration for Godot's `materials/extract = 0` Workflow

Because `project.godot` locks `materials/extract = 0`, AETHERION uses **shared `.tres` materials in `materials/`** rather than extracting duplicate materials per `.glb`.

1. Name material slots in Blender cleanly and predictably (e.g., `MatIronForged`, `MatStoneWeathered`, `MatStoneMossy`, `MatWoodAged`, `MatLeatherWorn`, `MatWarriorBody`).
2. Assign minimal Principled BSDF nodes in Blender so lookdev previews match roughly, **without** packing bloated 4K uncompressed textures inside `.glb` files when shared textures already exist in `assets/textures/`.
3. For **unique hero assets** (Main Warrior, Bosses, Hero Weapons, Broken Statues):
   - Export PBR texture maps (`_albedo.png`, `_normal.png`, `_orm.png`) into `assets/textures/<category>/<asset>/`.
   - Create a dedicated `materials/mat_<asset>.tres` `StandardMaterial3D` referencing those textures and apply it via `surface_material_override` (or Godot Advanced Import Scene material remapping).
4. For **shared environment kits** (Walls, Pillars, Rocks, Bridges, Crates):
   - Remap material slots directly to existing `materials/mat_*.tres` resources inside Godot's `.glb` Advanced Import dialog (so every instance shares one material & draw-call state).

---

## 3. Blender glTF 2.0 (`.glb`) Export Settings

File → Export → **glTF 2.0 (.glb/.gltf)**:

| Setting Group | Setting | Value |
|---|---|---|
| **Format** | Format | `glTF Binary (.glb)` |
| **Include** | Limit to | `Selected Objects` (select only export collection/armature + mesh) |
| **Include** | Custom Properties | Off (unless custom metadata required) |
| **Transform** | `+Y Up` | **Checked** |
| **Data → Mesh** | Apply Modifiers | **Checked** *(static meshes only; Uncheck or keep Armature unapplied on rigged meshes)* |
| **Data → Mesh** | UVs / Normals / Tangents | **All Checked** (Tangents required for accurate Godot normal maps!) |
| **Data → Mesh** | Vertex Colors | **Checked** for foliage (wind weights) & vertex-blend architecture; Off otherwise |
| **Data → Material** | Materials | `Export` (or `Placeholder` when remapping entirely to shared `.tres` in Godot) |
| **Data → Armature** | Export Deformation Bones Only | **Checked** (except keep `socket_*` attachment bones!) |
| **Data → Animation** | Animation | **Checked** for skeletal/animated exports; **Unchecked** for static props/architecture |
| **Data → Animation** | Bake / Sampling Rate | `30` or `60` FPS; `Optimize Animation Size` Checked |

---

## 4. File Placement & Git LFS Handling

- Save exported `.glb` files into the exact target directory:
  - `assets/characters/<name>/<name>.glb`
  - `assets/weapons/<name>/<name>.glb`
  - `assets/environment/<biome_or_kit>/<name>.glb`
  - `assets/animations/<character>/<name>_anims.glb`
- Keep source `.blend` files out of runtime `scenes/` — if committed for team backup, place under a dedicated `source_art/` folder or track via Git LFS (`.gitattributes` already tracks `*.glb`, `*.blend`, `*.png`, `*.exr`, `*.hdr`, `*.tga`, `*.jpg`).
- **Commit `.glb.import` sidecar files** generated by Godot so all contributors and Gemini AGY receive identical import settings.
- **Never commit** `.godot/` cache files or Blender backup files (`*.blend1`, `*.blend2`).
- Record every new asset (original or third-party) in `documentation/asset_list/licenses.md`.

---

## 5. Godot 4.7 Import Validation Checklist

Before marking any asset `READY FOR REVIEW` in `ASSET_CATALOG.md`, open the project in Godot `4.7.2` and verify:

1. **Zero Import Errors:** Output console shows zero mesh, skeleton, or texture import warnings/errors.
2. **Scale & Orientation Check:** Instance the `.glb` in `scenes/maps/test_gym/TestGym.tscn` next to `Player.tscn` (`1.80 m`) and `stone_pillar.glb` (`4.20 m`). Verify height, proportions, pivot at `y = 0`, and `-Z` forward facing.
3. **Material & Lookdev Check:** Inspect under `TestGymLighting.tscn` (`AgX` tonemapping + `PhysicalSkyMaterial` + `DirectionalLight3D`) next to the lookdev calibration spheres (`mat_lookdev_dark/neutral/metal`).
   - Confirm no inverted normal maps (cracks indent inward, rivets pop outward).
   - Confirm ORM channels are mapped correctly (`R=AO`, `G=Roughness`, `B=Metallic`) and roughness is not glossy/plastic.
   - Confirm textures imported as `VRAM Compressed` (BPTC) with mipmaps and size `<= 2048`.
4. **LOD & Shadow Mesh Check:** Inspect the imported mesh in Godot's Mesh preview — verify LODs generated cleanly without broken silhouettes and shadow meshes exist.
5. **Collision & Physics Layer Check:** For environment assets, confirm simplified collision shapes exist and are assigned to Layer 1 (`World`) and Layer 7 (`CameraOccluder`) where appropriate.
6. **Skeleton & Animation Check (Rigged Assets):** Verify `Skeleton3D` bone names match `CHARACTER_STANDARDS.md`, attachment sockets (`socket_weapon_r`, etc.) exist, and animations play cleanly with zero mesh tearing or root drift.
