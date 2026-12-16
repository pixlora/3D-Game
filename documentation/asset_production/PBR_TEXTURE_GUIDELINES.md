# AETHERION — PBR Texture & Material Guidelines

> **Engine Baseline:** Godot `4.7.2.stable` (Forward+, Vulkan, `AgX` tonemapping)
> **Locked Texture Import Defaults (`project.godot`):** `compress/mode = 2` (VRAM Compressed / BPTC), `compress/high_quality = true`, `mipmaps/generate = true`, `process/size_limit = 2048`.

---

## 1. Core PBR Philosophy

AETHERION uses the **Metallic / Roughness PBR workflow** native to glTF 2.0 and Godot 4's `StandardMaterial3D`. Photorealism comes from **physically calibrated albedo values, rich normal micro-detail, and natural roughness variation** — never from oversaturated colors or uniform glossy surfaces.

---

## 2. Texture Map Specifications

### 2.1 Base Color (Albedo)
- **Color Space:** sRGB (8-bit PNG or TGA source).
- **Lighting Rule:** Must be **100% de-lit** — zero baked directional shadows, zero specular highlights, and only minimal micro-cavity darkening (macro AO belongs in the AO channel, not painted black into Albedo).
- **Physical Luminance Calibration (under `AgX`):**
  - **Dielectrics (stone, wood, cloth, dirt, foliage, skin):** Keep sRGB reflectance between **50–230** (`#323232` to `#E6E6E6`). Pure black (`#000000`) and pure white (`#FFFFFF`) break PBR energy conservation and clip under `AgX` tonemapping.
  - **Metals (iron, steel, bronze, gold):** Represent specular reflectance color (`sRGB 170–245` for bright metals; `120–165` for dark forged iron).
  - **Foliage & Grass:** Use muted, natural temperate-forest greens (olive, moss, dried sage, yellow-brown tips). Never neon or oversaturated mobile-game green.

### 2.2 Normal Map
- **Format:** **OpenGL (`+Y` Green channel)** tangent-space normal map. *(If exported from DirectX-default tools like Substance Painter DX preset, invert the Green channel before saving!)*
- **Bit Depth:** Author/bake in 16-bit to avoid banding on smooth armor/metal curves, then export clean 8-bit PNG (Godot BPTC RG compression handles normal precision cleanly when `Normal Map` compression is detected).
- **Content:** Capture macro bevels, stone cracks, forged hammer dents, wood grain, fabric weave, and skin pores. Keep `normal_scale` in Godot between `0.7` and `1.3` (avoid cranking `> 1.8` to compensate for weak bakes).

### 2.3 Roughness Map
- **Color Space:** Linear grayscale (`0.0` = mirror smooth, `1.0` = completely diffuse matte).
- **Importance:** Roughness is the #1 driver of photorealism. **Never use a flat constant roughness scalar on hero or environment materials.** Every material must carry micro-variation (scratches, oils, damp streaks, dust, wear).
- **Calibrated Ranges:**
  - Polished steel edge / wet stone: `0.15–0.32`
  - Forged / weathered iron: `0.30–0.58`
  - Human skin: `0.38–0.58`
  - Worn leather: `0.48–0.80`
  - Aged dry wood: `0.68–0.92`
  - Weathered dry stone / soil: `0.75–0.96`
  - Heavy linen / wool / moss: `0.84–0.98`

### 2.4 Metallic Map
- **Color Space:** Linear grayscale.
- **Binary Rule:** Real-world materials are either **dielectric (`0.0`)** or **conductor (`1.0`)**. Only use intermediate values (`0.1–0.9`) on thin transition bands (dust/grime/rust edges partially covering bare metal).
- **Rust & Oxidation:** Rust, paint chips, grime, and moss sitting on top of metal are **dielectric (`metallic = 0.0`)** with high roughness (`0.75–0.95`).

### 2.5 Ambient Occlusion (AO)
- **Color Space:** Linear grayscale (`1.0` = fully exposed, `0.0` = fully occluded crevice).
- **Usage:** Grounds recessed mortar joints, armor seams, buckles, and bark fissures. In Godot `StandardMaterial3D`, enable `ao_enabled = true` and tune `ao_light_affect` (`0.25–0.50`) so crevices retain realistic shadow depth even in direct sunlight.

### 2.6 ORM Channel Packing (Mandatory for Multi-Map Assets)
Pack linear scalar maps into a single RGB texture (`_orm.png`) to cut VRAM usage and GPU texture lookups by 66%, matching the glTF 2.0 standard directly:
- **Red (`R`):** Ambient Occlusion (`ao_texture_channel = TEXTURE_CHANNEL_RED`)
- **Green (`G`):** Roughness (`roughness_texture_channel = TEXTURE_CHANNEL_GREEN`)
- **Blue (`B`):** Metallic (`metallic_texture_channel = TEXTURE_CHANNEL_BLUE`)

*(In Godot `StandardMaterial3D`, assign the same `_orm.png` to `ao_texture`, `roughness_texture`, and `metallic_texture` with their respective channels selected, and set `roughness = 1.0`, `metallic = 1.0` so the texture drives the exact values.)*

### 2.7 Height / Parallax & Displacement
- **Color Space:** Linear grayscale (`0.5` = neutral mid-height).
- **Usage:** Use selectively for **Height/Parallax Occlusion Mapping (`heightmap_enabled = true`, `heightmap_deep_parallax = true`)** on hero cobbled paths, mossy stone walls, and brick/ruin floors where silhouette depth elevates realism. Keep `heightmap_scale` subtle (`0.02–0.05`) and limit `min/max_layers` (`8–16`) to protect the RTX 4060 frame budget.

