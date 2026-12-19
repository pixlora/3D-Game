extends SceneTree
## Full input-driven route. Run at --fixed-fps 60 so movement and attack timings are reproducible.

const ROUTE: Array[Vector2] = [
	Vector2(0, 74), Vector2(2, 63), Vector2(4, 49), Vector2(11, 33),
	Vector2(11, 27), Vector2(22, 13), Vector2(22, -14), Vector2(7, -26),
	Vector2(0, -35), Vector2(-2, -55), Vector2(0, -75.5), Vector2(0, -81)
]

var game: MainController
var player: PlayerController
var level: VerdantValeLevel


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	game = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	game.ui.play_requested.emit()
	player = game.get_player()
	level = game.get_current_level() as VerdantValeLevel
	for tick: int in 24:
		await physics_frame
	for waypoint: Vector2 in ROUTE:
		if not await _walk(waypoint):
			quit(1)
			return
	Input.action_release(&"move_forward")
	Input.action_release(&"sprint")
	for frame: int in 1800:
		await physics_frame
		if level.guardian.hurtbox.health <= 0.0 or player.hurtbox.health <= 0.0:
			break
		if player.hurtbox.health <= 105 and player.combat.flask_charges > 0 and player.combat.heal_cooldown < 0.25:
			_press(&"heal")
			continue
		if not player.combat.target and frame % 5 == 0:
			_press(&"lock_target")
		if player.global_position.distance_to(level.guardian.global_position) < 3.13 and frame % 12 == 0:
			_press(&"attack_light")
	print("Player HP ", player.hurtbox.health, "   Guardian HP ", level.guardian.hurtbox.health)
	if player.hurtbox.health > 0 and level.guardian.hurtbox.health <= 0:
		await _walk(Vector2(0, -138))
	var won: bool = game.ui.page == GameInterface.Page.VICTORY
	print("VALE_ROUTE_PASS" if won else "VALE_ROUTE_FAILED")
	quit(0 if won else 1)


func _press(action: StringName) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventAction = InputEventAction.new()
		event.action = action
		event.pressed = pressed
		Input.parse_input_event(event)


func _walk(goal: Vector2) -> bool:
	Input.action_press(&"move_forward")
	if goal.y > 60:
		Input.action_press(&"sprint")
	else:
		Input.action_release(&"sprint")
	for frame: int in 1000:
		await physics_frame
		var diff: Vector2 = goal - Vector2(player.global_position.x, player.global_position.z)
		if frame % 10 == 0:
			_attack_guard()
		if paused:
			return game.ui.page == GameInterface.Page.VICTORY
		if diff.length() < 0.65:
			print("Reached ", goal)
			return true
		player.camera_rig.set_orbit_angles(atan2(-diff.x, -diff.y), -0.15)
	push_error("Blocked on route to %s at %s" % [goal, player.global_position])
	return false


func _attack_guard() -> void:
	for node: Node in get_nodes_in_group(&"vale_enemies"):
		var enemy: ValeEnemy = node as ValeEnemy
		var offset: Vector3 = enemy.global_position - player.global_position
		if enemy.active and not enemy.stats.boss and offset.length() < 2.6:
			if offset.normalized().dot(-player.camera_rig.get_yaw_basis().z) > 0.35:
				Input.action_release(&"sprint")
				_press(&"attack_light")
				break
