# AETHERION — Character, Weapon & Armor Production Standards

> **Engine Baseline:** Godot `4.7.2.stable` (Forward+, Vulkan, Jolt Physics) | Blender `5.3.0` → `.glb`
> **Player Collider Reference (`scenes/player/Player.tscn`):** `CapsuleShape3D` (`radius = 0.35 m`, `height = 1.80 m`, center `y = 0.90 m`), `CameraAnchor` at `y = 1.55 m`.

---

## 1. Visual & Proportion Standards

- **Realistic Human Anatomy:** 7.5–8 head proportions for adult humanoids. Grounded shoulder-to-hip ratios, realistic armor thickness (plate must sit *over* gambeson/mail without impossibly thin limbs or exaggerated cartoon pauldrons).
- **Silhouette Readability:** Characters must read clearly from a 4.2 m third-person camera (`FOV 65°`). Break up silhouettes with layered cloth, asymmetric armor plates, leather straps, scabbards, and weathered capes.
- **Surface Micro-Detail:** Every character requires lived-in realism — forged hammer marks, scratched bevels, frayed hems, dirt gradients near boots, pore/wrinkle detail on exposed skin. Zero smooth plastic or anime shading.

---

## 2. Scale, Orientation & Pivot Rules

| Rule | Specification |
|---|---|
| **World Unit** | `1.0 Blender unit = 1.0 meter = 1.0 Godot unit` |
| **Origin / Pivot** | `(0.0, 0.0, 0.0)` centered directly between the feet on the ground plane (`y = 0.0`) |
| **Forward Axis** | Character faces `-Z` in Godot (`+Y` in Blender prior to glTF `+Y Up` export, verified in Godot as facing `-Z`) |
| **Protagonist Height** | `1.80 m` (tolerance `±0.03 m` to match `Player.tscn` capsule) |
| **Basic Enemy Height** | `1.70–1.90 m` |
| **Elite Enemy Height** | `2.25–2.50 m` (imposing scale readable in combat) |
| **Mini-Boss / Boss Height** | `3.50–4.50 m` |
| **Weapon Pivot** | Grip center at `(0, 0, 0)`; blade extends along `+Y`, primary cutting edge faces `-Z` |
| **Transforms** | All meshes and armatures must have Location `(0,0,0)`, Rotation `(0,0,0)`, Scale `(1,1,1)` applied (`Ctrl+A`) before export |

---

## 3. Polygon & Material Budgets (RTX 4060 / 1080p @ 60 FPS)

| Asset Class | LOD0 Triangle Budget | LOD1 (~50%) | LOD2 (~20–25%) | Max Material Slots | Texture Budget |
|---|---|---|---|---|---|
| **Main Player Warrior** | `45,000–65,000` | `22,000–32,000` | `10,000–14,000` | `4–5` | `2K` Body/Armor, `2K` Head, `1K` Hair/Extras |
| **Major NPC** | `20,000–35,000` | `10,000–16,000` | `4,000–7,000` | `3–4` | `2K` Body, `1K` Head |
| **Basic Enemy** | `22,000–32,000` | `11,000–15,000` | `4,500–6,500` | `2–3` | `2K` single packed sheet (or `1K` swarm) |
| **Elite Enemy** | `35,000–48,000` | `17,000–24,000` | `7,000–10,000` | `3` | `2K` Body + `1K` Cloak/Weapon |
| **Boss Character** | `60,000–90,000` | `30,000–45,000` | `12,000–18,000` | `4–5` | `2K` × 2–3 material sets |
| **Hero Weapon** | `3,000–7,500` | `1,500–3,500` | `600–1,200` | `1–2` | `1K–2K` |
| **Modular Armor Piece** | `3,500–16,000` | `1,800–8,000` | `700–3,000` | `1–2` | `1K–2K` |

---

## 4. Topology & Deformation Rules

- **Clean Quads in Deformation Zones:** Shoulders, elbows, wrists, hips, knees, ankles, neck, and spine must use clean concentric quad edge loops (minimum 3 loops per hinge joint) to prevent collapsing or pinching during combat animations.
- **Rigid Plate Separation:** Rigid metal pauldrons, breastplates, and greaves must be weighted predominantly to a single bone (or minimal soft blend at straps) so steel never stretches like rubber.
- **Weight Limit:** Maximum **4 bone influences per vertex** (standard glTF/Godot skinning limit). Normalize all weights and remove zero-weight vertex groups before export.
- **Backfaces & Thickness:** Visible armor edges, collars, and torn capes must have real modeled thickness or beveled rims; avoid paper-thin single-sided planes except for hair/fur cards.
- **Hair & Fur:** Author using layered alpha-tested cards (`Alpha Hash` or `Alpha Scissor`) with directional flow maps/normal maps and vertex-colored root darkening. Never use solid clay-like cartoon hair blobs.

