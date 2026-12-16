# AETHERION — Master 3D Asset Catalog

> **Visual Mandate:** Photorealistic, high-fidelity dark/high fantasy 3D graphics (*Black Myth: Wukong*, *Final Fantasy XVI*, *Elden Ring* quality bar). Zero cartoon, stylized, low-poly, flat-shaded, or plastic aesthetics.
> **Toolchain Baseline:** Blender `5.3.0` → `.glb` (glTF 2.0) → Godot `4.7.2.stable` (Forward+, Vulkan, Jolt Physics).

---

## 1. Repository Audit Snapshot (Live Phase 2 Working Tree)

- **Git Synchronization:** Local workspace is linked to `https://github.com/pixlora/3D-Game.git` on `main` (HEAD `7e3c472`) with active uncommitted Phase 2 work landed by Gemini AGY.
- **Verified Phase 1 Stand-Ins on Disk:**
  - `assets/characters/player_proxy/player_proxy.glb` (`1.81 m`), `assets/environment/test_gym/stone_pillar.glb` (`4.20 m`), `materials/mat_lookdev_{dark,neutral,metal}.tres`, and procedural Phase 1 materials `materials/mat_{stone_weathered,cobble_ground,iron_forged,leather_worn,cloth_linen,wood_aged}.tres`.
- **Verified Phase 2 Deliverables Landed by Gemini AGY (Uncommitted Working Tree):**
  - **Characters & Weapons:** `assets/characters/hero_warrior/hero_warrior.glb` (`1.84 m`, 24 bones, `WeaponSocket.R`, 6 clips, wired into `Player.tscn` + `player_animator.gd`), `assets/characters/corrupted_warrior/corrupted_warrior.glb` (`1.99 m`, 24 bones, 4 clips, `CorruptedWarrior.tscn`), `assets/weapons/greatsword/greatsword.glb` (`1.49 m`, `Greatsword.tscn`).
  - **Verdant Vale Environment (Initial Pass):** `ancient_tree_a/b.glb`, `mossy_boulder_a/b.glb`, `ruin_wall_segment.glb`, `ruin_archway.glb`, `ruin_broken_pillar.glb` (+ `.tscn` wrappers in `assets/environment/verdant_vale/` and showcase `scenes/maps/test_gym/AssetShowcase.tscn`).
  - **1K Procedural PBR Texture Sets & Materials:** `assets/textures/{bark_ancient,foliage_oak,rock_mossy,soil_forest,stone_ruins,metal_steel_worn}/*.png` (Albedo + OpenGL Normal + ORM) + `materials/mat_env_{bark_ancient,foliage_oak,rock_mossy,soil_forest,stone_ruins}.tres` and `materials/mat_metal_steel_worn.tres`.
