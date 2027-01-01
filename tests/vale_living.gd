extends SceneTree
## Exercise the real bone modifier and sound cues, including with the Dummy driver.

const Soundscape = preload("res://scripts/levels/vale_soundscape.gd")
var _hero_steps: int = 0
var _steps: int = 0
var _alerts: int = 0
var _knee_min: float = INF
var _knee_max: float = -INF
var _failed: bool = false


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if ok:
		print("OK ", label)
	else:
		push_error(label)
		_failed = true


func _run() -> void:
	var game: MainController = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	game.ui.play_requested.emit()
	var level: VerdantValeLevel = game.get_current_level() as VerdantValeLevel
	var grove: Node = level.find_child("TrailGrove", true, false)
	var count: int = 0
	for group: Node in grove.find_children("*", "MultiMeshInstance3D", false, false):
		count += (group as MultiMeshInstance3D).multimesh.instance_count
	_check(count > 7500 and grove.find_children("*", "StaticBody3D", false, false).size() >= 24, "Grove and understory loaded")
	var sound: Soundscape = level.get_node_or_null("ValeSoundscape") as Soundscape
	if not sound:
		sound = Soundscape.new()
		level.add_child(sound)
	var scout: ValeEnemy = game.find_child("CW_Z02_Scout", true, false) as ValeEnemy
	scout.footfall.connect(func() -> void: _steps += 1)
	scout.alerted.connect(func() -> void: _alerts += 1)
	var rig: Skeleton3D = scout.find_child("Skeleton3D", true, false) as Skeleton3D
	var knee: int = rig.find_bone("LowerLeg.L")
	var motion: SkeletonModifier3D = rig.find_children("*", "SkeletonModifier3D", false, false)[0] as SkeletonModifier3D
	motion.modification_processed.connect(func() -> void:
		var angle: float = rig.get_bone_pose_rotation(knee).angle_to(rig.get_bone_rest(knee).basis.get_rotation_quaternion())
		_knee_min = minf(_knee_min, angle)
		_knee_max = maxf(_knee_max, angle)
	)
	var player: PlayerController = game.get_player()
	sound.cue_requested.connect(func(clip: AudioStream, at: Vector3) -> void:
		if clip in Soundscape._steps and at.distance_to(player.global_position) < 0.4:
			_hero_steps += 1
	)
	Input.action_press(&"move_forward")
	for tick: int in 150:
		await physics_frame
	Input.action_release(&"move_forward")
	_check(_hero_steps >= 3, "Player movement requests ground contacts")
	_check(sound._hero == player and sound._last_perch >= 0, "Bird call scheduled near the player")
	_check(_steps >= 2 and _knee_max - _knee_min > 0.15, "Patrol bends the knee and emits footsteps")
	for clip: AudioStreamWAV in Soundscape._calls + Soundscape._steps + [Soundscape._growl]:
		var pcm: PackedByteArray = clip.data
		var peak: int = 0
		for i: int in range(0, pcm.size(), 2):
			peak = maxi(peak, absi(pcm.decode_s16(i)))
		_check(peak > 2000 and peak < 32767, "Non-silent cue below clipping")
	player.align_to_spawn_transform(Transform3D(Basis.IDENTITY, scout.global_position + Vector3(0, 0.3, 3.5)))
	for tick: int in 90:
		await physics_frame
	_check(_alerts == 1, "One alert per pursuit")
	scout.hurtbox.receive_hit(500.0, 200.0)
	_check(not motion.active and scout.state == ValeEnemy.State.DEAD, "Death returns control to authored clip")
	print("VALE_LIVING_PASS" if not _failed else "VALE_LIVING_FAILED")
	quit(1 if _failed else 0)