---

## 5. Rigging & Socket Standards (`Skeleton3D`)

### 5.1 Humanoid Bone Hierarchy
All humanoid characters (Player, NPCs, Humanoid Enemies) must follow a clean, consistent bone hierarchy compatible with Godot 4's `SkeletonProfileHumanoid` retargeting:
- `Root` (at `(0,0,0)` on floor — required for optional root-motion extraction)
- `Hips` → `Spine` → `Chest` → `UpperChest` → `Neck` → `Head`
- Left/Right Arms: `Shoulder.{L,R}` → `UpperArm.{L,R}` → `LowerArm.{L,R}` → `Hand.{L,R}` (+ finger chains for Player/Hero NPCs; simplified 2-bone mitten/thumb acceptable for basic enemies)
- Left/Right Legs: `UpperLeg.{L,R}` → `LowerLeg.{L,R}` → `Foot.{L,R}` → `Toes.{L,R}`
- **Secondary Motion Bones:** Dedicated chains for capes (`Cape_01..04`), tabards (`Tabard_F_01..03`), and hanging scabbards/tassels.

### 5.2 Equipment & Combat Attachment Sockets
Include explicit leaf bones (or empty markers parented to bones) for Godot `BoneAttachment3D`:
- `socket_weapon_r` (child of `Hand.R`) — primary melee weapon grip
- `socket_weapon_l` (child of `Hand.L`) — shield, dual blade, or offhand
- `socket_back_weapon` (child of `UpperChest`) — sheathed greatsword/staff
- `socket_head` (child of `Head`) — modular helmets/crowns

---

## 6. Animation Standards

- **Frame Rate:** Author at **30 FPS** or **60 FPS** (60 FPS preferred for crisp melee hitstop/cancel frames).
- **Pose & Neutral Bind:** Export character meshes in a relaxed **A-Pose** (arms angled ~35–45° downward, slight natural bend at elbows and knees, palms facing inward/downward) to minimize shoulder armor distortion.
- **Root Motion vs. In-Place:**
  - **Locomotion (Idle, Walk, Run, Sprint, Fall):** In-place (driven by `CharacterBody3D` velocity in `player_controller.gd`).
  - **Combat Attacks & Dodges:** Author with clear forward-step impulse on `Root` bone *or* cleanly documented in-place motion; coordinate with Gemini AGY before switching root-motion policy per character.
- **Combat Readability (Action RPG Timing):**
  - Every attack clip must have three distinct phases: **Anticipation (wind-up)** → **Active Strike (fast arc)** → **Recovery (follow-through)**.
  - Document exact frame numbers for: `hitbox_on`, `hitbox_off`, `combo_cancel_start`, `dodge_cancel_start`, `vfx_trail_on`, `footstep_l/r`, and `sfx_whoosh` so AGY can wire Godot `AnimationPlayer` call-method tracks accurately.
- **Animation Export:** Export animations either embedded in the character `.glb` or as separate animation-only `.glb` libraries (`assets/animations/<character>/`) imported as Godot `AnimationLibrary` resources.

---

## 7. Character Material & Shading Checklist

- **Skin:** Enable `Subsurface Scattering` (`subsurf_scatter_enabled = true`, `subsurf_scatter_skin_mode = true`, strength `0.15–0.30`) on exposed human faces/hands. Roughness `0.38–0.58` (lower on nose/forehead, higher on cheeks/neck).
- **Armor Metal:** Bare steel `metallic = 0.88–0.96`, `roughness = 0.25–0.50`; rust/dirt/oil masks drop `metallic` to `0.0` and raise `roughness` to `0.70–0.90`.
- **Cloth & Leather:** `metallic = 0.0`; cloth `roughness = 0.80–0.95`; worn leather `roughness = 0.45–0.78`.
- **Eyes:** Separate cornea/sclera material with realistic low roughness (`0.05–0.12`) for natural catchlights.
- **Validation:** Every character must be inspected in `scenes/maps/test_gym/TestGym.tscn` alongside the lookdev calibration spheres (`mat_lookdev_dark/neutral/metal`) under `AgX` tonemapping before marking `READY FOR REVIEW`.
