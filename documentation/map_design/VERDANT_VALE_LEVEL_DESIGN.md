# AETHERION — Verdant Vale Level Design Document (Phase 3)

> **Region:** Verdant Vale — Enchanted Ancient Forest *(First Playable Region)*
> **Target Engine:** Godot `4.7.2.stable` (Forward+, Vulkan, Jolt Physics, `AgX` tonemapping)
> **Hardware Target:** Windows 64-bit, NVIDIA RTX 4060 (8 GB VRAM), 16 GB RAM — **1080p @ 60 FPS**
> **Visual Mandate:** Photorealistic dark/high fantasy (*Black Myth: Wukong*, *Final Fantasy XVI*, *Elden Ring* quality bar). Zero cartoon, stylized, low-poly, flat-shaded, or plastic aesthetics.
> **Handoff Role:** Implementation-ready specification for **Gemini AGY** (`scenes/maps/verdant_vale/`). All asset statuses below are verified against `documentation/asset_production/ASSET_CATALOG.md` and disk.

---

## A. World Overview

### 1. Region Description
**Verdant Vale** is a sunken, centuries-old woodland valley lying east of Elarion Kingdom's outer borderlands. Once a sacred sanctuary tended by the **Sylvan Wardens**—who built moss-covered ashlar causeways, arched river bridges, and a circular temple beneath a colossal heart-tree—the vale has fallen into slow decay. A creeping blight has twisted roots through fractured masonry and turned the remaining garrison into hollowed, bark-bound husks.

