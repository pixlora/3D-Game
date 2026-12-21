extends SceneTree
## Run with Godot --headless --fixed-fps 60 --path . --script tests/graphics_ui.gd
## Exercises the "Grafis" menu page (navigation, row input, refresh, Esc, defaults).
## Uses a temporary config file, so the player's real user://vale.cfg is never written.

const TEST_CONFIG: String = "user://graphics_ui_test.cfg"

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
	event.pressed = true
	Input.parse_input_event(event)
	await _frames(2)
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	await _frames(1)


func _press_action(button: Button, action: StringName) -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = true
	button.gui_input.emit(event)


func _find_button(parent: Node, caption: String) -> Button:
	for node: Node in parent.find_children("*", "Button", true, false):
		var button: Button = node as Button
		if button.text == caption:
			return button
	return null


func _value_of(button: Button) -> String:
	for child: Node in button.get_children():
		if child is Label:
			return (child as Label).text
	return ""


func _find_page(ui: GameInterface) -> GraphicsPage:
	for child: Node in ui.choices.get_children():
		if child is GraphicsPage:
			return child as GraphicsPage
	return null


func _run() -> void:
	var gfx: GraphicsSettingsManager = root.get_node_or_null("GraphicsSettings") as GraphicsSettingsManager
	_check(gfx != null, "GraphicsSettings autoload present")
	if not gfx:
		quit(1)
		return
	gfx.set_config_path_for_test(TEST_CONFIG)
	gfx.apply_preset(&"high", false)

	var main: MainController = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(main)
	await _frames(4)
	var ui: GameInterface = main.ui

	# Title menu: Pengaturan stays at index 1 (vale_playthrough clicks it), Grafis follows.
	_check((ui.choices.get_child(1) as Button).text == "Pengaturan", "Pengaturan keeps index 1")
	var graphics_entry: Button = ui.choices.get_child(2) as Button
	_check(graphics_entry != null and graphics_entry.text == "Grafis", "Title menu offers Grafis")
	graphics_entry.pressed.emit()
	await _frames(2)
	_check(ui.page == GameInterface.Page.GRAPHICS and paused, "Grafis page opens and keeps the world paused")

	var page: GraphicsPage = _find_page(ui)
	_check(page != null, "Grafis page is built")
	_check(_find_button(ui.choices, "Kembalikan Default") != null and _find_button(ui.choices, "Kembali") != null, "Reset and back buttons exist")
	_check(root.get_viewport().gui_get_focus_owner() == page.get_first_focus(), "First graphics row takes focus")

	var preset_row: Button = page.get_first_focus() as Button
	_check(_value_of(preset_row).contains("Tinggi"), "Preset row shows Tinggi")
	_press_action(preset_row, &"ui_left")
	await _frames(2)
	_check(gfx.get_preset_mode() == &"medium" and is_equal_approx(root.scaling_3d_scale, 0.85), "Left arrow applies the Sedang preset")
	_check(_value_of(preset_row).contains("Sedang"), "Preset row label refreshes")
	var scale_row: Button = _find_button(page, "Skala render 3D")
	_check(_value_of(scale_row).contains("85%"), "Preset change refreshes other rows")

	# A manual change flips the preset to Kustom.
	var shadow_row: Button = _find_button(page, "Kualitas bayangan")
	_press_action(shadow_row, &"ui_left")
	await _frames(2)
	_check(gfx.get_preset_mode() == &"custom" and _value_of(preset_row).contains("Kustom"), "Manual change switches to Kustom")
	_check(int(gfx.get_setting("shadow_quality", -1)) == 2, "Shadow row steps one tier down")

	# Arrow keys clamp at the ends; Enter wraps around.
	var fps_row: Button = _find_button(page, "Batas FPS")
	for step: int in 6:
		_press_action(fps_row, &"ui_right")
	_check(int(gfx.get_setting("fps_limit", -1)) == 0 and _value_of(fps_row).contains("Tanpa batas"), "Right arrow clamps at the last option")
	fps_row.pressed.emit()
	_check(int(gfx.get_setting("fps_limit", -1)) == 30, "Activating the last option wraps to the first")

	# Dynamic resolution rows are disabled until the toggle is on.
	var dynamic_min: Button = _find_button(page, "Skala dinamis minimum")
	_check(dynamic_min.disabled, "Dynamic resolution limits start disabled")
	_press_action(_find_button(page, "Resolusi dinamis"), &"ui_right")
	_check(not dynamic_min.disabled, "Dynamic resolution limits enable with the toggle")

	# Esc returns to the parent menu; defaults restore from the page itself.
	await _tap(&"ui_cancel")
	await _frames(2)
	_check(ui.page == GameInterface.Page.TITLE, "Esc leaves the Grafis page")
	ui.show_page(GameInterface.Page.GRAPHICS)
	await _frames(2)
	page = _find_page(ui)
	_find_button(ui.choices, "Kembalikan Default").pressed.emit()
	await _frames(2)
	_check(gfx.get_preset_mode() == &"auto", "Kembalikan Default restores Otomatis")
	_check(not bool(gfx.get_setting("dynamic_resolution_enabled", true)), "Kembalikan Default clears manual changes")
	_find_button(ui.choices, "Kembali").pressed.emit()
	await _frames(2)
	_check(ui.page == GameInterface.Page.TITLE, "Kembali returns to the title menu")

	gfx.reset_config_path()
	if FileAccess.file_exists(TEST_CONFIG):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_CONFIG))
	print("GRAPHICS_UI_FAILURES ", failures)
	quit(1 if failures > 0 else 0)
