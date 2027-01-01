extends SceneTree
## Godot --headless --fixed-fps 60 --path . --script tests/vale_footwork.gd

var failures: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _check(result: bool, label: String) -> void:
	if result:
		print("OK ", label)
	else:
		failures += 1
		push_error(label)


func _wait(ticks: int) -> void:
	for frame: int in ticks:
		await physics_frame


func _tap(action: StringName) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventAction = InputEventAction.new()
		event.action = action
		event.pressed = pressed
		Input.parse_input_event(event)


func _run() -> void:
	var game: MainController = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	game.ui.play_requested.emit()
	var player: PlayerController = game.get_player()
	var combat: PlayerCombat = player.combat
	var animator: PlayerAnimator = combat.animator
	await _wait(30)

	Input.action_press(&"move_forward")
	await _wait(25)
	_check(animator.get_active_clip() == &"Run" and animator.get_time_scale() > 1.5, "Run reaches stride cadence")
	Input.action_release(&"move_forward")
	Input.action_press(&"move_back")
	await _wait(10)
	_check(player.velocity.z > 0.5, "Reversal brakes and changes direction")
	Input.action_release(&"move_back")
	await _wait(20)
	_check(player.get_horizontal_speed() < 0.05, "No slide after stop")
	_tap(&"jump")
	await _wait(10)
	_check(not player.is_on_floor() and player.velocity.y > 0, "Jump launches")
	await _wait(55)
	_check(player.is_on_floor(), "Ground recovered after jump")

	# Keep the scout stationary for repeatable angle and distance checks.
	var scout: ValeEnemy = game.find_child("CW_Z02_Scout", true, false) as ValeEnemy
	scout.set_physics_process(false)
	player.align_to_spawn_transform(Transform3D(Basis.IDENTITY, scout.global_position + Vector3(0, 0.3, 4)))
	await _wait(18)
	_tap(&"lock_target")
	await _wait(18)
	_check(combat.target == scout and animator.get_active_clip() == &"CombatIdle", "Lock raises guard automatically")
	var distance: float = player.global_position.distance_to(scout.global_position)
	Input.action_press(&"move_right")
	Input.action_press(&"sprint")
	await _wait(35)
	_check(animator.get_active_clip() == &"CombatStrafeRight" and player.get_horizontal_speed() <= 1.69, "Guarded sidestep uses the strafe gait")
	_check(absf(distance - player.global_position.distance_to(scout.global_position)) < 0.15, "Strafe maintains radius")
	_check(combat.stamina == combat.max_stamina, "No sprint charge for sidestepping")
	_tap(&"dodge")
	await _wait(13)
	_check(player.hurtbox.invulnerable and -player.visual_root.global_basis.z.dot(combat.facing()) > 0.95, "Lateral dodge keeps guard on target")
	Input.action_release(&"move_right")
	Input.action_release(&"sprint")
	await _wait(50)
	distance = player.global_position.distance_to(scout.global_position)
	_tap(&"dodge")
	await _wait(48)
	_check(player.global_position.distance_to(scout.global_position) > distance + 2.6, "Neutral locked dodge creates distance")
	_tap(&"lock_target")
	await _wait(20)
	_check(not player.is_combat_stance() and not player.combat_stance_enabled, "Unlock restores exploration stance")

	player.align_to_spawn_transform(Transform3D(Basis.IDENTITY, scout.global_position + Vector3(0, 0.3, 2.1)))
	await _wait(85)
	_tap(&"attack_light")
	await _wait(11)
	_check(scout.hurtbox.health == scout.stats.health, "Wind-up has no damage")
	var pause_ticks: int = 0
	for tick: int in 15:
		await physics_frame
		if combat.is_in_hit_pause():
			pause_ticks += 1
	_check(pause_ticks > 0 and scout.hurtbox.health == 46.0, "Contact pauses the pose and hits once")
	_tap(&"dodge")
	_tap(&"attack_light")
	await _wait(16)
	_check(combat.state == PlayerCombat.State.DODGE, "Buffered dodge takes priority at recovery")
	await _wait(50)
	player.hurtbox.receive_hit(1.0, 1.0)
	_check(combat.state == PlayerCombat.State.FREE, "Minor hit leaves footwork available")
	player.hurtbox.receive_hit(1.0, player.hurtbox.max_poise)
	_check(combat.state == PlayerCombat.State.STAGGER, "Poise break staggers")
	print("VALE_FOOTWORK_FAILURES ", failures)
	quit(1 if failures else 0)