### 2. Geographic Layout
- **Footprint:** Approximately **260 m (East–West, X: `-130` to `+130`) × 220 m (North–South, Z: `+110` to `-110`)**, enclosed by natural steep granite ravines, cliff walls, and dense unwalkable ancient forest canopy so the player never hits an invisible flat box edge.
- **Flow Direction:** General progression runs **South (`+Z`) → North (`-Z`)** with an S-curve eastward across the river gorge, westward through the ruins and camp, and northward into the elevated sanctuary boss basin before descending slightly to the northern Exit Gate.
- **Vertical Relief:** Total elevation span of **22 m** (`Y = -6.0 m` at the river gorge floor up to `Y = +16.0 m` at the northern cliff overlook and Exit Gate ridge). Playable walking slopes stay `≤ 35°` (well inside `Player.tscn`'s `floor_max_angle = 45° / 0.785398 rad`).

### 3. Environment Characteristics
- **Flora:** Towering gnarled ancient oaks (`14–22 m` canopy), mid-tier saplings (`5–9 m`), layered fern carpets, bramble thickets, and wind-animated grass clumps (`shaders/foliage_wind.gdshader`).
- **Geology & Water:** Stratified wet granite cliffs, world-up mossy boulders (`shaders/stone_moss_triplanar.gdshader`), loamy dark soil transitioning to wet cobbles along the ancient road, and a fast-moving mountain river fed by a 14 m eastern waterfall cutting diagonally across the valley.
- **Architecture:** Eroded medieval-fantasy ashlar walls, broken fluted columns, kneeling and shattered guardian statues, an arched stone bridge, and a sunken circular temple courtyard.

### 4. Weather, Atmosphere & Time of Day
- **Time of Day:** **Late Afternoon / Golden-Overcast Transition** (approx. 16:30 solar angle). Low enough to cast dramatic dappled god-rays through the canopy and long ground shadows across ruins, while high enough to preserve readable combat silhouettes and specular rim highlights on forged steel.
- **Weather:** Cool, damp post-rain forest mist. Surfaces near the river and ruins hold damp roughness variation (`0.40–0.65`); distant valley layers dissolve into cool blue-green aerial perspective.

### 5. Primary Visual Landmarks (Weenie / Sightline Anchors)
1. **The Sunken Bell-Arch (Zone 01 → 02):** A ruined stone gatehouse framed against sunlit canopy shafts directly ahead of the player spawn.
2. **The Cascade & Arched Bridge (Zone 03):** Audible and visible from the end of Zone 02—a 14 m waterfall feeding the gorge beneath the mossy medieval stone bridge.
3. **The Shattered Colossus Spire / Great Canopy Tree (Zone 04 → 06):** A massive 28 m ancient heart-tree rising behind the ruined temple courtyard, visible above the treeline from Zone 01 onward, pulling the player toward the Boss Arena.
4. **Burning Braziers of the Camp (Zone 05):** Rising smoke plumes and warm amber firelight (`TorchFire.tscn`) cutting through the cool shadowed forest floor, telegraphing hostile occupation.
5. **The Northern Frontier Gate (Zone 07):** A towering weathered stone gatehouse set into the northern cliff pass, bathed in open mountain sky light.

---

## B. Map Layout (Zone-by-Zone Specification)

> **Coordinate Convention (Godot 4):** `-Z` = North (forward progression), `+Z` = South (entry), `+X` = East, `-X` = West, `+Y` = Up.

### 01. Forest Entrance (`VV_01_Entrance`)
- **Purpose:** Safe arrival zone, visual onboarding, immediate sightline to the vale's landmarks, camera/movement acclimation.
- **Approximate Dimensions:** `40 m (W) × 35 m (L)` (`X: -20 to +20`, `Z: +75 to +110`).
- **Terrain Elevation:** `Y = +4.0 m` at spawn, sloping gently down to `Y = +2.5 m` at the northern threshold.
- **Environmental Objects:** Ruined entry archway (`GateAncientRuined.tscn`) framing the trailhead, cobbled road remnants (`mat_cobble_ground.tres`) breaking into forest loam, flanking `AncientTreeA/B/C`, `MossyBoulderA/B`, `FernClumpA/B`, `GrassClumpA/B/C`, one unlit and one freshly lit `BrazierStanding.tscn`, shattered supply wagon/crates (`CrateWooden.tscn`, `BarrelWooden.tscn`).
- **Lighting Conditions:** Dappled warm late-afternoon sunbeams breaking through a deliberate gap in the southern canopy; light ground mist.
- **Enemy Placement:** **None.** Strictly combat-free safe space.
- **Exploration Opportunities:** Short 12 m western ledge behind mossy boulders holding a fallen knight's shield/lore prop (`PRP-LOR-001`, `PLANNED`) and a supply chest (`ChestSupply.tscn`).
- **Player Navigation:** Wide `6 m` sunken dirt/cobble road naturally funneled by flanking boulders and cliff berms toward the ruined gatehouse at `Z = +75`.
- **Connections:** Leads North (`-Z`) into **02. Forgotten Forest Path**.

### 02. Forgotten Forest Path (`VV_02_ForestPath`)
- **Purpose:** Winding woodland traversal, first 1v1 combat tutorial space, introduction to branching flank routes and vertical canopy density.
- **Approximate Dimensions:** `55 m (W) × 55 m (L)` (`X: -25 to +30`, `Z: +20 to +75`).
- **Terrain Elevation:** `Y = +2.5 m` descending gradually to `Y = 0.0 m` approaching the river terrace; western high-ground ridge rises to `Y = +5.0 m`.
- **Environmental Objects:** Dense corridor of `AncientTreeA/B/C` and `SmallTreeA/B/C`, `BushForestA`, `BushBrambleB`, `RockGraniteA/B/C`, mossy roadside ruin stubs (`RuinWallSegment`, `RuinBrokenPillar`), fallen pillar (`RuinPillarFallen`) forming a natural visual divider, `StatueKneelingMossy` beside a small trailside shrine.
- **Lighting Conditions:** Cooler, deeper green canopy shade (`Ambient` slightly richer teal-green) with narrow shafts of sunlight highlighting the main clearing and the kneeling statue.
- **Enemy Placement:**
  - **Encounter 1 (Single Scout):** 1× `CorruptedWarrior.tscn` (`CHR-ENM-001`) patrolling a `14 m × 14 m` sunlit clearing at `(X: +2, Z: +48)`.
  - **Encounter 2 (Pair):** 2× `CorruptedWarrior.tscn` near the broken wall bend at `(X: +12, Z: +28)`—one kneeling by a ruined pillar, one patrolling.
- **Exploration Opportunities:** A narrow western root-covered side path (`X: -22, Z: +45`) climbs to a `Y = +5.0 m` rocky overlook containing a hidden `ChestSupply.tscn` and a sightline down into the River Crossing.
- **Player Navigation:** Main trail curves northeast from `(0, +75)` to `(+18, +20)` with clear `5–7 m` combat width and clean overhead camera clearance (`SpringArm3D` length `4.2 m`).
- **Connections:** South to **01. Forest Entrance**; Northeast to **03. River Crossing**.

### 03. River Crossing & Hidden Grotto (`VV_03_RiverCrossing`)
- **Purpose:** Signature environmental set-piece (bridge + waterfall + river gorge), choke-point combat encounter, and off-path hidden cave exploration.
- **Approximate Dimensions:** `70 m (W) × 45 m (L)` (`X: -10 to +60`, `Z: -25 to +20`).
- **Terrain Elevation:** River water plane at `Y = -5.5 m`; riverbank rocks at `Y = -4.5 m`; south/north bridge approaches at `Y = 0.0 m`; arched bridge apex at `Y = +2.2 m`; eastern waterfall cliff crest at `Y = +9.5 m`.
- **Environmental Objects:** `BridgeStoneArched.tscn` (`ARC-BRG-001`) spanning the `16 m` gorge at `(X: +22, Z: 0)`, river mesh & waterfall (`ENV-WAT-001`, `PLANNED`), `MossyBoulderA/B/C/D` lining the wet banks, `RockGraniteA/B/C` forming stepping ledges down to the eastern shore, `RuinArchway.tscn` framing the northern bridgehead, `TorchWall.tscn` mounted on bridge piers, and the **Hidden Riverbank Cave** (`ENV-CAV-001`, `PLANNED`) tucked behind wet boulders at `(X: +48, Z: +6, Y: -4.2 m)` near the waterfall plunge pool.
- **Lighting Conditions:** Bright open sky gap above the river gorge; crisp specular water reflections; cool mist-laden volumetric fog rising from the plunge pool; high contrast between sunlit stone arch and dark wet grotto interior.
- **Enemy Placement:**
  - **Bridge Guard:** 1× `CorruptedWarrior.tscn` stationed at the northern bridgehead `(X: +22, Z: -12)`.
  - **Ambush Flank:** 1× `CorruptedWarrior.tscn` crouched behind `MossyBoulderC` on the north bank `(X: +14, Z: -16)` that engages once the player crosses the bridge apex.
  - **Grotto Guardian (Optional):** 1× `CorruptedWarrior.tscn` inside the Hidden Cave guarding the reward chest.
- **Exploration Opportunities:** Descending the wet granite ledges east of the southern bridgehead leads along the riverbank to the **Hidden Riverbank Cave** behind the waterfall mist (`ChestSupply.tscn` + lore shrine + dry shortcut tunnel exiting behind the Ruins wall at `(X: +32, Z: -32)`).
- **Player Navigation:** Bridge deck (`~4.5 m` wide) gives clear footing for melee combat without camera clipping; waterfall sound and visual spray draw curious players down the riverbank path.
- **Connections:** South to **02. Forgotten Forest Path**; North/Northwest to **04. Ancient Ruins**; Hidden Cave tunnel connects to the eastern flank of **04. Ancient Ruins**.

### 04. Ancient Ruins (`VV_04_AncientRuins`)
- **Purpose:** Multi-tiered architectural exploration, environmental storytelling core, mid-region elite combat test, and navigation hub splitting toward the Enemy Camp and Boss Arena approach.
- **Approximate Dimensions:** `65 m (W) × 55 m (L)` (`X: -25 to +40`, `Z: -75 to -20`).
- **Terrain Elevation:** Lower cloister courtyard at `Y = +1.0 m`; raised central temple dais at `Y = +2.5 m`; eastern broken gallery at `Y = +3.5 m`.
- **Environmental Objects:** Modular perimeter of `RuinWallIntact`, `RuinWallSegment`, `RuinWallCorner`, `RuinWallParapet`; colonnade of `RuinPillarIntact`, `RuinBrokenPillar`, `RuinPillarFallen`; centerpiece `StatueGuardianBroken.tscn` on the temple dais (`ARC-TMP-001`, `PLANNED`); `StatueKneelingMossy.tscn` flanking the nave; overgrown roots (`AncientTreeB/C` piercing fractured masonry); `BrazierStanding.tscn` at the dais corners; `FernClumpA/B` and `GrassClumpA/B/C` growing through flagstone cracks.
- **Lighting Conditions:** Dramatic cathedral-like shafts of golden sunlight slicing through missing roof sections and broken archways; deep cool bounce shadows inside the west colonnade; `ReflectionProbe` tuned for stone interiors.
- **Enemy Placement:**
  - **Courtyard Patrol:** 2× `CorruptedWarrior.tscn` patrolling the lower flagstone nave `(X: +8, Z: -36)` and `(X: -4, Z: -44)`.
  - **Sanctuary Elite:** 1× `BrambleWarden.tscn` (`CHR-ENM-002`, `2.54 m` tall) standing sentinel before `StatueGuardianBroken.tscn` on the raised dais `(X: +6, Z: -54)`.
- **Exploration Opportunities:**
  - Climbing fallen masonry on the eastern wall accesses the elevated parapet walk (`Y = +3.5 m`), offering a plunge/observation vantage over the courtyard and a hidden loot alcove (`ChestSupply.tscn`).
  - Shortcut gate on the western wall opens toward **05. Corrupted Enemy Camp**.
- **Player Navigation:** Open `22 m × 22 m` central courtyard provides ample dodge-roll space around pillars against the `BrambleWarden`'s wide sweeps. Clear sightline north through `RuinArchway.tscn` toward the Boss Arena's giant heart-tree.
- **Connections:** South to **03. River Crossing**; West to **05. Corrupted Enemy Camp**; North to **06. Ancient Guardian Boss Arena** (via locked/sealed sanctuary gate or direct northern causeway after clearing the camp/ruins).

### 05. Corrupted Enemy Camp (`VV_05_EnemyCamp`)
- **Purpose:** High-density tactical combat pocket (multi-enemy spacing, pull/isolate play, barricade cover), optional/side progression reward (weapon/upgrade cache or sanctuary seal release), and environmental contrast (hostile occupation vs. ancient ruins).
- **Approximate Dimensions:** `55 m (W) × 50 m (L)` (`X: -85 to -30`, `Z: -75 to -25`).
- **Terrain Elevation:** Bowl-shaped forest clearing at `Y = +1.5 m` in the center, rimmed by `Y = +4.5 m` wooded embankments on the south and west.
- **Environmental Objects:** Timber barricades, spike stakes, tattered banners, campfire pit (`PRP-CMP-001`, `PLANNED`), clustered `CrateWooden.tscn`, `BarrelWooden.tscn`, `ChestSupply.tscn`, 4× `BrazierStanding.tscn` and 2× `TorchWall.tscn` on ruined wall stubs (`RuinWallSegment`, `RuinWallCorner`), ringed by `AncientTreeA/C`, `SmallTreeA/B`, `BushBrambleB`, and `RockGraniteA/B`.
- **Lighting Conditions:** Heavy dark canopy overhead; cool twilight-blue ambient shadow contrasted sharply by warm orange flickering point lights (`TorchFire.tscn`) from the braziers and central campfire—strongest warm/cool color contrast in the vale.
- **Enemy Placement:**
  - **Camp Perimeter:** 2× `CorruptedWarrior.tscn` guarding the eastern approach `(X: -38, Z: -45)` and campfire `(X: -56, Z: -48)`.
  - **Ambush Watcher:** 1× `CorruptedWarrior.tscn` perched behind crates on the southern rim `(X: -62, Z: -34)`.
  - **Camp Leader:** 1× `BrambleWarden.tscn` (`CHR-ENM-002`) positioned at the western command banner `(X: -70, Z: -56)` guarding the main supply cache.
- **Exploration Opportunities:** A stealth/flank trail along the southern rocky embankment (`Y = +4.5 m`) lets observant players circle behind the camp barricades, bypass the frontal choke point, and pick off the perimeter guards first. Western camp chest holds a primary reward (e.g., `Longsword.tscn` / `WPN-SWD-002` pickup or upgrade relic).
- **Player Navigation:** Two entry points—main east road from **04. Ancient Ruins** and south flank trail—preventing dead-end frustration. Northern muddy trail climbs directly to the western approach of **06. Ancient Guardian Boss Arena**.
- **Connections:** East to **04. Ancient Ruins**; Northeast to **06. Ancient Guardian Boss Arena** approach.

### 06. Ancient Guardian Boss Arena (`VV_06_BossArena`)
- **Purpose:** Climactic centerpiece encounter of Verdant Vale; showcase of large-scale combat readability, camera clearance, and dark-fantasy spectacle.
- **Approximate Dimensions:** Circular/oval sunken amphitheater, **`44 m` diameter** (`X: -22 to +22`, `Z: -115 to -71`, with outer cliff/ruin ring extending to `52 m`).
- **Terrain Elevation:** Flat combat floor at `Y = +4.0 m` (zero snagging micro-steps; subtle `< 0.15 m` root/flagstone relief handled via smooth collision); surrounding broken terraced ring at `Y = +5.5 m` to `+9.0 m`.
- **Environmental Objects:** Enormous ancient heart-tree rooted into the northern cliff wall (`AncientTreeA` hero-scaled or dedicated boss backdrop), circular stone temple floor slabs (`ARC-TMP-001`, `PLANNED`), perimeter ring of `RuinWallParapet`, `RuinWallIntact`, `RuinBrokenPillar` (placed strictly at the outer `R = 20–22 m` edge so center combat is unobstructed), 6× `BrazierStanding.tscn` around the ring, `StatueGuardianBroken.tscn` flanking the southern entrance arch (`GateAncientRuined.tscn`), corrupted mist barrier (`VFX-ENV-001`, `PLANNED`) sealing entry/exit during combat.
- **Lighting Conditions:** Dramatic cathedral spotlighting—sunlight pours from a wide break in the canopy onto the center of the arena (`DirectionalLight3D` angled across the heart-tree), framed by deep shadowed cliffs, drifting golden/emerald spores (`VFX-ENV-001`), and warm perimeter braziers.
- **Enemy Placement:**
  - **Primary Boss:** 1× **Elder Root-Stag / Sylvan Colossus** (`CHR-BOS-001`, `PLANNED`).
  - **Phase 3/4 Prototype Stand-In (Explicitly Temporary):** Until `CHR-BOS-001` is modeled and rigged, Gemini AGY may test arena scale, fog-gate locking, and boss-bar flow using a scaled/elite-tuned `BrambleWarden.tscn` (`CHR-ENM-002`) marked clearly as a placeholder.
- **Exploration Opportunities:** Post-victory, the sealed northern alcove beneath the heart-tree opens, revealing a relic altar (`ChestSupply.tscn` + lore runestone) before leading to the Exit Gate.
- **Player Navigation:** `44 m` unobstructed circular combat floor with `22 m` radius ensures the `4.2 m` camera `SpringArm3D` never jams against low ceilings or clutter during lock-on dodges.
- **Connections:** South from **04. Ancient Ruins** (main causeway) and Southwest from **05. Corrupted Enemy Camp**; North to **07. Exit Gate**.

### 07. Exit Gate (`VV_07_ExitGate`)
- **Purpose:** Post-boss decompression, victory vista overlooking the next region's distant peaks/kingdom, and formal region transition trigger.
- **Approximate Dimensions:** `30 m (W) × 30 m (L)` (`X: -15 to +15`, `Z: -145 to -115`).
- **Terrain Elevation:** Stone stair/ramp ascent from `Y = +4.0 m` (Boss Arena north arch) up to `Y = +8.5 m` at the ridge overlook.
- **Environmental Objects:** Grand `GateAncientRuined.tscn` flanked by intact `RuinPillarIntact` and `RuinWallIntact` buttresses, `StatueKneelingMossy.tscn` on both sides of the pass, 2× `BrazierStanding.tscn` igniting upon boss defeat, `RockGraniteA/B/C` cliff walls framing an open mountain vista.
- **Lighting Conditions:** Brightest, cleanest golden-hour sunlight in the entire map—canopy opens completely, symbolizing emergence from the corrupted forest.
- **Enemy Placement:** **None.**
- **Exploration Opportunities:** Final lore inscription waystone (`PRP-LOR-001`, `PLANNED`) and panoramic vista framing the distant silhouette of Elarion Kingdom / Frostfall Peaks.
- **Player Navigation:** Linear ceremonial ascent (`6 m` wide) straight to the `Area3D` transition trigger inside the gatehouse archway.
- **Connections:** South from **06. Ancient Guardian Boss Arena**; North transitions to **Elarion Kingdom / Next Region** (Phase 6 hook).

---

## C. Top-Down Map Blueprint

```text
NORTH (-Z)                                                        Scale: 1 char ≈ 4 m (X), 1 row ≈ 5 m (Z)
                                                                  Total Playable Footprint: ~260 m × 220 m
                                     [ REGION EXIT ]
                                     ===============
                                        |  07   |
                                        | EXIT  |   (Y +8.5m)
                                        | GATE  |
                                        +==[G]==+
                                            |
                                    .-------^-------.
                                  .'  [HEART-TREE]   '.
                                 /   . - - - - - - .   \
                                |   :   06. BOSS    :   |
                                |   :    ARENA      :   |   (Y +4.0m, Ø 44m)
                                |   :   [BOSS]      :   |
                                 \   ' - - - - - - '   /
                                  '._____[G]________.'
                                     /         |
                .===================+          |
               /  (North Camp Trail)           | (Sanctuary Causeway)
              /                                |
     +-------+-------+                 +=======+=======+
     |  05. ENEMY    |                 |  04. ANCIENT  |
     |     CAMP      |======[W]========|     RUINS     |   (Y +1.0m to +3.5m)
     |  [B]  (*) [L] |   (West Gate)   |  [E]  [Dais]  |
     |   (Fire &     |                 |  (Colonnade)  |======+ (Hidden Cave Exit)
     |  Barricades)  |                 +=======+=======+      |
     +-------+-------+                         |              |
              \  (South Flank Ridge,           |              |    ~~~~~~~ WATERFALL
               \  Y +4.5m)                     |              |    ~~~ (Y +9.5m → -5.5m)
                '~~~~~~~                       |              |   //
                                     ~~~~~~~~~~|~~~~~~~~~~~~~~|~~//
                                   ~~  RIVER  [B]  03. RIVER  | [C] HIDDEN CAVE
                                 ~~  (Y -5.5m) |   CROSSING   |     (Y -4.2m)
                               ~~              |  (Arched     |
                             ~~          +=====+   Bridge)    |
                                         |                    |
                                         |   (Riverbank       |
                                         |    Ledge Path) ----+
                                    +----+----+
                      (West Overlook|  02.    |
                       Loot Y+5m)   |FORGOTTEN|
                        [L]---------+ FOREST  |   (Y +2.5m → 0.0m)
                                    |  PATH   |
                                    | [1] [2] |
                                    +----+----+
                                         |
                                     +==[G]==+
                                     |  01.  |
                                     |FOREST |   (Y +4.0m → +2.5m)
                                [L]--+ENTRANCE
                                     |  [P]  |
                                     +-------+
                                    SOUTH (+Z)

LEGEND:
  [P]  Player Spawn (X: 0, Y: +4.0, Z: +102, facing -Z)   [G]  Ancient Stone Gatehouse / Archway
  [B]  Arched Stone Bridge (Zone 03) / BrambleWarden (05) [E]  Elite Enemy (BrambleWarden, Zone 04)
  [1]  Encounter 1: 1× CorruptedWarrior (Tutorial)        [2]  Encounter 2: 2× CorruptedWarrior
  [L]  Loot / Reward Chest (ChestSupply.tscn)             (*)  Campfire & Braziers (Warm Light Hub)
  [C]  Hidden Riverbank Cave (Behind Waterfall Mist)      [W]  West Ruin Archway (Ruins <-> Camp)
  ~~~  River Gorge (Y -5.5m) & Cliff Boundaries           ===  Primary Cobble / Stone Causeway
  ---  Alternative Flank / Exploration Path               [BOSS] Ancient Guardian Boss Spawn
```

---

## D. Environmental Storytelling

Verdant Vale communicates its history purely through physical evidence in the world—zero exposition walls required:

1. **The Abandoned Frontier Watch (Zone 01):** Toppled supply crates (`CrateWooden`, `BarrelWooden`), a half-buried iron shield (`PRP-LOR-001`), and a single still-smoldering brazier beside the ruined gate show that Elarion's last scout detachment attempted to hold the trailhead and retreated in haste.
2. **Nature Reclaiming Masonry (Zones 02 & 04):** Thick roots of `AncientTreeB/C` split ashlar wall courses (`RuinWallSegment`) and tilt `RuinBrokenPillar` drums off their plinths. Moss blankets upward-facing stone (`stone_moss_triplanar.gdshader`) while sheltered undersides stay pale and dry—visually proving centuries of abandonment.
3. **The Broken Wardens (Zones 03 & 04):** `StatueKneelingMossy` along the road faces north toward the temple in silent reverence, whereas `StatueGuardianBroken` on the temple dais has its weapon arm sheared off—mirroring the corrupted `BrambleWarden` that now guards the same spot.
4. **Occupied Ruins (Zone 05):** Unlike the quiet decay of the eastern temple, the western camp features jagged timber barricades, impaled banners, and roaring braziers (`PRP-CMP-001`, `BrazierStanding`). The corrupted warriors aren't mindless wanderers; they are fortifying the approach to the Heart-Tree.
5. **The Blighted Sanctuary (Zone 06):** Inside the Boss Arena, dead twisted roots radiate outward from the giant northern Heart-Tree across cracked temple flagstones, while faint bioluminescent/aether spores drift in the mist—signaling that the corruption originates from the guardian's corruption itself.

---

## E. Gameplay & Encounter Design

| Beat | Zone | Encounter / Challenge | Design Goal & Player Skill Tested |
|---|---|---|---|
| **1. Initial Exploration** | `01. Entrance` | Safe traversal, optional western ledge chest (`ChestSupply`). | Establish camera feel, sprint/dodge rhythm, reward looking off the main road immediately. |
| **2. First Enemy Encounter** | `02. Forest Path` | `1× CorruptedWarrior` in open `14 m × 14 m` clearing. | Fair 1v1 sandbox to learn light/heavy combos, hit-stop, and dodge-roll i-frames. |
| **3. Escalation & Spacing** | `02. Forest Path` | `2× CorruptedWarrior` (1 kneeling, 1 patrolling) at ruin bend. | Teach target-switching, camera awareness, and pulling one enemy before engaging both. |
| **4. Bridge Choke & Ambush** | `03. River Crossing` | `1× CorruptedWarrior` at north bridgehead + `1×` hidden behind `MossyBoulderC` ambush. | Punish blind sprinting across bridges; reward watching flanking cover and controlling narrow footing. |
| **5. Mini Exploration Challenge** | `03. Hidden Cave` | Optional rocky descent along wet riverbank behind waterfall mist → `1× CorruptedWarrior` → `ChestSupply` + shortcut tunnel into `04. Ruins` east flank. | Reward vertical/environmental curiosity with loot and a tactical bypass of the Ruins front entrance. |
| **6. Elite Combat Arena** | `04. Ancient Ruins` | `2× CorruptedWarrior` (lower nave) + `1× BrambleWarden` (`2.54 m` elite) on raised `22 m × 22 m` dais. | Teach pillar line-of-sight, stamina management against heavy sweeping attacks, and stagger/poise breaks. |
| **7. Tactical Camp Assault** | `05. Enemy Camp` | `3× CorruptedWarrior` + `1× BrambleWarden` leader across barricaded clearing, with southern high-ground flank trail. | Reward scouting and flanking over frontal rushes; delivers primary **Reward Location** (western command chest: `WPN-SWD-002` Knight's Longsword / upgrade cache). |
| **8. Boss Encounter** | `06. Boss Arena` | `1× Elder Root-Stag / Sylvan Colossus` (`CHR-BOS-001`; `BrambleWarden` temp stand-in) inside `Ø 44 m` arena sealed by fog gate (`VFX-ENV-001`). | Multi-phase stamina/dodge mastery: wide sweeping cleaves, root slam AoEs, clear telegraphs, unobstructed `44 m` arena with perimeter braziers for silhouette contrast. |
| **9. Exit Progression** | `07. Exit Gate` | Boss defeat dispels northern fog barrier, ignites exit braziers, unlocks relic altar + `Area3D` transition gate. | Clear victory catharsis, reward loop closure, seamless handoff to next region. |

---

## F. Lighting & Atmosphere (Godot 4.7 Forward+ Specification)

All lighting must align with `documentation/technical/engine_baseline.md` (`AgX` tonemapping @ `1.0` exposure, `PSSM 4 Splits`, `4096` shadow atlas, `SSAO` quality `2`, `VolumetricFog` 128 grid).

- **Primary Sunlight (`DirectionalLight3D`):**
  - **Direction:** Shining from **Southwest-West** (`rotation_degrees` approx. `X: -28°, Y: 52°, Z: 0°`) so late-afternoon light rakes diagonally across the north-bound trail, slicing through tree trunks and ruin colonnades toward the camera for dramatic rim lighting.
  - **Color & Energy:** Warm golden-amber `#FFE3BA`, `light_energy = 2.6`, `light_angular_distance = 0.65°` (soft realistic penumbra).
  - **Shadows:** Enabled, `PSSM 4 Splits` (`directional_shadow_mode = 2`), `directional_shadow_max_distance = 160.0`, `directional_shadow_blend_splits = true`.
- **Sky & Ambient (`WorldEnvironment` + `PhysicalSkyMaterial`):**
  - `Sky` using `PhysicalSkyMaterial` (`rayleigh_coefficient = 2.2`, `mie_coefficient = 0.008`, `mie_eccentricity = 0.82`, `turbidity = 8.5`) for hazy, realistic forested golden-hour sky.
  - `ambient_light_source = Sky`, `ambient_light_sky_contribution = 0.85`, subtle cool forest-green floor bounce via `VoxelGI` or baked `LightmapGI` + per-zone `ReflectionProbe`s.
- **Fog & Volumetric Atmosphere:**
  - **Depth Fog:** `fog_enabled = true`, `fog_mode = Exponential`, `fog_light_color = #6E827B`, `fog_density = 0.0045`, `fog_aerial_perspective = 0.45` (pushes distant cliffs/trees back cleanly without washing out close combat).
  - **Volumetric Fog:** `volumetric_fog_enabled = true`, `volumetric_fog_density = 0.012`, `volumetric_fog_albedo = #B8C8BE`, `volumetric_fog_anisotropy = 0.65` (produces crisp god-rays through tree canopies), `volumetric_fog_length = 90.0`.
  - **Local `FogVolume`s:** Place localized `FogVolume` nodes (additive density `0.035–0.06`) strictly over the **Zone 03 River Gorge / Waterfall**, **Zone 06 Boss Arena floor**, and **Hidden Cave entrance**.
- **Water Reflections:**
  - Place 2 box-projected `ReflectionProbe` nodes over **Zone 03 River Crossing** (`update_mode = Once` or low-frequency refresh) + enable `SSR` (Screen-Space Reflections, `max_steps = 32`) on `WorldEnvironment` for crisp bridge/canopy reflections on the river surface.
- **Per-Zone Mood Variations:**
  - **Zones 01 & 07 (Entrance / Exit):** Open canopy, warm golden sun dominant, minimal fog density.
  - **Zone 02 (Forest Path):** Cool emerald canopy shadow, high dappled contrast.
  - **Zone 03 (River Crossing):** Bright cool sky reflection + damp mist `FogVolume` + wet stone speculars.
  - **Zone 04 (Ancient Ruins):** High-contrast cathedral shafts through broken arches, cool stone ambient.
  - **Zone 05 (Enemy Camp):** Darkest canopy shadow + flickering warm orange `OmniLight3D` pools (`TorchFire.tscn`, `omni_range = 8–10 m`, `distance_fade_enabled = true`, shadows enabled on max 2 hero braziers only).
  - **Zone 06 (Boss Arena):** Dramatic central sun-shaft + deep perimeter shadow + floating spore particles (`VFX-ENV-001`).

---

## G. Environment Asset Placement Matrix

Every status below is verified against `documentation/asset_production/ASSET_CATALOG.md` and disk. **Zero assets are invented as completed.**

### 1. Reused Existing `INTEGRATED` Assets

| Asset ID | Godot Resource / Scene | Status | Target Zones | Placement & Usage Notes |
|---|---|---|---|---|
| `CHR-PLR-001` | `scenes/player/Player.tscn` | `INTEGRATED` | `01` (Spawn) | Spawned at `PlayerSpawn` `(0, 4.0, 102)` facing `-Z`. |
| `CHR-ENM-001` | `scenes/enemies/CorruptedWarrior.tscn` | `INTEGRATED` | `02, 03, 04, 05` | 11 total placed across patrol/ambush/camp markers. |
| `CHR-ENM-002` | `scenes/enemies/BrambleWarden.tscn` | `INTEGRATED` | `04, 05` *(temp `06`)* | 1 in Ruins dais, 1 in Camp command; temporary stand-in in Boss Arena until `CHR-BOS-001`. |
| `WPN-SWD-002` | `scenes/combat/Longsword.tscn` | `INTEGRATED` | `05` (Reward) | Camp command chest reward / pickup item. |
| `ENV-TRE-001` | `AncientTreeA/B/C.tscn` | `INTEGRATED` | `01–07` | Hero framing trees, canopy cover, root-pierced ruins, northern Boss Arena backdrop. |
| `ENV-TRE-002` | `SmallTreeA/B/C.tscn` | `INTEGRATED` | `01–05, 07` | Mid-story woodland fill and perimeter sightline blockers. |
| `ENV-FOL-001` | `FernClumpA/B.tscn`, `BushForestA.tscn`, `BushBrambleB.tscn` | `INTEGRATED` | `01–07` | Instanced via `MultiMeshInstance3D` along tree bases, rock seams, and road edges. |
| `ENV-FOL-002` | `GrassClumpA/B/C.tscn` | `INTEGRATED` | `01–07` | Instanced via `MultiMeshInstance3D` (3 chunks/zones) with `visibility_range_end = 45 m`. |
| `ENV-RCK-001` | `RockGraniteA/B/C.tscn` | `INTEGRATED` | `01–07` | Dry rocky outcrops, flank ridges, riverbank stepping ledges, Exit Gate cliffs. |
| `ENV-RCK-002` | `MossyBoulderA/B/C/D.tscn` | `INTEGRATED` | `01–06` | Damp trail borders, Zone 03 ambush cover, wet gorge banks, Hidden Cave disguise. |
| `ARC-RUN-001` | `RuinWall{Segment,Intact,Corner,Parapet}.tscn` | `INTEGRATED` | `01, 02, 04, 05, 06, 07` | Ruins perimeter (`04`), Boss Arena outer ring (`06`), camp stubs (`05`), gate buttresses (`07`). |
| `ARC-RUN-002` | `Ruin{PillarIntact,BrokenPillar,PillarFallen}.tscn` | `INTEGRATED` | `02, 04, 06, 07` | Temple colonnade (`04`), Boss Arena ring (`06`), fallen trail divider (`02`). |
| `ARC-RUN-003` | `StatueGuardianBroken.tscn`, `StatueKneelingMossy.tscn` | `INTEGRATED` | `02, 04, 06, 07` | Trail shrine (`02`), temple dais centerpiece (`04`), arena/exit ceremonial flanks (`06, 07`). |
| `ARC-BRG-001` | `BridgeStoneArched.tscn` | `INTEGRATED` | `03` | Primary river gorge crossing at `(22, 0.0, 0)`. |
| `ARC-GAT-001` | `RuinArchway.tscn`, `GateAncientRuined.tscn` | `INTEGRATED` | `01, 03, 04, 06, 07` | Zone thresholds: Entrance (`01`), Bridgehead (`03`), Arena entry (`06`), Frontier Exit (`07`). |
| `PRP-CNT-001` | `CrateWooden.tscn`, `BarrelWooden.tscn`, `ChestSupply.tscn` | `INTEGRATED` | `01, 02, 03, 04, 05, 06` | 6 `ChestSupply` reward/secret chests + camp/entrance clutter. |
| `PRP-LGT-001` | `TorchWall.tscn`, `BrazierStanding.tscn` | `INTEGRATED` | `01, 03, 04, 05, 06, 07` | Wayfinding & mood anchors (all wired with `TorchFire.tscn`). |
| `VFX-FIR-001` | `scenes/vfx/TorchFire.tscn` | `INTEGRATED` | `01, 03, 04, 05, 06, 07` | Active flame/ember emitters inside torches & braziers. |
| `MAT-*-001` | `materials/mat_env_*.tres`, `mat_stone_mossy.tres`, `mat_cobble_ground.tres`, `mat_grass_verdant.tres`, `mat_wood_aged.tres` | `INTEGRATED` | `01–07` | Shared terrain, stone, bark, grass, and wood PBR materials. |

### 2. Missing Assets Required (`PLANNED` — Existing & Newly Proposed IDs)

| Asset ID | Asset Name | Target Zones | Status | Notes / Blockout Fallback for AGY |
|---|---|---|---|---|
| `CHR-BOS-001` | **Verdant Vale Mini-Boss (Elder Root-Stag / Sylvan Colossus)** | `06` | `PLANNED` *(Existing)* | Use `BrambleWarden.tscn` as temporary test stand-in during Phase 3 blockout. |
| `CHR-ENM-003` | **Dire Forest Wolf** | `02, 05` (Optional) | `PLANNED` *(Existing)* | Optional pack variant; Phase 3 works with `CorruptedWarrior` + `BrambleWarden`. |
| `ENV-CLF-001` | **Modular Mossy Forest Cliff & Ravine Wall Kit (3 Variants, 8–16 m)** | `01, 03, 06, 07` | `PLANNED` *(New)* | Scale `RockGraniteA/B/C` + `MossyBoulderC/D` as temporary cliff blockout. |
| `ENV-CAV-001` | **Hidden Grotto Cave Arch & Interior Rock Tunnel Kit** | `03` (Hidden Cave) | `PLANNED` *(New)* | Compose temporary tunnel from overlapping `RockGranite` + `MossyBoulder` meshes. |
| `ENV-WAT-001` | **Verdant Vale River Ribbon Mesh & Waterfall Sheet Kit** | `03` | `PLANNED` *(New)* | Author simple curved ribbon `MeshInstance3D` + vertical cascade plane with `MAT-WAT-001`. |
| `ARC-TMP-001` | **Ruined Sylvan Temple Dais, Steps & Fractured Flagstone Slabs** | `04, 06` | `PLANNED` *(New)* | Block out flat dais/steps using `StaticBody3D` + `mat_env_stone_ruins.tres`. |
| `PRP-CMP-001` | **Corrupted Camp Kit (Barricades, Spike Stakes, Tattered Banners, Campfire Pit)** | `05` | `PLANNED` *(New)* | Use `CrateWooden`, `BarrelWooden`, `BrazierStanding` until camp kit lands. |
| `PRP-LOR-001` | **Environmental Storytelling Pack (Shattered Shields/Weapons, Waystone, Fallen Knight Remains)** | `01, 02, 04, 07` | `PLANNED` *(New)* | Non-blocking for Phase 3 graybox; add during visual polish pass. |
| `MAT-WAT-001` | **Realistic Forest River Water & Waterfall Shader Material** (`shaders/water_river_pbr.gdshader`) | `03` | `PLANNED` *(New)* | Scrolling dual-normal Fresnel water with depth absorption & shore foam. |
| `MAT-TRN-002` | **Wet Riverbank Mud & Splat Blend Material** (`materials/mat_env_mud_riverbank.tres`) | `01–07` (Terrain) | `PLANNED` *(New)* | Vertex-color / splatmap terrain shader blending `soil_forest`, `cobble_ground`, `grass_verdant`, and wet mud. |
| `VFX-ENV-001` | **Verdant Vale Atmospheric VFX (Waterfall Mist, Forest Spores, Boss Fog Gate)** | `03, 06` | `PLANNED` *(New)* | `GPUParticles3D` mist/spores + translucent scrolling `ShaderMaterial` boss fog wall. |

---

## H. Godot 4.7.2 Implementation Handoff (For Gemini AGY)

> **Scope Boundary:** This section specifies exact scene architecture and Godot 4.7.2 workflows. Do not merge all geometry into one monolithic `.tscn`.

### 1. Recommended Modular Scene Organization
Follow `AGENTS.md` Section 8.1 strictly:
```text
scenes/maps/verdant_vale/
├── VerdantVale.tscn                 # Root assembly scene (instantiates all sub-scenes below)
├── terrain/
│   └── VerdantValeTerrain.tscn      # Terrain mesh/chunks, river water plane, gorge cliffs, Layer 1+7 collision
├── vegetation/
│   ├── VerdantValeHeroTrees.tscn    # Hand-placed AncientTreeA/B/C & SmallTreeA/B/C
│   └── VerdantValeFoliageMM.tscn    # MultiMeshInstance3D layers (Grass, Ferns, Bushes) split by zone chunks
├── architecture/
│   ├── VV_EntranceArch.tscn         # Zone 01 & 07 gatehouses
│   ├── VV_RiverBridge.tscn          # Zone 03 BridgeStoneArched + piers + Hidden Cave shell
│   └── VV_AncientRuins.tscn         # Zone 04 temple walls, pillars, dais, statues
├── props/
│   └── VerdantValeProps.tscn        # Zone 05 camp dressing, chests, torches, braziers, storytelling props
├── enemies/
│   └── VerdantValeEncounters.tscn   # Marker3D spawn points, patrol Path3D nodes, encounter Trigger Area3Ds
├── lighting/
│   └── VerdantValeLighting.tscn     # WorldEnvironment, DirectionalLight3D, ReflectionProbes, FogVolumes, OccluderInstance3D
└── boss_arena/
    └── VV_BossArena.tscn            # Self-contained Zone 06 arena, Heart-Tree backdrop, FogGate Area3D/Collision, BossSpawn
```

### 2. Terrain Implementation Approach
- **Recommended Godot 4.7 Workflow (Zero External Addon Risk):** Sculpt the `260 m × 220 m` heightfield in **Blender 5.3.0** as **4 modular terrain quadrant meshes** (`VV_Terrain_SW/SE/NW/NE.glb`, ~12k–18k tris per quadrant, `~1.0 m` vertex spacing along playable trails, coarser on outer cliffs) with **Vertex Color RGBA splat channels**:
  - `R` = `mat_env_soil_forest` (loam/trail)
  - `G` = `mat_grass_verdant` (mossy grass floor)
  - `B` = `mat_cobble_ground` (ancient stone road remnants)
  - `A` = `mat_env_rock_mossy` / wet riverbank mud (`MAT-TRN-002`)
- **Why Blender Quadrant Meshes + Vertex Splat Shader:** Avoids third-party GDExtension terrain plugins (`AGENTS.md` Section 11 #7–8), exports natively with `-col` / `ConcavePolygonShape3D` Jolt collision, supports `LightmapGI` static baking cleanly, and allows exact sculpting of the `Y = -5.5 m` river gorge and Hidden Cave alcove.

### 3. Static Environment & Instancing
- **Hero Assets (`Node3D` instances):** Place `AncientTreeA/B/C`, `BridgeStoneArched`, ruins, statues, and braziers as scene instances so `.tscn` updates propagate automatically.
- **High-Count Dressing (`MultiMeshInstance3D`):** Group `GrassClumpA/B/C`, `FernClumpA/B`, `BushForestA`, `BushBrambleB`, and small scatter rocks into **zone-partitioned `MultiMeshInstance3D` nodes** (one per zone, never one giant map-wide MultiMesh, so frustum culling and `visibility_range_end` work per zone).

### 4. Collision Requirements (Jolt Physics Layers)
Match `project.godot` `[layer_names]` from `documentation/technical/engine_baseline.md`:
- **Terrain quadrants, cliff walls, stone walls, pillars, bridge deck, statues:** `collision_layer = 65` (**Bit 1 `World` + Bit 7 `CameraOccluder`**) so both the player body and camera `SpringArm3D` collide cleanly.
- **Small knee-high rocks, low curb lips, foliage (`Grass`, `Fern`, `Bush`):** **No collision** on foliage; `collision_layer = 1` (`World` only, **NOT** Layer 7) on low rocks/crates so the camera `SpringArm3D` does not snap awkwardly over waist-high clutter.
- **Bridge Deck & Temple Stairs:** Use smooth ramp `ConvexPolygonShape3D` / `BoxShape3D` colliders (not jagged per-step stair geometry) so Jolt `CharacterBody3D` movement and `floor_snap_length = 0.25` stay jitter-free.
- **River Gorge Hazard:** Deep water volume (`Area3D`) below `Y = -6.0 m` to prevent players from walking out of bounds along the river bed.

### 5. `NavigationRegion3D` & `NavigationMesh` Considerations
- Wrap walkable playable zones (`01–06`) under a single `NavigationRegion3D` (or two regions linked across the bridge) baking from `World` static geometry (`parsed_geometry_type = Static Colliders`, `parsed_collision_mask = 1`).
- **Agent Parameters (matching `CorruptedWarrior` & `BrambleWarden`):**
  - `agent_radius = 0.65 m` (keeps enemies off tree trunks and pillar corners).
  - `agent_height = 2.6 m` (accommodates `BrambleWarden` `2.54 m` height).
  - `agent_max_climb = 0.45 m`, `agent_max_slope = 38.0°`.
- **Exclude:** Foliage, river water below `Y = -4.5 m`, and decorative outer cliffs from the navmesh bake group (`nav_source`).
- **Boss Arena Isolation:** Place a `NavigationObstacle3D` or separate `NavigationRegion3D` for `VV_BossArena.tscn` so camp/ruin enemies never path into the Boss Arena.

### 6. Spawn Locations & Scene Transitions
- **Player Spawn:** `Marker3D` named `PlayerSpawn` at `(0.0, 4.0, 102.0)`, `rotation_degrees = (0, 0, 0)` (facing `-Z` straight through the entrance archway).
- **Enemy Spawns:** Organize under `VerdantValeEncounters.tscn` as `Marker3D` nodes grouped by zone (`Zone02_Encounters`, `Zone03_BridgeAmbush`, `Zone04_Ruins`, `Zone05_Camp`, `Zone06_Boss`) with optional `Path3D` patrol splines for patrolling `CorruptedWarrior` instances.
- **Boss Arena Lock & Transition:**
  - `BossTriggerArea` (`Area3D`, `collision_mask = 2` [`Player`]) just inside the southern Boss Arena arch (`Z = -73.0`) activates the boss encounter and enables the `FogGate` (`StaticBody3D` Layer 1 + `VFX-ENV-001` visual).
  - `RegionExitTrigger` (`Area3D`, `collision_mask = 2` [`Player`]) inside **07. Exit Gate** (`X: 0.0, Y: +8.5, Z: -138.0`) emits a `region_transition_requested(target_region: StringName)` signal (ready for Phase 4/6 scene manager hookup).

### 7. Lighting & Performance Budget (RTX 4060 — 1080p @ 60 FPS)
- **Shadow-Casting Lights:** 1× `DirectionalLight3D` (`PSSM 4 Splits`) + **at most 2 simultaneous shadow-casting `OmniLight3D`s** (Zone 05 hero braziers/campfire); all other torches/braziers use `shadow_enabled = false`, `omni_range = 7.0–9.0 m`, `distance_fade_enabled = true` (`begin = 28 m`, `length = 10 m`).
- **Visibility Ranges:**
  - Grass `MultiMeshInstance3D`: `visibility_range_end = 42.0`, `visibility_range_end_margin = 6.0`, `visibility_range_fade_mode = Self`.
  - Ferns & Bushes `MultiMeshInstance3D`: `visibility_range_end = 65.0`, `margin = 8.0`.
  - Small props (`Crate`, `Barrel`, `Torch`): `visibility_range_end = 80.0`.
- **Occlusion Culling:** Bake `OccluderInstance3D` (`bake_mask` targeting terrain cliffs, ruin walls, and large rock formations) to cull Zone 04/05/06 geometry from Zone 01–03.
- **Frame & VRAM Targets:** Keep active draw calls `< 1,500`, total active triangles `< 1.8M` in view, and GPU frame time `< 14.0 ms` (headroom under 16.6 ms for Phase 4 combat VFX & AI).

---

## I. Level Design Concept Reference Prompts

> **CRITICAL CLASSIFICATION RULE (`AGENTS.md` Section 5.4):**
> Images generated from these prompts are **2D environmental concept art references only**. They are **NOT** 3D models, textures, or game-ready Godot assets.

### 1. Full Verdant Vale Environment Overview
```text
Photorealistic high-fantasy 3D action RPG environment concept art, sweeping high-altitude
establishing shot overlooking an ancient sunken enchanted forest valley called Verdant Vale.
Towering gnarled ancient oak trees with dense moss-draped canopies surround a winding misty
river gorge fed by a tall rocky waterfall, spanned by a weathered medieval arched stone bridge.
Further north through the valley stand crumbling mossy stone temple ruins, a torch-lit wooded
enemy camp with rising smoke, and a colossal ancient heart-tree rising behind a circular ruined
stone sanctuary arena, with distant misty mountain peaks beyond a northern stone gatehouse.
Late afternoon golden-hour sunlight breaking through cool post-rain mist, volumetric god-rays,
physically believable damp stone, wet granite, dark forest loam, and layered fern undergrowth.
Black Myth: Wukong and Elden Ring visual fidelity, Unreal/Vulkan PBR realism, cinematic wide-angle
composition, 16:9 aspect ratio, zero cartoon or anime stylization.
```

### 2. Forest Entrance (Zone 01)
```text
Photorealistic dark-fantasy 3D game environment concept art, eye-level third-person adventure
camera framing a weathered medieval stone archway at the entrance of an ancient forest valley.
Crumbling moss-covered ashlar stone pillars flank a sunken damp cobblestone road dissolving into
dark loamy forest soil, lined with wet granite boulders, lush sword ferns, and massive gnarled
oak trunks. A single iron standing brazier smolders beside smashed weathered wooden supply crates
and a half-buried rusted shield. Warm late-afternoon sunbeams pierce through a gap in the dense
overhead canopy into light ground mist, with the silhouette of a colossal distant ancient tree
visible far beyond the archway. Physically grounded PBR stone, bark, wood, and foliage detail,
Final Fantasy XVI and Elden Ring realism, zero stylized or plastic look.
```

### 3. Dense Forest Pathway (Zone 02)
```text
Photorealistic high-fantasy RPG environment concept art, grounded third-person perspective along
a winding forgotten forest trail beneath colossal ancient oak trees. Deeply furrowed mossy bark,
exposed gnarled roots crossing dark damp earth, dense layers of realistic ferns, brambles, and
wild grass bordering eroded stone wall stubs and a fallen fluted stone pillar. Beside the bend
sits a weathered moss-covered kneeling stone guardian statue illuminated by a narrow shaft of
golden afternoon sunlight cutting through cool emerald canopy shade and subtle drifting forest
mist. High-detail natural surface imperfections, realistic foliage translucency, Black Myth: Wukong
visual quality, cinematic depth, no cartoon or low-poly elements.
```

### 4. Ancient Stone Bridge & River Crossing (Zone 03)
```text
Photorealistic medieval dark-fantasy environment concept art, cinematic three-quarter view of a
weathered arched medieval stone bridge spanning a deep rocky forest river gorge. Damp dark
granite cliffs and plush moss-covered boulders line a fast-flowing clear mountain river fed by
a dramatic 14-meter waterfall cascading into a mist-filled plunge pool on the right, with a dark
hidden rocky cave opening partially veiled behind wet boulders and spray. Eroded stone parapets,
worn cobblestone bridge deck, and iron wall torches flank a ruined stone archway on the far bank.
Crisp late-afternoon sunlight catching wet stone speculars and water reflections, volumetric mist,
Elden Ring and Final Fantasy XVI photorealistic PBR material fidelity.
```

### 5. Ancient Ruined Temple (Zone 04)
```text
Photorealistic dark-fantasy action RPG environment concept art, wide interior-exterior view of an
abandoned medieval-fantasy forest temple courtyard reclaimed by nature. Fractured mossy ashlar
stone walls, intact and broken fluted stone columns, and cracked flagstones overgrown with ferns
and grass surround a raised stone dais holding a shattered mossy guardian statue. Massive ancient
tree roots pierce through collapsed stone arches while dramatic cathedral-like shafts of golden
late-afternoon sunlight slice through the open ruined roof into cool shadowed colonnades,
illuminating floating dust motes and flickering iron braziers. Rich stone erosion, crevice dirt,
and realistic moss distribution, Black Myth: Wukong and Elden Ring art direction, zero stylization.
```

### 6. Corrupted Enemy Camp (Zone 05)
```text
Photorealistic dark-fantasy 3D game environment concept art, moody dusk-lit clearing deep inside
an ancient shadowed forest occupied by a hostile medieval garrison camp. Jagged weathered timber
barricades, sharpened wooden stakes, tattered dark woven banners, stacked wooden crates and iron-banded
barrels surround a central stone campfire pit and flickering iron standing braziers built against
mossy ruined stone wall stubs. Dense dark ancient trees and wet granite embankments enclose the
clearing, creating stark warm-orange firelight pools against cool twilight-blue forest shadow and
drifting woodsmoke. Physically authentic charred wood, rusted forged iron, worn leather, and mud,
Elden Ring and Final Fantasy XVI realism, zero cartoon exaggeration.
```

### 7. Ancient Guardian Boss Arena (Zone 06)
```text
Photorealistic high-fantasy RPG boss arena concept art, dramatic wide-angle shot entering a vast
circular sunken stone sanctuary courtyard (44 meters wide) framed by weathered broken stone pillars,
crumbling parapet walls, and six burning iron braziers. At the far northern edge, a colossal
ancient gnarled heart-tree rises out of towering mossy granite cliffs, its twisted dark roots
cracking across the flat weathered flagstone combat floor. A dramatic shaft of golden late-afternoon
sunlight pours down through an open break in the forest canopy onto the arena center, illuminating
swirling low ground mist and subtle drifting golden-green forest spores. Monumental scale, clean
unobstructed combat floor, Black Myth: Wukong and Elden Ring photorealistic quality.
```