- **Still Missing from Verdant Vale Priority Collection (`PLANNED`):** Optional high-res `45K–65K` sculpt & `2K` Skin-SSS bake polish pass on Hero/Boss characters (all P0 functional assets, shaders, weapons, props, vegetation, ruins, statues, bridge, gatehouse, elite enemy, and torch VFX are now `INTEGRATED`).
- **Observed Conventions & Discrepancies to Reconcile (Do Not Overwrite AGY's Files):**
  - AGY uses `WeaponSocket.R` bone naming, `assets/textures/<surface>/<surface>_{albedo,normal,orm}.png`, `materials/mat_env_<surface>.tres`, and places environment `.tscn` wrappers alongside `.glb`s in `assets/environment/verdant_vale/`. Documented here so future assets stay consistent.
  - `*.unwrap_cache` files are generated alongside every `.glb`; confirm whether `.gitignore` should exclude `*.unwrap_cache`.
  - Phase 2's initial Blender/procedural models and 1K maps are functional vertical-slice foundations; hero assets (`hero_warrior`, `corrupted_warrior`, `greatsword`, landmarks) will still benefit from high-res sculpt/bake polish passes to hit the full *Black Myth: Wukong* / *Elden Ring* photorealism bar.

---

## 2. Status & Priority Legend

| Status | Meaning |
|---|---|
| `PLANNED` | Specified in catalog; production not yet verified on `main`. |
| `IN PROGRESS` | Active modeling, texturing, rigging, or animation underway. |
| `READY FOR REVIEW` | Exported `.glb` + PBR maps delivered; awaiting visual/technical QA in `TestGym.tscn`. |
| `COMPLETED` | Passed QA (scale, pivot, PBR, LODs, collision, licenses logged); ready for Godot gameplay integration. |
| `INTEGRATED` | Wired into active Godot `.tscn` scenes and verified in-engine by Gemini AGY. |

- **P0 (Verdant Vale Critical Path):** Required for Phase 2 Asset Library & Phase 3/4 Verdant Vale playable prototype.
- **P1 (Vertical Slice / Elarion Hub):** Required for Phase 5 Vertical Slice & Phase 6 Elarion Hub.
- **P2 (World Expansion):** Required for Phase 6 regional expansions (Frostfall Peaks, Solstice Desert, Aether Sanctum).

---

## A. Player Characters

### `CHR-PLR-001` — Main Warrior (Protagonist)
- **Category:** Player Character
- **Description:** Grounded, battle-worn human warrior protagonist (male/default build, `1.80 m` height) wearing layered forged steel plate over padded gambeson, weathered leather straps, and torn linen surcoat. Replaces `player_proxy.glb`.
- **Visual Style:** Photorealistic medieval dark fantasy; gritty worn metal, realistic skin pores, stitched fabric, asymmetric battle scars.
- **Modeling Requirements:** `45,000–65,000` tris (LOD0); clean quad deformation loops at joints; `1.80 m` height matching `Player.tscn` capsule (`radius 0.35`, `height 1.80`); feet at `(0,0,0)`; facing `-Z`; separate modular head/body/armor material slots (max 4–5 slots).
- **Texture Requirements:** Albedo (sRGB), OpenGL Normal, ORM (`R=AO, G=Roughness, B=Metallic`), Skin SSS mask.
- **Material Requirements:** `StandardMaterial3D` with `SSS` (Skin mode) on face/hands; anisotropic/scratched steel (`metallic 0.85–0.95`, `roughness 0.25–0.55`); matte woven cloth (`roughness 0.80–0.95`); creased leather (`roughness 0.45–0.75`).
- **Recommended Resolution:** `2048×2048` (Body/Armor), `2048×2048` (Head/Skin), `1024×1024` (Hair cards/Accessories).
- **Rigging Requirements:** Godot `SkeletonProfileHumanoid`-compatible `Skeleton3D` (~65–85 bones) + `weapon_r`, `weapon_l`, `back_weapon` `BoneAttachment3D` sockets + subtle cloth/cape chain bones.
- **Animation Requirements:** Idle, Walk, Run, Sprint, Jump/Fall/Land, 4-way Dodge Roll, Light Attack 1–3, Heavy Attack 1–2, Skill Cast, Hit React (Light/Heavy), Stagger, Death.
- **Export Format:** `.glb` (mesh + skeleton + embedded or separate `.glb` animation library).
- **Godot Integration Requirements:** Replace `PlayerProxy` under `Player.tscn/VisualRoot`; wire `AnimationTree` (`StateMachine` + blend spaces); attach weapon sockets; no mesh collision (uses `CharacterBody3D` capsule).
- **Priority:** `P0`
- **Production Status:** `INTEGRATED` *(Sculpted warrior mesh from `charAssets/char.glb` rigged & integrated as `assets/characters/hero_warrior/hero_warrior.glb` [1.82 m, 46 bones incl. 19 flexible cloth bones `Cape_L/C/R_01..04`, `Tabard_01..03`, `Skirt_L/R_01..02`, sockets `WeaponSocket.R/L`, `BackWeaponSocket`, `HeadSocket`, 14 combat/locomotion clips + `RESET`, 5 PBR material slots with SSS skin & 2-sided woven cloak] + real-time `HeroClothController` (`SpringBoneSimulator3D` + 6 body collision capsules) in `Player.tscn`)*

---

## B. NPC Characters

### `CHR-NPC-001` — Elarion Blacksmith
- **Category:** NPC Character
- **Description:** Muscular, soot-stained master smith in heavy leather apron, rolled linen sleeves, iron bracers, and scarred forearms.
- **Visual Style:** Photorealistic grounded medieval craftsperson; ash, sweat sheen, burnished leather.
- **Modeling Requirements:** `25,000–35,000` tris (LOD0); `1.82 m` height; feet at `(0,0,0)`; facing `-Z`.
- **Texture Requirements:** Albedo, Normal, ORM, Skin SSS mask.
- **Material Requirements:** `StandardMaterial3D` (skin SSS, scorched leather, linen, forged iron tools).
- **Recommended Resolution:** `2048×2048` (Body/Apron), `1024×1024` (Head).
- **Rigging Requirements:** Humanoid `Skeleton3D` + right-hand hammer socket.
- **Animation Requirements:** Forge Hammering Loop, Idle, Talk/Gesture, Inspect Weapon.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Reusable NPC `.tscn` with `Interactable` (Layer 6) trigger area and `AnimationPlayer`.
- **Priority:** `P1`
- **Production Status:** `PLANNED`

### `CHR-NPC-002` — Elarion Merchant
- **Category:** NPC Character
- **Description:** Weathered traveling trader in layered wool cloak, embroidered vest, belt pouches, and leather boots.
- **Visual Style:** Photorealistic medieval merchant; textured wool, tarnished brass clasps, travel dust.
- **Modeling Requirements:** `20,000–30,000` tris (LOD0); `1.75 m`; feet at `(0,0,0)`; facing `-Z`.
- **Texture Requirements:** Albedo, Normal, ORM.
- **Material Requirements:** `StandardMaterial3D` (heavy wool, linen, worn brass, leather).
- **Recommended Resolution:** `1024×1024`–`2048×2048`.
- **Rigging Requirements:** Humanoid `Skeleton3D`.
- **Animation Requirements:** Idle, Beckon, Talk Loop, Trade Hand-off.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** NPC `.tscn` with Layer 6 `Interactable` collider.
- **Priority:** `P1`
- **Production Status:** `PLANNED`

### `CHR-NPC-003` — Elarion Quest Giver / Knight Captain
- **Category:** NPC Character
- **Description:** Veteran royal captain in ornate yet dented surcoat and half-plate, carrying rolled parchment/sword at hip.
- **Visual Style:** Photorealistic high-fantasy nobility under siege; muted heraldry, weathered steel.
- **Modeling Requirements:** `25,000–35,000` tris (LOD0); `1.83 m`; feet at `(0,0,0)`; facing `-Z`.
- **Texture Requirements:** Albedo, Normal, ORM.
- **Material Requirements:** `StandardMaterial3D` (plate steel, dyed wool cloak, leather).
- **Recommended Resolution:** `2048×2048` (Body), `1024×1024` (Head).
- **Rigging Requirements:** Humanoid `Skeleton3D`.
- **Animation Requirements:** Idle, Salute, Point/Briefing Talk Loop.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** NPC `.tscn` with Layer 6 `Interactable` collider.
- **Priority:** `P1`
- **Production Status:** `PLANNED`

---

## C. Enemy Characters

### `CHR-ENM-001` — Basic Forest Enemy (Corrupted Vale Stalker / Hollowed Footman)
- **Category:** Enemy Character
- **Description:** Hunched, corrupted forest warrior (`1.85 m` upright, `1.65 m` hunched) clad in rusted iron fragments, rotted gambeson, and creeping moss/bark growths fused into armor seams. Wields a notched iron blade/hatchet.
- **Visual Style:** Photorealistic dark fantasy; corroded steel, damp moss, desiccated sinew/skin, frayed cloth.
- **Modeling Requirements:** `22,000–32,000` tris (LOD0); clean joint loops; `y=0` feet; facing `-Z`; max 2–3 material slots for instanced crowd efficiency.
- **Texture Requirements:** Albedo, Normal, ORM.
- **Material Requirements:** `StandardMaterial3D` (rusted iron `metallic 0.6–0.85` masked by `0.0` rust, matte moss/bark, damp cloth).
- **Recommended Resolution:** `2048×2048` (single packed character sheet preferred; `1024×1024` acceptable for distant swarm variants).
- **Rigging Requirements:** Humanoid `Skeleton3D` + right-hand weapon socket (`weapon_r`).
- **Animation Requirements:** Idle, Patrol Walk, Aggressive Chase Run, Light Slash, Lunging Strike, Take Damage, Stagger, Death.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** `CharacterBody3D` on Layer 3 (`Enemy`), `Hurtbox` (Layer 5), weapon `Hitbox` (Layer 4), `NavigationAgent3D`, `AnimationTree`.
- **Priority:** `P0`
- **Production Status:** `INTEGRATED` *(Upgraded `corrupted_warrior.glb` [30 bones, 8 clips] + `scenes/enemies/CorruptedWarrior.tscn` with Layer 5 Hurtbox + `NavigationAgent3D`; optional high-res sculpt polish `PLANNED`)*

### `CHR-ENM-002` — Elite Forest Enemy (Bramble-Bound Warden)
- **Category:** Enemy Character
- **Description:** Towering corrupted sentinel (`2.35 m` tall) in heavy ancient fluted plate overgrown with gnarled roots, lichen, and glowing faint amber-green sap veins; wields a heavy halberd or war-axe.
- **Visual Style:** Photorealistic monumental dark fantasy (*Elden Ring* knight silhouette); imposing mass, pitted iron, twisted wood-root tendrils.
- **Modeling Requirements:** `35,000–48,000` tris (LOD0); `2.35 m` height; feet at `(0,0,0)`; facing `-Z`; 3 material slots (armor/metal, organic roots/bark, cloth/emissive).
- **Texture Requirements:** Albedo, Normal, ORM, subtle Emissive mask (sap veins).
- **Material Requirements:** `StandardMaterial3D` (heavy oxidized steel, wet bark/roots, tattered cape, restrained emissive `energy 1.2–1.8`).
- **Recommended Resolution:** `2048×2048` (Armor/Body), `1024×1024` (Weapon/Cloak).
- **Rigging Requirements:** Heavy humanoid `Skeleton3D` + `weapon_r` / `weapon_l` sockets + cloak bones.
- **Animation Requirements:** Idle, Heavy Patrol, Charge, Overhead Cleave, Wide Sweep, Shield/Shoulder Bash, Stagger, Poise Break, Death.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** `CharacterBody3D` Layer 3 (`Enemy`), capsule `radius 0.55`, `height 2.35`, `Hitbox`/`Hurtbox` synced to animation call tracks.
- **Priority:** `P0`
- **Production Status:** `INTEGRATED` *(`assets/characters/enemy_bramble_warden/enemy_bramble_warden.glb` [2.54 m, 30 bones, 7 clips] + `scenes/enemies/BrambleWarden.tscn` landed and verified in `AssetShowcase.tscn`)*

### `CHR-ENM-003` — Dire Forest Wolf
- **Category:** Enemy Character
- **Description:** Gaunt, scarred woodland predator (`1.05 m` shoulder height) with matted dark fur, exposed ribs/scars, and pale eyes.
- **Visual Style:** Photorealistic wildlife with dark-fantasy corruption hints; layered fur cards over sculpted musculature.
- **Modeling Requirements:** `18,000–28,000` tris including fur shells/cards; feet at `(0,0,0)`; facing `-Z`.
- **Texture Requirements:** Albedo, Normal, ORM, Alpha (fur cards).
- **Material Requirements:** `StandardMaterial3D` (`Alpha Hash` or `Alpha Scissor` for fur cards, wet nose/claws specular breakup).
- **Recommended Resolution:** `2048×2048` (Body), `1024×1024` (Fur cards).
- **Rigging Requirements:** Quadruped `Skeleton3D` (spine, jaw, tail, 4 limbs) + jaw `Hitbox` socket.
- **Animation Requirements:** Idle, Stalk, Run, Pounce, Bite, Snarl/Howl, Hit React, Death.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** `CharacterBody3D` Layer 3 (`Enemy`), oriented capsule/box collider.
- **Priority:** `P1`
- **Production Status:** `PLANNED`

### `CHR-ENM-004` — Frostfall Warrior & Ice Creature Pack
- **Category:** Enemy Character
- **Description:** Frost-encrusted draugr-like warriors and glacial beasts for Frostfall Peaks.
- **Visual Style:** Photorealistic rime ice, frostbitten iron, subsurface glacial crystal.
- **Modeling Requirements:** `25,000–40,000` tris (LOD0).
- **Texture Requirements:** Albedo, Normal, ORM, SSS/Roughness ice mask.
- **Material Requirements:** `StandardMaterial3D` with crisp ice specular + frosted metal.
- **Recommended Resolution:** `2048×2048`.
- **Rigging Requirements:** Humanoid / creature `Skeleton3D`.
- **Animation Requirements:** Standard melee combat + frost slam/breath telegraphs.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Layer 3 `Enemy` scenes.
- **Priority:** `P2`
- **Production Status:** `PLANNED`

### `CHR-ENM-005` — Solstice Ancient Guardian
- **Category:** Enemy Character
- **Description:** Weathered sandstone-and-bronze automaton guarding desert temples.
- **Visual Style:** Photorealistic eroded stone joints, verdigris bronze inlays, sand-blasted engravings.
- **Modeling Requirements:** `25,000–38,000` tris (LOD0).
- **Texture Requirements:** Albedo, Normal, ORM, Emissive (rune seams).
- **Material Requirements:** `StandardMaterial3D` (sandstone + tarnished bronze).
- **Recommended Resolution:** `2048×2048`.
- **Rigging Requirements:** Rigid-segment `Skeleton3D`.
- **Animation Requirements:** Dormant Wake, Slow March, Cleave, Spin Slam, Shatter Death.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Layer 3 `Enemy` scene.
- **Priority:** `P2`
- **Production Status:** `PLANNED`

---

## D. Boss Characters

### `CHR-BOS-001` — Verdant Vale Mini-Boss (Elder Root-Stag / Sylvan Colossus)
- **Category:** Boss Character
- **Description:** Massive `4.2 m` corrupted forest guardian composed of petrified ancient oak, mossy monolith plates, and glowing emerald-gold heartwood core.
- **Visual Style:** Photorealistic towering dark-fantasy boss (*Black Myth: Wukong* / *Elden Ring* scale); deep bark fissures, hanging moss cards, stone-like horn/antler crown.
- **Modeling Requirements:** `60,000–85,000` tris (LOD0); `4.2 m` height; feet at `(0,0,0)`; facing `-Z`; max 4 material slots.
- **Texture Requirements:** Albedo, Normal, ORM, Emissive (core cracks), Alpha (hanging moss).
- **Material Requirements:** `StandardMaterial3D` (aged bark, mossy stone, subtle glowing sap core).
- **Recommended Resolution:** `2048×2048` × 2–3 UDIM/material sets.
- **Rigging Requirements:** Full bespoke `Skeleton3D` with multi-limb/antler/root chains and attack sockets.
- **Animation Requirements:** Arena Intro Roar, Heavy Slam, Sweeping Arc, Root Eruption Cast, Phase 2 Enrage Transition, Stagger/Kneel, Death Collapse.
- **Export Format:** `.glb`
- **Priority:** `P1` *(Phase 5 Vertical Slice)*
- **Production Status:** `PLANNED (Temporary BrambleWarden 1.25x stand-in active at BossArena/BossStandIn_BrambleWarden; bespoke GLB pending)`

### `CHR-BOS-002` — Aether Sanctum Final Boss (Sovereign of the Aether)
- **Category:** Boss Character
- **Description:** `3.8 m` towering arcane sovereign in blackened obsidian-steel plate, tattered royal mantle, and floating fractured aether crystals.
- **Visual Style:** Photorealistic regal dark fantasy; intricate chased steel, silk/velvet decay, crystalline refraction/emission.
- **Modeling Requirements:** `70,000–95,000` tris (LOD0).
- **Texture Requirements:** Albedo, Normal, ORM, Emissive.
- **Material Requirements:** `StandardMaterial3D` + custom crystal shader for floating shards.
- **Recommended Resolution:** `2048×2048` × 3 material sets.
- **Rigging Requirements:** Humanoid + floating crystal bone rig + cape physics/bones.
- **Animation Requirements:** Multi-phase melee + aerial/arcane cast suite.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Endgame arena boss scene.
- **Priority:** `P2`
- **Production Status:** `PLANNED`

---

## E. Weapons

### `WPN-SWD-001` — Forged Greatsword (Primary Hero Weapon)
- **Category:** Weapon
- **Description:** Realistic `1.55 m` two-handed medieval fantasy greatsword with fullered dark steel blade, battle-notched edges, engraved blackened iron crossguard, leather-wrapped grip, and heavy wheel/faceted pommel.
- **Visual Style:** Photorealistic forged steel (*Final Fantasy XVI* / *Elden Ring*); hammer marks, directional grind lines, oil-darkened fuller, worn leather grip.
- **Modeling Requirements:** `4,000–7,500` tris (LOD0); `1.55 m` total length; pivot at primary hand grip center; blade extending along `-Z` or `+Y` consistently per `CHARACTER_STANDARDS.md` (locked: blade tip along `+Y`, cutting edge along `-Z` to align cleanly with hand `BoneAttachment3D`).
- **Texture Requirements:** Albedo, Normal, ORM.
- **Material Requirements:** `StandardMaterial3D` (forged steel `metallic 0.92`, `roughness 0.22–0.52`; wrapped leather `metallic 0.0`, `roughness 0.55–0.80`).
- **Recommended Resolution:** `2048×2048` (or `2048×1024` matching blade aspect).
- **Rigging Requirements:** None (static mesh attached to `BoneAttachment3D`).
- **Animation Requirements:** None (driven by character rig + VFX blade trail markers `TrailStart`/`TrailEnd`).
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Weapon `.tscn` with `HitboxComponent` (`Area3D`, Layer 4), `TrailStart`/`TrailEnd` `Marker3D`s, and `WeaponData` `.tres` resource in `resources/weapons/`.
- **Priority:** `P0`
- **Production Status:** `INTEGRATED` *(Upgraded gothic greatsword `assets/weapons/greatsword/greatsword.glb` [1.525 m, fluted teardrop pommel, ribbed leather grip, swept gothic crossguard, spiked ricasso parrying lugs & central fuller blade] + `scenes/combat/Greatsword.tscn` with `TrailStart`/`TrailEnd` + Layer 4 `HitboxArea` + `resources/weapons/greatsword_forged.tres`)*

### `WPN-SWD-002` — Knight's Longsword
- **Category:** Weapon
- **Description:** Balanced `1.12 m` arming/bastard longsword with tapered diamond-section steel blade, weathered cruciform guard, stitched cord-over-leather grip, and scent-stopper pommel.
- **Visual Style:** Photorealistic historical-grounded fantasy; subtle tempering tint, edge nicks, hand-oil darkening on grip.
- **Modeling Requirements:** `3,000–5,500` tris (LOD0); `1.12 m` total length; grip origin `(0,0,0)`.
- **Texture Requirements:** Albedo, Normal, ORM.
- **Material Requirements:** `StandardMaterial3D` (high-carbon steel + worn leather).
- **Recommended Resolution:** `1024×1024`–`2048×2048`.
- **Rigging Requirements:** None.
- **Animation Requirements:** None (character-driven + trail markers).
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Weapon `.tscn` + `HitboxComponent` + `WeaponData` `.tres`.
- **Priority:** `P0`
- **Production Status:** `INTEGRATED` *(`assets/weapons/longsword/longsword_knight.glb` [1.12 m] + `scenes/combat/Longsword.tscn` + `resources/weapons/longsword_knight.tres` landed)*

### `WPN-DAG-001` — Twin Curved Dual Blades
- **Category:** Weapon
- **Description:** Paired `0.70 m` forged dark-steel curved blades with bone/leather hilts.
- **Visual Style:** Photorealistic Damascus-etched steel, blood-groove wear.
- **Modeling Requirements:** `2,500–4,000` tris per blade (LOD0).
- **Texture Requirements:** Albedo, Normal, ORM.
- **Material Requirements:** `StandardMaterial3D`.
- **Recommended Resolution:** `1024×1024`.
- **Rigging Requirements:** None (dual hand sockets).
- **Animation Requirements:** Dual-wield combo set (Phase 6).
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Left/Right weapon `.tscn` + `WeaponData` `.tres`.
- **Priority:** `P2`
- **Production Status:** `PLANNED`

### `WPN-STF-001` — Aether Runestaff
- **Category:** Weapon
- **Description:** `1.85 m` gnarled ironwood staff bound in blackened bronze bands cradling a raw faceted crystal.
- **Visual Style:** Photorealistic weathered wood, oxidized bronze, internal crystal glow.
- **Modeling Requirements:** `4,500–7,000` tris (LOD0).
- **Texture Requirements:** Albedo, Normal, ORM, Emissive.
- **Material Requirements:** `StandardMaterial3D` + emissive crystal material.
- **Recommended Resolution:** `1024×1024`–`2048×2048`.
- **Rigging Requirements:** None (`MuzzleMarker` at crystal head).
- **Animation Requirements:** Staff casting suite.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Weapon `.tscn` with projectile spawn `Marker3D`.
- **Priority:** `P2`
- **Production Status:** `PLANNED`

### `WPN-SHD-001` — Heater / Kite Ironbound Shield
- **Category:** Weapon / Offhand
- **Description:** `0.95 m` oak-plank shield bound in riveted iron rim with dented steel boss and rear leather arm straps.
- **Visual Style:** Photorealistic battle-scarred wood grain, chipped paint/heraldry, scratched iron rim.
- **Modeling Requirements:** `2,500–4,500` tris (LOD0); pivot at forearm grip center.
- **Texture Requirements:** Albedo, Normal, ORM.
- **Material Requirements:** `StandardMaterial3D`.
- **Recommended Resolution:** `1024×1024`.
- **Rigging Requirements:** None (`weapon_l` / `shield_l` socket).
- **Animation Requirements:** Guard/Parry animations.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Offhand `.tscn` + `WeaponData` / `ArmorData` `.tres`.
- **Priority:** `P1`
- **Production Status:** `PLANNED`

---

## F. Armor and Equipment

### `ARM-SET-001` — Vanguard Iron Armor Set (Helmet, Chest, Gloves, Boots)
- **Category:** Armor and Equipment
- **Description:** Modular realistic steel-and-leather armor pieces matching the Main Warrior's proportions (sallet/visored helm, articulated cuirass + pauldrons, riveted gauntlets, greaves/sabatons).
- **Visual Style:** Photorealistic forged plate with edge wear, scratches, oil stains, leather buckles, linen under-layers.
- **Modeling Requirements:** Helmet `3,500–5,500` tris; Chest `12,000–16,000` tris; Gloves `4,000–6,000` tris; Boots `5,000–7,000` tris; weighted cleanly to `CHR-PLR-001` skeleton.
- **Texture Requirements:** Albedo, Normal, ORM.
- **Material Requirements:** `StandardMaterial3D` sharing `MAT-MTL-001` / `MAT-LTH-001` conventions or dedicated baked `2048×2048` set.
- **Recommended Resolution:** `2048×2048` (Chest/Full set) or `1024×1024` per piece.
- **Rigging Requirements:** Skinned to `CHR-PLR-001` `Skeleton3D`.
- **Animation Requirements:** Inherits player skeleton animations.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Modular skinned mesh attachment + `ArmorData` `.tres` in `resources/items/`.
- **Priority:** `P1` *(Base warrior look ships integrated in `CHR-PLR-001`; swappable pieces in Phase 5/6)*
- **Production Status:** `PLANNED`

### `ARM-ACC-001` — Rings, Amulets & Cloaks Pack
- **Category:** Armor and Equipment
- **Description:** Equipable weathered cloak and inventory icons/models for talismans and rings.
- **Visual Style:** Photorealistic tarnished silver/gold, worn wool, leather clasps.
- **Modeling Requirements:** Cloak `2,500–4,500` tris; icons rendered from high-res models.
- **Texture Requirements:** Albedo, Normal, ORM.
- **Material Requirements:** `StandardMaterial3D`.
- **Recommended Resolution:** `1024×1024` (Cloak), `256×256` (UI icons).
- **Rigging Requirements:** Cloak skinned to player cape bone chain.
- **Animation Requirements:** Driven by cape bones / subtle wind shader.
- **Export Format:** `.glb` + `.png` (UI icons).
- **Godot Integration Requirements:** `ItemData` `.tres` resources.
- **Priority:** `P2`
- **Production Status:** `PLANNED`

---

## G. Environment (Verdant Vale Priority + World)

### `ENV-TRE-001` — Large Ancient Forest Trees (3 Variants)
- **Category:** Environment
- **Description:** Monumental `14–22 m` ancient oaks/elms with buttress roots, gnarled mossy trunks, heavy boughs, and dense multi-layered leaf card canopies.
- **Visual Style:** Photorealistic old-growth forest (*Black Myth: Wukong*); deeply fissured bark, moss creeping up north-facing roots, dappled translucent foliage.
- **Modeling Requirements:** `12,000–22,000` tris (LOD0), `5,000–8,000` (LOD1), `1,500–2,500` (LOD2), optional billboard/impostor (LOD3); origin at root base `(0,0,0)`; vertex color channels painted for wind sway (`R=branch sway, G=leaf flutter, B=phase`).
- **Texture Requirements:** Tileable Bark (Albedo, Normal, ORM) + Leaf Atlas (Albedo, Normal, ORM, Alpha, Translucency/Backlight).
- **Material Requirements:** Trunk uses `MAT-BRK-001` (+ moss blend); canopy uses `StandardMaterial3D` or custom wind `ShaderMaterial` with `Alpha Scissor` (`0.5`), `Backlight`, `Cull Disabled`.
- **Recommended Resolution:** `1024×1024`–`2048×2048` (Bark tileable), `1024×1024` (Leaf atlas).
- **Rigging Requirements:** None (vertex-shader wind only).
- **Animation Requirements:** Shader wind sway.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Reusable `.tscn` per variant; simple trunk `CapsuleShape3D`/`CylinderShape3D` collider on Layer 1 (`World`) + Layer 7 (`CameraOccluder`); `visibility_range` configured.
- **Priority:** `P0`
- **Production Status:** `INTEGRATED` *(`ancient_tree_a/b/c.glb` + `.tscn` with wind vertex colors + `foliage_wind.gdshader` landed)*

### `ENV-TRE-002` — Small / Mid Forest Trees & Saplings (3 Variants)
- **Category:** Environment
- **Description:** `5–10 m` slender birch, young oak, and mossy woodland trees filling mid-story forest canopy and sightline framing.
- **Visual Style:** Photorealistic natural growth; curved trunks, sparse lower twigs, realistic leaf clusters.
- **Modeling Requirements:** `4,500–9,000` tris (LOD0), `1,800–3,500` (LOD1), `600–1,000` (LOD2); base origin `(0,0,0)`; wind vertex colors.
- **Texture Requirements:** Shared Bark + Leaf Atlas textures.
- **Material Requirements:** Shared `MAT-BRK-001` and shared foliage material (minimize draw calls).
- **Recommended Resolution:** `1024×1024` (shared).
- **Rigging Requirements:** None.
- **Animation Requirements:** Shader wind sway.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Reusable `.tscn` with trunk cylinder collider (Layer 1).
- **Priority:** `P0`
- **Production Status:** `INTEGRATED` *(`small_tree_a/b/c.glb` + `.tscn` with wind vertex colors landed)*

### `ENV-FOL-001` — Forest Bushes, Ferns & Undergrowth Kit (4 Variants)
- **Category:** Environment
- **Description:** Layered woodland ferns, bramble shrubs, and broadleaf forest bushes (`0.6–1.8 m` tall) for ground-level cover and ruin overgrowth.
- **Visual Style:** Photorealistic forest floor undergrowth; varied leaf dryness, damp sheen, natural irregular clumping.
- **Modeling Requirements:** `400–1,500` tris (LOD0), `150–400` (LOD1); non-planar crossed/curved leaf cards; origin at base `(0,0,0)`; wind vertex colors.
- **Texture Requirements:** Shared Undergrowth Foliage Atlas (Albedo, Normal, ORM, Alpha).
- **Material Requirements:** `Alpha Scissor`, `Backlight`, `Cull Disabled`, shared `.tres` material.
- **Recommended Resolution:** `1024×1024` atlas.
- **Rigging Requirements:** None.
- **Animation Requirements:** Shader wind + optional player bend interaction.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** `MultiMeshInstance3D`-ready mesh (no collision for soft foliage).
- **Priority:** `P0`
- **Production Status:** `INTEGRATED` *(`fern_clump_a/b.glb`, `bush_forest_a.glb`, `bush_bramble_b.glb` + `.tscn` with `mat_grass_verdant.tres` landed)*

### `ENV-FOL-002` — Forest Grass & Meadow Clumps (3 Variants)
- **Category:** Environment
- **Description:** Multi-blade wild forest grass, sedge, and mossy meadow tufts (`0.2–0.65 m` tall) designed for dense `MultiMeshInstance3D` scattering.
- **Visual Style:** Photorealistic varied blade widths, yellowing tips, ground-darkened roots for seamless terrain blending.
- **Modeling Requirements:** `60–180` tris per clump (LOD0), `24–60` (LOD1); bent blade cards (never flat X-planes); origin at base `(0,0,0)`; normal transferred upward for soft terrain shading.
- **Texture Requirements:** Shared Grass Atlas (Albedo, Normal, Roughness, Alpha).
- **Material Requirements:** `MAT-GRS-001` (`Alpha Scissor`, `Backlight`, vertex wind, distance fade via `visibility_range`).
- **Recommended Resolution:** `1024×1024` atlas.
- **Rigging Requirements:** None.
- **Animation Requirements:** Vertex-shader wind sway.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** `MultiMeshInstance3D` scatter mesh; zero collision; `cast_shadow = OFF` on distant LODs for 60 FPS budget.
- **Priority:** `P0`
- **Production Status:** `INTEGRATED` *(`grass_clump_a/b/c.glb` + `.tscn` with upward normals, wind vertex colors, and `mat_grass_verdant.tres` landed)*

### `ENV-RCK-001` — Natural Forest Rocks & Boulders Kit (5 Variants)
- **Category:** Environment
- **Description:** Sculpted sedimentary/granite boulders, jagged cliff outcrops, and flat river rocks (`0.8 m` to `6.0 m`), playable from all 360° angles.
- **Visual Style:** Photorealistic fractured stone planes, sharp cleavage ridges, erosion pitting, crevice dirt.
- **Modeling Requirements:** `1,200–4,500` tris (LOD0), `500–1,500` (LOD1), `150–400` (LOD2); closed watertight volume (rotatable/scalable in-engine); origin at bottom-center.
- **Texture Requirements:** Baked Normal + AO per hero rock OR tileable triplanar detail normal + `MAT-STN-002`.
- **Material Requirements:** Shared `MAT-STN-002` (Weathered Stone) with world-space triplanar detail so scaling does not stretch grain.
- **Recommended Resolution:** `1024×1024` (unique bake) or `1024×1024`–`2048×2048` tileable.
- **Rigging Requirements:** None.
- **Animation Requirements:** None.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Reusable `.tscn`; simplified `ConvexPolygonShape3D` collider on Layer 1 (`World`) + Layer 7 (`CameraOccluder` for large boulders).
- **Priority:** `P0`
- **Production Status:** `INTEGRATED` *(`rock_granite_a/b/c.glb` + `.tscn` landed)*

### `ENV-RCK-002` — Mossy Forest Stones & Cliff Slabs (4 Variants)
- **Category:** Environment
- **Description:** Damp, moss-blanketed woodland stones, stepping slabs, and creekside outcrops with thick velvety moss growing on upward-facing surfaces.
- **Visual Style:** Photorealistic damp temperate rainforest rock; dark wet underside, plush matte moss cap, lichen spots.
- **Modeling Requirements:** `1,000–3,500` tris (LOD0); closed 360° mesh; origin at base.
- **Texture Requirements:** Albedo, Normal, ORM (or world-up moss-blend shader combining `MAT-STN-001` + `MAT-STN-002`).
- **Material Requirements:** `MAT-STN-001` (Mossy Stone) with world-space `+Y` normal moss mask so rotated boulders keep moss on top.
- **Recommended Resolution:** `1024×1024`.
- **Rigging Requirements:** None.
- **Animation Requirements:** None.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Reusable `.tscn` + `ConvexPolygonShape3D` (Layer 1).
- **Priority:** `P0`
- **Production Status:** `INTEGRATED` *(`mossy_boulder_a/b/c/d.glb` + `.tscn` wired to `mat_stone_mossy.tres` world-up triplanar moss shader landed)*

### `ENV-CLF-001` — Modular Mossy Forest Cliff & Ravine Wall Kit (3 Variants)
- **Category:** Environment
- **Description:** Stratified wet granite cliff walls and ravine slabs (`8–16 m` tall) used to naturally bound Verdant Vale, frame the Zone 03 waterfall gorge, and enclose the Zone 06 Boss Arena.
- **Visual Style:** Photorealistic layered shale/granite rock strata with heavy top-ledge moss (*Black Myth: Wukong* / *Elden Ring*).
- **Modeling Requirements:** 3 modular interlocking cliff faces (`10k–16k` tris each), solid backfaces optional only if recessed, clean LOD0–LOD2.
- **Texture Requirements:** World-space triplanar rock + moss (`MAT-STN-001`) so scaled/rotated cliffs keep consistent texel density.
- **Material Requirements:** `materials/mat_stone_mossy.tres` (`shaders/stone_moss_triplanar.gdshader`).
- **Recommended Resolution:** `1024×1024`–`2048×2048` tileable.
- **Rigging Requirements:** None.
- **Animation Requirements:** None.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** `.tscn` with simplified `ConcavePolygonShape3D` (Layer 1 + Layer 7) and `OccluderInstance3D` support.
- **Priority:** `P0` *(Phase 3 Verdant Vale)*
- **Production Status:** `PLANNED (Temporary Godot blockout active in VerdantTerrain/PerimeterCliffBlockouts_Temp using triplanar MossyBoulder instances)`

### `ENV-CAV-001` — Hidden Grotto Cave Arch & Interior Rock Tunnel Kit
- **Category:** Environment
- **Description:** Wet granite cave entrance arch and modular interior rock tunnel segments for the Zone 03 Hidden Riverbank Cave behind the waterfall mist.
- **Visual Style:** Damp, dark moss-rimmed granite cavern with dripping mineral streaks.
- **Modeling Requirements:** 1 entrance arch (`6 m` wide × `4.5 m` tall) + 2 curving tunnel segments (`8 m` length) with unobstructed `3.5 m` headroom for the camera `SpringArm3D`.
- **Texture Requirements:** Shared wet granite / mossy stone triplanar textures.
- **Material Requirements:** `MAT-STN-001` with lower roughness (`0.35–0.65`) for damp cave walls.
- **Recommended Resolution:** `1024×1024` tileable.
- **Rigging Requirements:** None.
- **Animation Requirements:** None.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Layer 1 + Layer 7 collision; paired with interior `ReflectionProbe` and `OccluderInstance3D`.
- **Priority:** `P1` *(Phase 3 Verdant Vale)*
- **Production Status:** `PLANNED (Temporary Godot blockout active in StoneBridge/HiddenGrottoBlockout_Temp with >= 2.6m overhead clearance)`

### `ENV-WAT-001` — Verdant Vale River Ribbon Mesh & Waterfall Sheet Kit
- **Category:** Environment
- **Description:** Flowing river surface mesh following the Zone 03 gorge (`Y = -5.5 m`) plus a `14 m` vertical waterfall cascade sheet and plunge-pool foam ring.
- **Visual Style:** Clear, dark-tinted mountain forest water with physically realistic Fresnel reflections, refracted riverbed pebbles, and turbulent whitewater foam.
- **Modeling Requirements:** UV-aligned flow ribbon (`UV.y` along current direction) for river and waterfall curve; `1k–3k` tris.
- **Texture Requirements:** Dual scrolling normal maps + foam noise mask (`1024×1024`).
- **Material Requirements:** `MAT-WAT-001` (`shaders/water_river_pbr.gdshader`).
- **Recommended Resolution:** `1024×1024`.
- **Rigging Requirements:** None.
- **Animation Requirements:** UV-scroll shader animation.
- **Export Format:** `.glb` + `.gdshader`
- **Godot Integration Requirements:** Non-colliding visual mesh; deep water boundary handled via `Area3D` hazard volume.
- **Priority:** `P0` *(Phase 3 Verdant Vale)*
- **Production Status:** `PLANNED (Procedural Godot meshes vv_river_ribbon.res & vv_waterfall_sheet.res active with production MAT-WAT-001 shader; bespoke Blender kit pending)`

---

## H. Architecture

### `ARC-RUN-001` — Ancient Stone Walls Kit (4 Modular Segments)
- **Category:** Architecture
- **Description:** Weathered medieval/ancient fortress wall kit (`4 m × 3.5 m` intact wall, `4 m` breached/ruined wall, `2 m` corner post, `4 m` low parapet) with irregular dressed ashlar stone blocks and moss in mortar joints.
- **Visual Style:** Photorealistic ancient masonry (*Elden Ring* ruins); chipped edges, missing blocks, root intrusion, damp staining.
- **Modeling Requirements:** `2,500–6,000` tris per segment (LOD0); snaps cleanly to `2.0 m` / `4.0 m` grid; pivot at bottom-left corner `(0,0,0)`; UV2 lightmap-ready.
- **Texture Requirements:** Shared trim sheet / tileable stone + edge-wear decals/vertex blend.
- **Material Requirements:** Shared `MAT-STN-001` / `MAT-STN-002`.
- **Recommended Resolution:** `1024×1024`–`2048×2048` (shared trim/tileable).
- **Rigging Requirements:** None.
- **Animation Requirements:** None.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Modular `.tscn` pieces with simple `BoxShape3D` / `ConvexPolygonShape3D` collision on Layer 1 (`World`) + Layer 7 (`CameraOccluder`); `OccluderInstance3D` ready.
- **Priority:** `P0`
- **Production Status:** `INTEGRATED` *(`ruin_wall_segment`, `ruin_wall_intact`, `ruin_wall_corner`, `ruin_wall_parapet` + `.tscn` landed)*

### `ARC-RUN-002` — Ruined Stone Pillars Kit (3 Variants: Intact, Fractured, Fallen)
- **Category:** Architecture
- **Description:** Monumental `4.5–6.0 m` fluted/carved ancient columns (standing intact, snapped mid-shaft, and fallen drum segments) replacing Phase 1 `stone_pillar.glb` in Verdant Vale.
- **Visual Style:** Photorealistic weathered carved limestone/granite; eroded relief carvings, lichen, fractured core stone.
- **Modeling Requirements:** `2,500–5,500` tris (LOD0); base at `(0,0,0)`; consistent `1.0 m` plinth footprint; UV2 ready.
- **Texture Requirements:** Albedo, Normal, ORM (trim sheet or unique `1024×1024`–`2048×2048` hero bake).
- **Material Requirements:** `MAT-STN-001` / `MAT-STN-002`.
- **Recommended Resolution:** `1024×1024`–`2048×2048`.
- **Rigging Requirements:** None.
- **Animation Requirements:** None.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Reusable `.tscn` + cylinder/box collider on Layer 1 + Layer 7.
- **Priority:** `P0`
- **Production Status:** `INTEGRATED` *(`ruin_broken_pillar`, `ruin_pillar_intact`, `ruin_pillar_fallen` + `.tscn` landed)*

### `ARC-RUN-003` — Broken Ancient Statues (2 Variants)
- **Category:** Architecture / Landmark
- **Description:** Weathered `3.5–5.0 m` stone statues of ancient armored guardians/sages — one headless with broken sword, one moss-draped kneeling figure — serving as Verdant Vale navigation landmarks and storytelling pieces.
- **Visual Style:** Photorealistic carved granite/basalt weathered by centuries of rain; chipped drapery folds, deep moss in crevices, bird/water streaks.
- **Modeling Requirements:** `8,000–14,000` tris (LOD0), `3,000–5,000` (LOD1), `1,000–1,800` (LOD2); base plinth at `(0,0,0)`.
- **Texture Requirements:** Unique baked Normal + AO + Albedo + Roughness (ORM) + detail tileable normal.
- **Material Requirements:** `StandardMaterial3D` with mossy crevice blend.
- **Recommended Resolution:** `2048×2048` (hero landmark).
- **Rigging Requirements:** None.
- **Animation Requirements:** None.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Landmark `.tscn` + simplified convex hull collider on Layer 1 + Layer 7.
- **Priority:** `P0`
- **Production Status:** `INTEGRATED` *(`statue_guardian_broken.glb`, `statue_kneeling_mossy.glb` + `.tscn` landed)*

### `ARC-BRG-001` — Medieval Arched Stone Bridge
- **Category:** Architecture
- **Description:** `14 m` span × `4.5 m` wide arched medieval stone bridge with cobbled deck, weathered crenellated/crumbling low parapets, moss-stained arch voussoirs, and iron lantern brackets.
- **Visual Style:** Photorealistic ancient stonework (*Final Fantasy XVI* / *Elden Ring*); water-line algae darkening at piers, worn central cart tracks, broken stones along parapet.
- **Modeling Requirements:** `12,000–20,000` tris (LOD0); `4.0 m` walkable deck width (ample combat/camera clearance); pivot at deck center-start `(0,0,0)`; UV2 lightmap-ready.
- **Texture Requirements:** Shared stone masonry trim sheet + cobblestone deck + mossy stone blend.
- **Material Requirements:** Shared `MAT-STN-001`, `MAT-STN-002`, and cobble deck material.
- **Recommended Resolution:** `1024×1024`–`2048×2048` tileables/trim sheet.
- **Rigging Requirements:** None.
- **Animation Requirements:** None.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** `.tscn` with smooth ramp/box deck collision (`floor_max_angle <= 35°` for `Player.tscn`), parapet collision on Layer 1 (`World`) + Layer 7 (`CameraOccluder`), `NavigationMesh` walkable deck.
- **Priority:** `P0`
- **Production Status:** `INTEGRATED` *(`bridge_stone_arched.glb` + `BridgeStoneArched.tscn` walkable ramp/deck colliders landed)*

### `ARC-GAT-001` — Ancient Ruined Stone Gatehouse / Archway
- **Category:** Architecture / Landmark
- **Description:** Monumental `7.5 m` tall × `6.0 m` wide weathered stone archway with carved lintel, rusted iron portcullis teeth/hinges, flanking buttresses, and creeping roots — marks combat zone and boss arena entrances.
- **Visual Style:** Photorealistic ancient fortress masonry; heavy ironwork, deep shadow relief, moss and weathered runes.
- **Modeling Requirements:** `8,000–14,000` tris (LOD0); `4.0 m` minimum clear opening width, `4.5 m` clear height (camera-safe); origin at threshold center `(0,0,0)`; UV2 ready.
- **Texture Requirements:** Stone trim sheet + rusted iron ORM/Normal.
- **Material Requirements:** Shared `MAT-STN-001`, `MAT-STN-002`, `MAT-MTL-001`.
- **Recommended Resolution:** `1024×1024`–`2048×2048` shared.
- **Rigging Requirements:** Optional separate portcullis mesh node for animated opening/closing.
- **Animation Requirements:** Optional vertical gate raise/drop via `AnimationPlayer`.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** `.tscn` with flanking pillar box colliders (Layer 1 + Layer 7) and optional region-transition `Area3D` trigger.
- **Priority:** `P0`
- **Production Status:** `INTEGRATED` *(`ruin_archway.glb` + `gate_ancient_ruined.glb` + `GateAncientRuined.tscn` landed)*

### `ARC-TMP-001` — Ruined Sylvan Temple Dais, Steps & Fractured Flagstone Slabs
- **Category:** Architecture
- **Description:** Raised circular/rectangular stone dais (`1.5 m` elevation), broad worn stone steps, and cracked mossy flagstone floor tiles for Zone 04 (Ancient Ruins) and Zone 06 (Boss Arena).
- **Visual Style:** Eroded ancient ashlar slabs with root-heaved cracks, beveled worn edges, and moss seams.
- **Modeling Requirements:** `4 m × 4 m` modular flagstone slabs + `6 m` wide step flights; flat/smooth walkable top surface for jitter-free melee combat.
- **Texture Requirements:** Shared `stone_ruins` + mossy seam trim.
- **Material Requirements:** `MAT-STN-002` / `MAT-STN-001`.
- **Recommended Resolution:** `1024×1024`–`2048×2048`.
- **Rigging Requirements:** None.
- **Animation Requirements:** None.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Smooth ramp `BoxShape3D` / `ConvexPolygonShape3D` colliders (Layer 1 + Layer 7).
- **Priority:** `P0` *(Phase 3 Verdant Vale)*
- **Production Status:** `PLANNED (Temporary Godot blockout active as TempleDaisBlockout_Temp in AncientRuins and BossTempleSlabBlockout_Temp with mat_boss_arena_flagstone.tres in BossArena)`

### `ARC-HUB-001` — Elarion Kingdom Modular Castle & Town Kit
- **Category:** Architecture
- **Description:** Half-timber medieval houses, castle curtain walls, towers, marketplaces, cobbled plazas, and stone fountain for Elarion Hub.
- **Visual Style:** Photorealistic lived-in high-fantasy medieval city (*Final Fantasy XVI*).
- **Modeling Requirements:** Modular `4 m` grid kit; strict LODs + `OccluderInstance3D` hulls.
- **Texture Requirements:** Shared plaster, timber, slate roof, ashlar stone trim sheets.
- **Material Requirements:** Reusable `StandardMaterial3D` library.
- **Recommended Resolution:** `1024×1024`–`2048×2048` tileables.
- **Rigging Requirements:** None.
- **Animation Requirements:** None.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Sub-scene kits under `scenes/maps/elarion_kingdom/`.
- **Priority:** `P2`
- **Production Status:** `PLANNED`

---

## I. Props

### `PRP-CNT-001` — Wooden Crates & Barrels Kit (3 Variants)
- **Category:** Prop
- **Description:** Medieval iron-banded oak crates (`0.9 m` cube, `1.2 × 0.7 m` supply chest-crate) and stave barrel (`1.0 m` tall) with rough planks, nails, and weathered wood grain.
- **Visual Style:** Photorealistic utilitarian medieval cargo; splintered edges, rusted iron straps, dirt near base.
- **Modeling Requirements:** `500–1,400` tris per prop (LOD0); base center `(0,0,0)`; watertight underside.
- **Texture Requirements:** Albedo, Normal, ORM (shared prop atlas or `MAT-WOD-001` + `MAT-MTL-001`).
- **Material Requirements:** `StandardMaterial3D` (`MAT-WOD-001` + `MAT-MTL-001`).
- **Recommended Resolution:** `512×512`–`1024×1024`.
- **Rigging Requirements:** None.
- **Animation Requirements:** None (optional breakable swap in Phase 5).
- **Export Format:** `.glb`
- **Godot Integration Requirements:** `.tscn` with simple `BoxShape3D`/`CylinderShape3D` on Layer 1 (`World`).
- **Priority:** `P0`
- **Production Status:** `INTEGRATED` *(`crate_wooden.glb`, `chest_supply.glb`, `barrel_wooden.glb` + `.tscn` in `assets/environment/props/` landed)*

### `PRP-LGT-001` — Medieval Iron Torches & Standing Braziers (2 Variants: Wall Sconce, Standing Brazier)
- **Category:** Prop / Lighting
- **Description:** Hand-forged wrought-iron wall torch (`0.85 m`) and tripod/stone-pedestal standing brazier (`1.45 m`) with charred wood embers and soot-blackened iron basket.
- **Visual Style:** Photorealistic dark-fantasy lighting fixture; hammered iron, ash residue, glowing coals.
- **Modeling Requirements:** `1,200–2,800` tris (LOD0); wall sconce pivot at mounting bracket back, standing brazier pivot at base `(0,0,0)`.
- **Texture Requirements:** Albedo, Normal, ORM, Emissive (ember coals).
- **Material Requirements:** `StandardMaterial3D` (`MAT-MTL-001` + glowing coal emissive).
- **Recommended Resolution:** `1024×1024` (shared atlas for both variants).
- **Rigging Requirements:** None.
- **Animation Requirements:** None (paired with `VFX-FIR-001` flame particles + flickering `OmniLight3D` with distance fade).
- **Export Format:** `.glb`
- **Godot Integration Requirements:** `.tscn` with `OmniLight3D` (shadows OFF by default unless hero light; `distance_fade_enabled = true`), `VFX-FIR-001` child, simple collider.
- **Priority:** `P0`
- **Production Status:** `INTEGRATED` *(`torch_wall.glb`, `brazier_standing.glb` + `.tscn` with `TorchFire.tscn` landed)*

### `PRP-INT-001` — Medieval Lanterns, Tables, Loot Chests & Forge Props
- **Category:** Prop
- **Description:** Hanging iron lanterns, treasure/loot chests (animated lid), blacksmith anvil/weapon racks, and campsite dressing.
- **Visual Style:** Photorealistic weathered wood, hammered iron, brass fittings.
- **Modeling Requirements:** `800–3,000` tris per prop.
- **Texture Requirements:** Albedo, Normal, ORM.
- **Material Requirements:** Shared `StandardMaterial3D` props library.
- **Recommended Resolution:** `512×512`–`1024×1024`.
- **Rigging Requirements:** Separate lid pivot for loot chests.
- **Animation Requirements:** Chest Open animation.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Layer 1 collider + Layer 6 (`Interactable`) for chests.
- **Priority:** `P1`
- **Production Status:** `PLANNED`

### `PRP-CMP-001` — Corrupted Enemy Camp Kit (Barricades, Stakes, Banners, Campfire Pit)
- **Category:** Props
- **Description:** Hostile medieval encampment dressing for Zone 05: lashed timber barricades, sharpened defense stakes, tattered woven banners on iron/wood poles, stone-ringed campfire pit, and a broken supply cart.
- **Visual Style:** Rugged, weathered, charred wood and rusted iron with damp frayed cloth (*Elden Ring* / *Final Fantasy XVI*).
- **Modeling Requirements:** 5 modular prop meshes (`800–3,000` tris each), grounded pivots at `Y = 0`.
- **Texture Requirements:** Reuse `MAT-WOD-001`, `MAT-MTL-001`, `MAT-CLH-001`.
- **Material Requirements:** Shared `.tres` materials; optional subtle vertex wind on banners.
- **Recommended Resolution:** `1024×1024`.
- **Rigging Requirements:** None.
- **Animation Requirements:** Optional shader cloth sway on banners.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** `BoxShape3D` / `ConvexPolygonShape3D` (Layer 1 only on low barricades; Layer 1+7 on tall poles/carts); campfire pairs with `TorchFire.tscn`.
- **Priority:** `P0` *(Phase 3 Verdant Vale)*
- **Production Status:** `PLANNED (Temporary Godot campfire ring & shadow light CampfirePitBlockout_Temp + crates/barrels active in ForestProps)`

### `PRP-LOR-001` — Environmental Storytelling Pack (Shattered Shields, Waystone, Fallen Knight Remains)
- **Category:** Props
- **Description:** Narrative dressing for Verdant Vale: half-buried dented heater shields, broken sword hilts, carved mossy waystone/shrine, and weathered armor remains.
- **Visual Style:** Grounded, oxidized medieval iron and moss-veiled carved stone.
- **Modeling Requirements:** 4 compact props (`500–2,000` tris each).
- **Texture Requirements:** Reuse `MAT-MTL-001`, `MAT-STN-001`, `MAT-LTH-001`.
- **Material Requirements:** Shared `.tres` library.
- **Recommended Resolution:** `512×512`–`1024×1024`.
- **Rigging Requirements:** None.
- **Animation Requirements:** None.
- **Export Format:** `.glb`
- **Godot Integration Requirements:** Decorative or Layer 6 (`Interactable`) for lore waystones.
- **Priority:** `P1` *(Phase 3 Verdant Vale)*
- **Production Status:** `PLANNED (Temporary LoreShieldBlockout_Temp marker active in ForestProps/Zone01_EntranceProps)`

---

## J. Materials and Textures (Core PBR Library)

All Phase 2 core materials live in `materials/` as shared `.tres` resources referencing `assets/textures/<category>/` PNG maps (compressed to VRAM BPTC on import).

| Asset ID | Material Name | Target File | Maps Required | Res | Key Physical Spec | Priority | Status |
|---|---|---|---|---|---|---|---|
| `MAT-STN-001` | **Mossy Stone** | `materials/mat_env_rock_mossy.tres` | Albedo, Normal, ORM, Height | `1024`–`2048` | Damp dark stone (`roughness 0.55–0.85`) + plush matte moss (`roughness 0.85–0.96`, `metallic 0.0`), triplanar/world-up moss option. | `P0` | `INTEGRATED` *(1K `rock_mossy` PBR set + `.tres` landed by AGY)* |
| `MAT-STN-002` | **Weathered Stone** | `materials/mat_env_stone_ruins.tres` / `mat_stone_weathered.tres` | Albedo, Normal, ORM, Height | `1024`–`2048` | Eroded ashlar/granite PBR (`roughness 0.72–0.95`, crevice AO, natural fractures). | `P0` | `INTEGRATED` *(1K `stone_ruins` PBR set + `.tres` landed by AGY)* |
| `MAT-WOD-001` | **Ancient Wood** | `materials/mat_wood_aged.tres` | Albedo, Normal, ORM | `1024`–`2048` | Deeply grained, knotted, weathered oak timber (`roughness 0.68–0.94`, `metallic 0.0`). | `P0` | `INTEGRATED` *(1K `wood_aged` PBR set + upgraded `.tres` landed)* |
| `MAT-TRN-001` | **Natural Forest Soil** | `materials/mat_env_soil_forest.tres` | Albedo, Normal, ORM, Height | `1024`–`2048` | Dark loamy earth, pebbles, fallen twigs/needles (`roughness 0.78–0.96`, damp patches `0.55–0.70`), seamless tileable. | `P0` | `INTEGRATED` *(1K `soil_forest` PBR set + `.tres` landed by AGY)* |
| `MAT-GRS-001` | **Forest Grass (Terrain + Blades)** | `materials/mat_grass_verdant.tres` | Albedo, Normal, ORM, Alpha (blades) | `1024` | Ground cover + foliage shader (`shaders/foliage_wind.gdshader`, `Alpha Scissor`, `Backlight`, muted realistic greens). | `P0` | `INTEGRATED` *(1K `foliage_verdant` atlas + `foliage_wind.gdshader` + `.tres` landed)* |
| `MAT-BRK-001` | **Ancient Tree Bark** | `materials/mat_env_bark_ancient.tres` | Albedo, Normal, ORM, Height | `1024`–`2048` | Deep vertical furrows, lichen flecks, moss in root crevices (`roughness 0.82–0.96`, strong normal relief). | `P0` | `INTEGRATED` *(1K `bark_ancient` & `foliage_oak` PBR sets + `.tres` landed by AGY)* |
| `MAT-MTL-001` | **Forged & Weathered Metal** | `materials/mat_metal_steel_worn.tres` / `mat_iron_forged.tres` | Albedo, Normal, ORM | `1024`–`2048` | Hammered dark iron/steel (`metallic 0.85–0.96` bare, `0.0` in rust/grime pockets; `roughness 0.25–0.65`). | `P0` | `INTEGRATED` *(1K `metal_steel_worn` PBR set + `.tres` landed by AGY)* |
| `MAT-LTH-001` | **Worn Leather** | `materials/mat_leather_worn.tres` | Albedo, Normal, ORM | `1024`–`2048` | Full-grain creased hide with scuffs, oil darkening, pebble pores (`roughness 0.48–0.84`, `metallic 0.0`). | `P0` | `INTEGRATED` *(1K `leather_worn` PBR set + upgraded `.tres` landed)* |
| `MAT-CLH-001` | **Weathered Linen & Wool** | `materials/mat_cloth_linen.tres` | Albedo, Normal, ORM | `1024` | Coarse woven medieval linen/wool microstructure (`roughness 0.82–0.97`, zero plastic gloss). | `P1` | `INTEGRATED` *(1K `cloth_linen` PBR set + upgraded `.tres` landed)* |
| `MAT-WAT-001` | **Forest River Water & Waterfall** | `materials/mat_water_river.tres` / `mat_water_waterfall.tres` | Dual Normal, Foam Mask | `1024` | Scrolling dual-normal PBR water shader (`shaders/water_river_pbr.gdshader` & `water_waterfall_pbr.gdshader`), depth absorption, Fresnel sky/SSR reflections, shoreline foam. | `P0` | `INTEGRATED` *(`water_river_pbr.gdshader`, `water_waterfall_pbr.gdshader`, `mat_water_river.tres`, `mat_water_waterfall.tres` landed)* |
| `MAT-TRN-002` | **Wet Riverbank Mud & Terrain Splat** | `materials/mat_terrain_verdant.tres` | Albedo, Normal, ORM | `1024` | Dark wet silt/mud (`roughness 0.32–0.65`) + 4-channel RGBA vertex-color terrain splat shader (`shaders/terrain_verdant_splat.gdshader`). | `P0` | `INTEGRATED` *(`terrain_verdant_splat.gdshader`, `mat_terrain_verdant.tres` & `mat_boss_arena_flagstone.tres` landed)* |

---

## K. Visual Effects (VFX)

### `VFX-CMB-001` — Weapon Slash Trail & Hit Impact Pack
- **Category:** Visual Effects
- **Description:** Realistic steel-air motion ribbon trails for greatsword/longsword swings, metallic spark bursts on armor/block hits, and visceral dust/impact flashes.
- **Visual Style:** Grounded dark fantasy (*Elden Ring* / *Black Myth: Wukong*); subtle motion blur + sparks, never neon anime arcs.
- **Modeling Requirements:** Ribbon mesh / `GPUParticles3D` quads.
- **Texture Requirements:** Soft wispy alpha trail mask, spark streak sprite, smoke/dust flipbook (`512×512`).
- **Material Requirements:** Unshaded additive/alpha `ShaderMaterial` with soft depth fade.
- **Recommended Resolution:** `512×512`.
- **Rigging Requirements:** None (attached to weapon `TrailStart`/`TrailEnd` markers).
- **Animation Requirements:** Triggered by combat animation call tracks.
- **Export Format:** Native Godot `.tscn` + `.tres` / `.gdshader`.
- **Godot Integration Requirements:** Pooled `GPUParticles3D` / trail nodes under `scenes/combat/`.
- **Priority:** `P1` *(Phase 4/5)*
- **Production Status:** `PLANNED`

### `VFX-FIR-001` — Torch Fire, Embers & Ambient Spores
- **Category:** Visual Effects
- **Description:** Realistic flickering torch flame flipbook, rising glowing embers, and subtle Verdant Vale atmospheric floating dust/pollen motes.
- **Visual Style:** Photorealistic fire dynamics (warm core, smoky tips, restrained bloom).
- **Modeling Requirements:** `GPUParticles3D` billboard emitters.
- **Texture Requirements:** `4×4` or `8×8` fire flipbook (`1024×1024`), soft ember sprite (`256×256`).
- **Material Requirements:** Soft-particle `StandardMaterial3D` / `ShaderMaterial` with billboard animation.
- **Recommended Resolution:** `512×512`–`1024×1024`.
- **Rigging Requirements:** None.
- **Animation Requirements:** Continuous particle loop.
- **Export Format:** Native Godot `.tscn` + `.png` flipbooks.
- **Godot Integration Requirements:** Child of `PRP-LGT-001` and Verdant Vale lighting sub-scene.
- **Priority:** `P0` *(Torch flame needed for `PRP-LGT-001`)*
- **Production Status:** `INTEGRATED` *(`assets/vfx/fire/{fire_flipbook_4x4,ember_soft}.png` + `scenes/vfx/TorchFire.tscn` landed and wired into `TorchWall.tscn` & `BrazierStanding.tscn`)*

### `VFX-MAG-001` — Elemental Magic Suite (Fire, Ice, Aether, Healing)
- **Category:** Visual Effects
- **Description:** Elemental projectiles, ground impact decals, frost mist, arcane sigils, and healing wisps.
- **Visual Style:** High-fidelity realistic particle density with physical lighting interaction.
- **Modeling Requirements:** Low-poly VFX helper meshes (rings, cones, shockwaves) + `GPUParticles3D`.
- **Texture Requirements:** Noise masks, dissolve textures, rune decals (`512×512`).
- **Material Requirements:** Custom dissolve/refraction `ShaderMaterial`.
- **Recommended Resolution:** `512×512`.
- **Rigging Requirements:** None.
- **Animation Requirements:** Spawn → Travel → Impact lifecycle.
- **Export Format:** Native Godot `.tscn` + `.glb` helper meshes + `.gdshader`.
- **Godot Integration Requirements:** Spawned by Skill/Magic system in Phase 5/6.
- **Priority:** `P2`
- **Production Status:** `PLANNED`

### `VFX-ENV-001` — Verdant Vale Atmospheric VFX (Waterfall Mist, Forest Spores, Boss Fog Gate)
- **Category:** Visual Effects
- **Description:** Environmental atmosphere pack for Verdant Vale: rising waterfall plunge-pool mist/spray, drifting sunlit forest spores/pollen, and a translucent swirling mist barrier for the Zone 06 Boss Arena fog gate.
- **Visual Style:** Subtle, physically lit atmospheric particles and wispy volumetric-feel fog wall (*Elden Ring* / *Black Myth: Wukong*).
- **Modeling Requirements:** Simple quad/archway plane for Boss Fog Gate; soft billboard particles for mist/spores.
- **Texture Requirements:** Soft cloud/mist noise atlas (`512×512`).
- **Material Requirements:** Depth-faded soft particle `StandardMaterial3D` + scrolling noise `ShaderMaterial` for Boss Fog Gate.
- **Recommended Resolution:** `512×512`.
- **Rigging Requirements:** None.
- **Animation Requirements:** Continuous `GPUParticles3D` emission + shader UV scroll.
- **Export Format:** Native Godot `.tscn` + `.gdshader`.
- **Godot Integration Requirements:** Placed in `VerdantValeLighting.tscn` and `VV_BossArena.tscn`; GPU-lightweight (`< 150` active particles per emitter).
- **Priority:** `P0` *(Phase 3 Verdant Vale)*
- **Production Status:** `INTEGRATED` *(`WaterfallMist.tscn`, `ForestSpores.tscn`, `BossFogGate.tscn`, `boss_fog_gate.gdshader`, and `mat_boss_fog_gate.tres` landed)*
