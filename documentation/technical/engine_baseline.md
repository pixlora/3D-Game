# AETHERION — Technical Engine Baseline (Phase 1)

## 1. Engine & Toolchain Pinning

| Component | Locked Version / Configuration |
|---|---|
| **Engine** | Godot Engine `4.7.2.stable.official.ed1daf0bf` |
| **Project Features** | `PackedStringArray("4.7", "Forward Plus")` |
| **Renderer** | Forward+ (`rendering/renderer/rendering_method="forward_plus"`) |
| **Graphics Driver (Windows)** | Vulkan (`rendering/rendering_device/driver.windows="vulkan"`, `fallback_to_opengl3=false`) |
| **3D Physics Engine** | Jolt Physics (`physics/3d/physics_engine="Jolt Physics"`, `common/physics_interpolation=true`) |
| **3D Authoring** | Blender `5.3.0` -> glTF 2.0 binary (`.glb`) |
| **Version Control** | Git + Git LFS (`.gitattributes` tracks binary art/3D/audio formats) |

## 2. Rendering & Visual Baseline

- **Tonemapping:** `AgX` (`tonemap_mode = 4`) at `1.0` exposure inside `TestGymLighting.tscn`.
- **Shadows:** `DirectionalLight3D` with `PSSM 4 Splits` (`directional_shadow_mode = 2`), split blending enabled, 4096 shadow atlas size, soft shadow filter quality `3`.
- **Ambient & Depth:** `PhysicalSkyMaterial` sky ambient/reflections, `SSAO` quality `2`, subtle exponential depth fog + `VolumetricFog` (`128` volume grid), and `ReflectionProbe` box projection.
- **Anti-Aliasing & Filters:** 2x MSAA (`msaa_3d = 1`), FXAA screen-space AA (`1`), debanding enabled, 16x anisotropic texture filtering (`4`).

## 3. Physics Layers (`[layer_names]`)

| Layer Bit | Name | Purpose |
|---|---|---|
| Layer 1 (`1`) | `World` | Static terrain, floors, walls, architecture, pillars |
| Layer 2 (`2`) | `Player` | Player `CharacterBody3D` |
| Layer 3 (`4`) | `Enemy` | Enemy bodies (reserved for Phase 4+) |
| Layer 4 (`8`) | `Hitbox` | Attack hit volumes (reserved for Phase 4+) |
| Layer 5 (`16`) | `Hurtbox` | Damage receiver volumes (reserved for Phase 4+) |
| Layer 6 (`32`) | `Interactable` | Pickups, doors, NPCs (reserved for Phase 5+) |
| Layer 7 (`64`) | `CameraOccluder` | Geometry blocking camera `SpringArm3D` (walls/pillars) |

## 4. Audio Bus Layout (`default_bus_layout.tres`)

- `Master` -> receives `Music`, `SFX`, `Ambience`, `Voice`.

## 5. Import & Naming Conventions

- **GLB Scene Defaults (`[importer_defaults] scene`):** `gltf/naming_version=2`, `meshes/generate_lods=true`, `meshes/create_shadow_meshes=true`, `meshes/light_baking=2` (Static Lightmaps), `meshes/lightmap_texel_size=0.2`, `materials/extract=0` (materials overridden cleanly with shared `.tres` in `materials/`).
- **Texture Defaults (`[importer_defaults] texture`):** `compress/mode=2` (VRAM Compressed / BPTC), `compress/high_quality=true`, `mipmaps/generate=true`, `process/size_limit=2048`.
- **Naming:**
  - Folders: lowercase `snake_case`
  - GDScript files: `snake_case.gd` with `PascalCase` `class_name`
  - Scenes: `PascalCase.tscn`
  - Resources & Materials: `snake_case.tres`