### 2.8 Emissive & Alpha / Subsurface Maps
- **Emissive (`_emissive.png`):** sRGB; pure black (`#000000`) everywhere non-emissive. Use restrained `emission_energy_multiplier` (`1.2–3.5`) so `AgX` + `Glow` produces believable embers/crystals without blowing out the frame.
- **Alpha (`_alpha.png` or Albedo Alpha channel):** Used for foliage (`Alpha Scissor = 0.5`) and hair/fur cards (`Alpha Hash`).
- **Subsurface Scattering:** For human skin, enable `subsurf_scatter_enabled` + `subsurf_scatter_skin_mode = true` with a grayscale thickness/SSS mask. For leaves/grass, use `backlight_enabled = true` with a warm green-gold `backlight` tint.

---

## 3. Texture Naming & Folder Conventions

Store authored textures in `assets/textures/<category>/` and shared materials in `materials/`.

```text
assets/textures/
├── characters/<character_name>/
│   ├── t_warrior_body_albedo.png
│   ├── t_warrior_body_normal.png
│   ├── t_warrior_body_orm.png
│   └── t_warrior_head_sss.png
├── weapons/<weapon_name>/
│   ├── t_greatsword_albedo.png
│   ├── t_greatsword_normal.png
│   └── t_greatsword_orm.png
└── environment/<biome_or_kit>/
    ├── t_stone_mossy_albedo.png
    ├── t_stone_mossy_normal.png
    ├── t_stone_mossy_orm.png
    └── t_stone_mossy_height.png
```

**Naming Formula:** `t_<asset_or_surface>_<map>.png` (all lowercase `snake_case`).
Standard map suffixes: `_albedo`, `_normal`, `_orm`, `_height`, `_emissive`, `_alpha`, `_sss`.

---

## 4. Resolution & VRAM Budget Guidelines

| Asset Tier | Target Resolution | Godot Import Notes |
|---|---|---|
| **Main Player Character** | `2048×2048` (Body/Armor), `2048×2048` (Head), `1024×1024` (Hair) | `VRAM Compressed` (BPTC), High Quality |
| **Hero Weapons** | `1024×1024` – `2048×2048` | `VRAM Compressed` (BPTC) |
| **Basic / Elite Enemies** | `2048×2048` (1 packed sheet) | `VRAM Compressed` (BPTC) |
| **Environment Tileables & Trim Sheets** | `1024×1024` (starting) → `2048×2048` for hero stone/bark | `VRAM Compressed` (BPTC), Mipmaps ON, 16x Anisotropic |
| **Foliage Atlases (Leaves, Grass, Ferns)** | `1024×1024` | `VRAM Compressed` (BPTC), `Alpha Scissor` |
| **Small Props (Crates, Torches, Barrels)** | `512×512` – `1024×1024` | Share prop atlases where possible |

- **Hard Cap:** `project.godot` enforces `process/size_limit = 2048`. Do not import `4K` textures unless explicitly approved for a terrain splat/mega-landmark and documented in `documentation/technical/`.

---

## 5. Verdant Vale Core Material Recipes (Phase 2)

| Material (`materials/*.tres`) | Albedo Palette | Roughness Range | Metallic | Special Features |
|---|---|---|---|---|
| **Mossy Stone** (`mat_stone_mossy.tres`) | Cool dark slate-grey `#3E4240` + deep forest moss `#2F4226` | Stone `0.58–0.85`; Moss `0.86–0.96` | `0.0` | Triplanar / world-up `+Y` moss mask shader option; subtle height parallax. |
| **Weathered Stone** (`mat_stone_weathered.tres`) | Warm-cool eroded granite `#56524C`–`#6E6960` | `0.72–0.95` | `0.0` | Upgrade Phase 1 procedural noise to real baked ashlar/granite maps; crevice AO. |
| **Ancient Wood** (`mat_wood_aged.tres`) | Desaturated weathered oak `#4B3E31`–`#635547` | `0.68–0.92` | `0.0` | Deep grain normal, damp darkened base gradient. |
| **Natural Soil** (`mat_soil_forest.tres`) | Rich damp loam `#362D24` with twigs/pebbles `#5A5146` | Dry `0.82–0.96`; Damp `0.48–0.65` | `0.0` | Seamless tileable + macro noise breakup to prevent terrain tiling. |
| **Forest Grass** (`mat_grass_verdant.tres`) | Muted olive-emerald `#3B4D2B` with dry tips `#6E6942` | `0.68–0.88` | `0.0` | `Alpha Scissor = 0.5`, `Backlight` warm olive, `Cull Disabled`, vertex wind. |
| **Tree Bark** (`mat_bark_ancient.tres`) | Dark furrowed oak `#3D352D` + pale lichen `#727568` | `0.82–0.96` | `0.0` | Deep normal + subtle height map; mossy root transition. |
| **Forged Metal** (`mat_iron_forged.tres`) | Dark carbon steel `#787D84` + rust `#5C3824` | Bare `0.25–0.52`; Rust `0.78–0.92` | Bare `0.90–0.96`; Rust `0.0` | Scratches, edge wear, hammered micro-normal. |
| **Worn Leather** (`mat_leather_worn.tres`) | Dark oiled chestnut `#3E2B20` + scuffed creases `#5C4332` | `0.48–0.82` | `0.0` | Fine pebble grain + stitched seam normal detail. |
