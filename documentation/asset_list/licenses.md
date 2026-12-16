# AETHERION — Asset Licenses & Provenance

Every asset integrated into `assets/` must be tracked here before entering production scenes (`AGENTS.md` Section 5.5).

| Asset Path | Asset Type | Author / Source | License | Attribution / Notes |
|---|---|---|---|---|
| `assets/characters/player_proxy/player_proxy.glb` | Phase 1 Character Proxy | Project Original (Blender 5.3) | Project Original | Phase 1 armored warrior stand-in (1.81 m tall, base at y=0, facing -Z). |
| `assets/environment/test_gym/stone_pillar.glb` | Phase 1 Column Prop | Project Original (Blender 5.3) | Project Original | Phase 1 weathered stone pillar (4.20 m tall, base at y=0). |
| `assets/characters/hero_warrior/hero_warrior.glb` | Rigged Hero Character | User-Provided Sculpt (`charAssets/char.glb`) + Project Rig/Cloth (Blender 5.3) | Project / Operator Supplied | Clean sculpted warrior protagonist (1.82 m, 46 bones incl. 19 cloth bones + sockets, 5 PBR material slots, 14 clips + RESET). |
| `assets/weapons/greatsword/greatsword.glb` | Hero Weapon | Project Original (Blender 5.3) | Project Original | Gothic two-handed medieval greatsword with flared parrying lugs and fuller ridge (1.525 m length, grip pivot at origin). |
| `charAssets/char.glb`, `charAssets/mainchar.jpeg` | Hero Sculpt Source & Concept | Operator Supplied | Project / Operator Supplied | Source sculpted warrior mesh and visual reference used for `CHR-PLR-001` and `WPN-SWD-001`. |
| `assets/weapons/longsword/longsword_knight.glb` | Hero / Knight Weapon | Project Original (Blender 5.3) | Project Original | Phase 2 knight's longsword (1.12 m length, grip pivot at origin). |
| `assets/characters/corrupted_warrior/corrupted_warrior.glb` | Rigged Basic Enemy | Project Original (Blender 5.3) | Project Original | Phase 2 rigged/animated corrupted forest warrior (1.99 m, 30 bones, 8 clips). |
| `assets/characters/enemy_bramble_warden/enemy_bramble_warden.glb` | Rigged Elite Enemy | Project Original (Blender 5.3) | Project Original | Phase 2 towering Bramble-Bound Warden (2.54 m, 30 bones, root antlers, halberd, 7 clips). |
| `assets/environment/verdant_vale/ancient_tree_*.glb` | Large Ancient Trees (A/B/C) | Project Original (Blender 5.3) | Project Original | 3 variants with wind vertex colors and oak foliage cards, grounded at y=0. |
| `assets/environment/verdant_vale/small_tree_*.glb` | Small Forest Trees (A/B/C) | Project Original (Blender 5.3) | Project Original | 3 woodland mid-story tree variants with wind vertex colors, grounded at y=0. |
| `assets/environment/verdant_vale/fern_clump_*.glb`, `bush_*.glb` | Forest Undergrowth (4 variants) | Project Original (Blender 5.3) | Project Original | Curved frond/shrub foliage cards with wind vertex colors, grounded at y=0. |
| `assets/environment/verdant_vale/grass_clump_*.glb` | Forest Grass Clumps (A/B/C) | Project Original (Blender 5.3) | Project Original | MultiMesh-ready curved blade clumps with upward normals and wind vertex colors. |
| `assets/environment/verdant_vale/mossy_boulder_*.glb`, `rock_granite_*.glb` | Rocks & Mossy Boulders (7 variants) | Project Original (Blender 5.3) | Project Original | Fractured granite and world-up mossy boulders/slabs, grounded at y=0. |
| `assets/environment/verdant_vale/ruin_*.glb` | Modular Ruins Kit (7 pieces) | Project Original (Blender 5.3) | Project Original | Broken/intact/corner/parapet walls, archway, intact/broken/fallen pillars. |
| `assets/environment/verdant_vale/statue_*.glb` | Ancient Broken Statues (2 variants) | Project Original (Blender 5.3) | Project Original | Weathered headless guardian statue and mossy kneeling sage statue. |
| `assets/environment/verdant_vale/bridge_stone_arched.glb` | Arched Stone Bridge | Project Original (Blender 5.3) | Project Original | 14.3 m span arched medieval stone bridge with 4.0 m walkable deck. |
| `assets/environment/verdant_vale/gate_ancient_ruined.glb` | Ancient Ruined Gatehouse | Project Original (Blender 5.3) | Project Original | 7.38 m tall monumental stone gatehouse with iron portcullis teeth. |
| `assets/environment/props/*.glb` | Props (Crate, Chest, Barrel, Torch, Brazier) | Project Original (Blender 5.3) | Project Original | 5 medieval wood/forged-iron dressing and lighting props. |
| `assets/textures/{stone_ruins,bark_ancient,foliage_oak,foliage_verdant,soil_forest,rock_mossy,metal_steel_worn,wood_aged,leather_worn,cloth_linen}/*.png` | PBR Texture Sets (1K) | Project Original (Procedural) | Project Original | 10 seamless Albedo (sRGB), OpenGL +Y Normal, and packed linear ORM sets. |
| `assets/vfx/fire/*.png` | Torch Fire & Ember Sprites | Project Original (Procedural) | Project Original | 4x4 fire flipbook (1024x1024) and soft radial ember sprite (256x256). |
| `shaders/{terrain_verdant_splat,water_river_pbr,water_waterfall_pbr,boss_fog_gate}.gdshader` | Phase 3 Terrain, Water & Boss Gate Shaders | Project Original (GDScript/Shader) | Project Original | Custom Forward+ spatial shaders for 4-channel terrain splat, river refraction/foam, waterfall sheet, and boss mist wall. |
| `materials/{mat_terrain_verdant,mat_water_river,mat_water_waterfall,mat_boss_fog_gate,mat_boss_arena_flagstone}.tres` | Phase 3 Shared Environment Materials | Project Original | Project Original | Shared material instances driving Verdant Vale terrain, river/waterfall, boss arena flagstone, and barrier. |
| `scenes/vfx/{WaterfallMist,ForestSpores,BossFogGate}.tscn` | Phase 3 Atmospheric VFX | Project Original (Godot 4.7) | Project Original | GPUParticles3D mist/spore emitters and BossFogGate toggleable encounter barrier. |
| `scenes/maps/verdant_vale/terrain/meshes/*.res` | Procedural Heightfield & Water Meshes | Project Original (Godot SurfaceTool) | Project Original | Temporary Phase 3 terrain quadrants/colliders (`vv_terrain_*`), river ribbon, and waterfall sheet meshes pending bespoke Blender sculpts. |
