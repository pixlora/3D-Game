extends SceneTree
## Run with Godot --headless --fixed-fps 60 --path . --script tests/vale_playthrough.gd

var failures: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)
	else:
		print("OK ", label)


func _frames(count: int) -> void:
	for tick: int in count:
		await physics_frame


func _tap(action: StringName) -> void:
	var event: InputEvent = InputMap.action_get_events(action)[0].duplicate()
	# Exercise the real project bindings, including GUI event consumption.
	event.pressed = true
	Input.parse_input_event(event)
	await _frames(2)
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	await _frames(1)


func _run() -> void:
	var main: MainController = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(main)
	await _frames(4)
	var ui: GameInterface = main.ui
	var vale: VerdantValeLevel = main.get_current_level() as VerdantValeLevel
	var player: PlayerController = main.get_player()
	_check(paused and vale != null and main.vista.current, "Title opens on Verdant Vale")
	_check(get_nodes_in_group(&"vale_enemies").size() == 14, "All authored encounters loaded")
	await _tap(&"ui_accept")
	await _frames(25)
	_check(not paused and player.is_on_floor() and player.camera_rig.camera.current, "Play starts at spawn")
	Input.action_press(&"move_forward")
	Input.action_press(&"sprint")
	await _frames(65)
	_check(player.global_position.z < 97.0 and player.combat.stamina < 99, "Sprint and stamina drain")
	await _tap(&"pause_game")
	var frozen: Vector3 = player.global_position
	await _frames(20)
	_check(paused and ui.page == GameInterface.Page.PAUSED and player.global_position == frozen, "Esc freezes movement")
	Input.action_release(&"move_forward")
	Input.action_release(&"sprint")
	var options: Button = ui.choices.get_child(1) as Button
	for pressed: bool in [true, false]:
		var click: InputEventMouseButton = InputEventMouseButton.new()
		click.position = options.get_global_rect().get_center()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = pressed
		root.push_input(click, true)
	_check(ui.page == GameInterface.Page.OPTIONS and paused, "Settings keep world paused")
	await _tap(&"pause_game")
	await _tap(&"pause_game")
	await _frames(90)
	_check(not paused and player.combat.stamina >= 99, "Resume and stamina recovery")
	await _tap(&"dodge")
	await _frames(9)
	_check(player.hurtbox.invulnerable and not player.hurtbox.receive_hit(10, 10), "Dodge invulnerability")
	await _frames(65)
	_check(not player.hurtbox.invulnerable, "Dodge protection ends")
	var scout: ValeEnemy = vale.find_child("CW_Z02_Scout", true, false) as ValeEnemy
	player.align_to_spawn_transform(Transform3D(Basis.IDENTITY, scout.global_position + Vector3(0, 0.5, 3.2)))
	await _frames(23)
	await _tap(&"lock_target")
	_check(player.combat.target == scout, "Lock on to patrol")
	await _frames(100)
	_check(player.hurtbox.health < player.hurtbox.max_health, "Scout chases and hits hero")
	await _frames(23)
	await _tap(&"attack_light")
	await _frames(25)
	_check(scout.hurtbox.health == 46, "Light swing registers once")
	await _tap(&"attack_light")
	await _frames(50)
	_check(scout.state == ValeEnemy.State.DEAD and not player.combat.target, "Buffered second strike kills and releases target")
	var boss: ValeEnemy = vale.guardian
	_check(not boss.active and not boss.hurtbox.receive_hit(100, 10), "Boss protected before entrance")
	player.align_to_spawn_transform(Transform3D(Basis.IDENTITY, Vector3(0, 4.4, -75.5)))
	await _frames(14)
	_check(vale.is_boss_encounter_active() and boss.active and vale.get_boss_fog_gate().is_sealed(), "Arena seals on entry")
	await _frames(395)
	print("Boss distance ", player.global_position.distance_to(boss.global_position), " hero ", player.global_position, " boss ", boss.global_position)
	_check(player.global_position.distance_to(boss.global_position) < 3.3, "Guardian traverses arena navigation")
	player.align_to_spawn_transform(Transform3D(Basis.IDENTITY, boss.global_position + Vector3(0, 0.2, 1.9)))
	await _frames(20)
	await _tap(&"attack_heavy")
	await _frames(42)
	_check(boss.hurtbox.health == 416.5, "Heavy damage uses WeaponData")
	boss.hurtbox.receive_hit(500, 200)
	await _frames(4)
	_check(not vale.is_boss_encounter_active() and not vale.get_boss_fog_gate().is_sealed(), "Guardian death clears fog")
	player.align_to_spawn_transform(Transform3D(Basis.IDENTITY, Vector3(0, 8.5, -138)))
	await _frames(6)
	_check(paused and ui.page == GameInterface.Page.VICTORY, "Exit triggers victory")
	ui.retry_requested.emit()
	await _frames(15)
	player = main.get_player()
	_check(not paused and player.hurtbox.health == 180 and get_nodes_in_group(&"vale_enemies").size() == 14, "Retry resets actors")
	player.hurtbox.receive_hit(200, 100)
	await _frames(65)
	_check(paused and ui.page == GameInterface.Page.DEFEAT, "Death screen after animation")
	ui.return_requested.emit()
	await _frames(5)
	_check(paused and main.vista.current and ui.page == GameInterface.Page.TITLE, "Return to title")
	print("VALE_TEST_FAILURES ", failures)
	quit(1 if failures else 0)
