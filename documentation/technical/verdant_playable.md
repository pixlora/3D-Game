# Verdant Vale playable prototype

## Entry and ownership

Run the project with **F5**. Main instantiates Verdant Vale once and shows the entrance through the Vista camera. The UI keeps processing while the world is paused. Starting or resuming selects the third-person camera and captures the pointer. Retrying or returning to the title rebuilds the level and the player together, resetting the encounter, fog gates, patrols and supplies. The test gym and asset showcase remain available as development scenes.

The interface is in Indonesian. Esc pauses or backs out of a submenu. The settings screen saves master volume, mouse and stick sensitivity, and 3D resolution scale to `user://vale.cfg`. Session progress ends on restart, return to title or exit. The gold HUD marker gives a horizontal bearing and straight-line distance to the next landmark. It does not calculate a path around obstacles.

## Combat and traversal

- PlayerCombat owns action timing, stamina, a 400 ms input buffer, a two-hit light chain, heavy attacks, directional dodge, target selection and three healing charges. The player remains a single CharacterBody3D with one movement update per physics frame.
- PlayerAnimator layers the existing character clips over the locomotion tree. MeleeArc uses an Area3D for nearby candidates and applies a facing, reach and line-of-sight test during the active portion of the clip. Each victim can take one hit per swing. A swept arc approximates the blade path. WeaponData supplies greatsword damage, reach and stamina cost.
- Hurtbox owns health, poise and temporary invulnerability. EnemyStats resources tune each tier. ValeEnemy follows assigned patrols and the existing navigation regions, with line-of-sight detection, pursuit, return, hit reactions, stagger and death. AI is activated by the gameplay scene to preserve the showcase.
- The bridge collision ramps extend into the banks. A ramp connects the southern approach to the arena floor. The relic chest sits off the exit line. The Warden activates on entry and accelerates below half health. Defeating it releases both seals and lights the exit. The north gate completes the run.
- All four new sounds are original synthesized PCM audio. The canopy and cascade streams loop on Ambience. Swings and hits use spatial SFX. Dummy audio runs skip playback.

## Verification

Run from the repository root with Godot 4.7.2 stable.

```powershell
Godot_v4.7.2-stable_win64_console.exe --headless --path . --import
Godot_v4.7.2-stable_win64_console.exe --headless --fixed-fps 60 --path . --script tests/vale_playthrough.gd
Godot_v4.7.2-stable_win64_console.exe --headless --fixed-fps 60 --path . --script tests/vale_route.gd
```

The focused test passed 22 checks, including keyboard activation, clicking settings, pause, damage, dodge, lock-on, combo, arena triggers, victory, death and restart. It moves actors to isolate encounters and applies direct damage to exercise end states. The route test separately drove the player from spawn to victory with movement and combat actions and camera steering, without teleportation or injected damage. The final run ended with 130 player HP and zero boss HP. A separate two-process test in an isolated user folder verified all three settings persisted.

On the RTX 4060 Laptop GPU, Vulkan Forward+ at 1920 x 1080 with VSync off and default render scale, 50-frame samples after 35 warm-up frames measured 95 FPS at the title, 100 at spawn, 104 near the scout and 105 at the arena entrance. These short samples do not cover sustained play or worst-case frame times. The existing Vulkan shutdown warning about seven texture RIDs remains. Gamepad hardware and subjective audio balance were not tested.

## Scope

The Phase 4 main route is playable. Phase 5 includes the menus, HUD, environmental updates, audio and a mini-boss using the existing Bramble Warden rig. Bespoke boss art, remaining environment blockouts, final effect and sound polish, and broader playtesting remain open. Phase 6 regions, persistent progression, inventory, quests and save games are outside this build.

## File inventory

Paths are relative to the project root. Existing uncommitted tree, terrain, vegetation and texture work was retained. The material changes use the existing local `assets/textures/bark_ancient/fissures.res` detail texture. Keep the pre-existing local asset changes with the project when transferring it.

### Modified

- `README.md`, `project.godot`
- `assets/environment/verdant_vale/BridgeStoneArched.tscn`
- `materials/mat_boss_arena_flagstone.tres`, `materials/mat_env_rock_mossy.tres`, `materials/mat_stone_mossy.tres`
- `shaders/stone_moss_triplanar.gdshader`
- `scenes/main/Main.tscn`, `scenes/player/Player.tscn`, `scenes/enemies/BrambleWarden.tscn`, `scenes/enemies/CorruptedWarrior.tscn`
- Under `scenes/maps/verdant_vale/` the files are `VerdantVale.tscn`, `boss_arena/BossArena.tscn`, `enemies/VerdantEnemySpawns.tscn`, `lighting/VerdantValeLighting.tscn` and `props/ForestProps.tscn`.
- `scripts/levels/verdant_vale_level.gd`, `scripts/managers/main.gd`, `scripts/player/player_animator.gd`, `scripts/player/player_controller.gd`, `scripts/player/third_person_camera.gd`

### Added

Each new script and test includes its Godot `.uid` sidecar. Each new WAV and PNG includes its `.import` sidecar.

- `assets/audio/blade_swing.wav`, `assets/audio/steel_impact.wav`, `assets/audio/vale_canopy.wav`, `assets/audio/vale_cascade.wav`
- `resources/enemies/bramble_warden.tres`, `resources/enemies/corrupted_warrior.tres`, `resources/enemies/vale_guardian.tres`
- `scenes/maps/verdant_vale/architecture/PilgrimRoad.tscn`, `scenes/ui/GameInterface.tscn`
- `scripts/combat/hurtbox.gd`, `scripts/combat/melee_arc.gd`, `scripts/enemies/enemy_stats.gd`, `scripts/enemies/vale_enemy.gd`, `scripts/player/player_combat.gd`
- `scripts/ui/game_interface.gd`, `scripts/ui/menu_art.gd`, `scripts/ui/vale_hud.gd`
- `tests/vale_playthrough.gd`, `tests/vale_route.gd`
- `documentation/media/vale_title.png`, `documentation/media/vale_playing.png`, `documentation/technical/verdant_playable.md`
