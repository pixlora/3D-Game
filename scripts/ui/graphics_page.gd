class_name GraphicsPage
extends ScrollContainer
## Scrollable "Grafis" page hosted by GameInterface.
## Every row is index-based and reads its value from GraphicsSettings, so picking
## a preset (or restoring defaults) refreshes all other rows through settings_changed.
## UI captions are Indonesian, like the rest of GameInterface.

signal restart_requested

const ROW_HEIGHT: float = 50.0
const FONT_SIZE: int = 24
const PAGE_WIDTH: float = 800.0
const PAGE_HEIGHT: float = 380.0
const GOLD: Color = Color("edd19a")
const OFF_ON: Array[String] = ["Mati", "Hidup"]
const BOOLS: Array = [false, true]

## One option row: a button whose right-aligned value label shows the current choice.
class Row extends RefCounted:
	var button: Button
	var value_label: Label
	var labels: Array[String] = []
	var getter: Callable
	var setter: Callable
	var enabled: Callable
	var display: Callable

var _face: Font
var _list: VBoxContainer = VBoxContainer.new()
var _rows: Array[Row] = []
var _restart_button: Button
var _gfx: GraphicsSettingsManager


## Must be called once, before the node enters the tree.
func setup(face: Font) -> void:
	# The autoload is looked up by path (project convention) so the page also
	# works in tests that run without it; the page stays empty in that case.
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree:
		_gfx = tree.root.get_node_or_null("GraphicsSettings") as GraphicsSettingsManager
	if not _gfx:
		push_warning("GraphicsSettings autoload not found; graphics page is empty.")
		return
	_face = face
	custom_minimum_size = Vector2(PAGE_WIDTH, PAGE_HEIGHT)
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	follow_focus = true
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override(&"separation", 6)
	add_child(_list)
	_build()
	refresh()
	_gfx.settings_changed.connect(refresh)


func restore_defaults() -> void:
	if _gfx:
		_gfx.restore_defaults()


func restart_with_renderer() -> void:
	if _gfx:
		_gfx.restart_with_configured_renderer()


func get_first_focus() -> Control:
	return _rows[0].button if not _rows.is_empty() else null


func get_last_focus() -> Control:
	return _rows[_rows.size() - 1].button if not _rows.is_empty() else null


func refresh() -> void:
	for row: Row in _rows:
		var is_enabled: bool = not row.enabled.is_valid() or bool(row.enabled.call())
		row.button.disabled = not is_enabled
		var index: int = int(row.getter.call())
		var text: String = "Kustom"
		if not is_enabled:
			text = "Tidak tersedia"
		elif row.display.is_valid():
			text = str(row.display.call())
		elif index >= 0 and index < row.labels.size():
			text = row.labels[index]
		row.value_label.text = "‹  %s  ›" % text if is_enabled else text
	if is_instance_valid(_restart_button):
		_restart_button.visible = _gfx.requires_renderer_restart()


func _build() -> void:
	var scales: Array = _steps(0.60, 1.00, 0.05)
	var scale_labels: Array[String] = _percent_labels(scales)

	_section("Dasar")
	var preset_ids: Array[StringName] = []
	var preset_labels: Array[String] = []
	for preset_id: StringName in GraphicsSettingsManager.PRESET_ORDER:
		if preset_id == GraphicsSettingsManager.PRESET_CUSTOM:
			continue
		preset_ids.append(preset_id)
		preset_labels.append(_gfx.get_preset_label(preset_id))
	_add_row("Preset kualitas", preset_labels,
		func() -> int: return preset_ids.find(_gfx.get_preset_mode()),
		func(index: int) -> void: _gfx.apply_preset(preset_ids[index]),
		Callable(),
		func() -> String: return _gfx.get_active_preset_label())
	var renderer_ids: Array[StringName] = GraphicsSettingsManager.RENDERERS
	var renderer_labels: Array[String] = []
	for renderer_id: StringName in renderer_ids:
		renderer_labels.append(_gfx.get_renderer_label(renderer_id))
	_add_row("Renderer (perlu restart)", renderer_labels,
		func() -> int: return renderer_ids.find(_gfx.get_selected_renderer()),
		func(index: int) -> void: _gfx.set_selected_renderer(renderer_ids[index]))
	_restart_button = Button.new()
	_restart_button.text = "Terapkan renderer dan mulai ulang"
	MenuArt.style_button(_restart_button, _face, ROW_HEIGHT, FONT_SIZE)
	_restart_button.pressed.connect(restart_requested.emit)
	_list.add_child(_restart_button)

	_section("Resolusi dan frame")
	_add_setting("Skala render 3D", "render_scale", scale_labels, scales)
	_add_row("Mode upscaling", GraphicsSettingsManager.UPSCALING_LABELS,
		func() -> int: return _nearest_index([0, 1, 2], _gfx.get_setting("upscaling_mode", 0)),
		_set_upscaling_mode,
		func() -> bool: return _gfx.is_upscaling_mode_supported(Viewport.SCALING_3D_MODE_FSR))
	_add_setting("Batas FPS", "fps_limit", ["30", "45", "60", "Tanpa batas"], GraphicsSettingsManager.FPS_LIMIT_CHOICES)
	_add_setting("VSync", "vsync_mode", OFF_ON, [0, 1])
	_add_setting("Resolusi dinamis", "dynamic_resolution_enabled", OFF_ON, BOOLS)
	var dynamic_on: Callable = func() -> bool: return bool(_gfx.get_setting("dynamic_resolution_enabled", false))
	_add_setting("Skala dinamis minimum", "dynamic_resolution_min_scale", scale_labels, scales, dynamic_on)
	_add_setting("Skala dinamis maksimum", "dynamic_resolution_max_scale", scale_labels, scales, dynamic_on)

	_section("Bayangan")
	_add_row("Kualitas bayangan", GraphicsSettingsManager.SHADOW_TIER_LABELS,
		func() -> int: return int(_gfx.get_setting("shadow_quality", 4)),
		func(tier: int) -> void: _gfx.apply_shadow_tier(tier))

	_section("Detail dunia")
	var range_values: Array = _steps(0.35, 1.00, 0.05)
	_add_setting("Jarak pandang", "visibility_range_scale", _percent_labels(range_values), range_values)
	_add_setting("Detail model (LOD)", "mesh_lod_threshold",
		["Terbaik (1.0)", "2.0", "3.0", "4.0", "6.0", "Terendah (8.0)"], [1.0, 2.0, 3.0, 4.0, 6.0, 8.0])
	var vegetation_values: Array = _steps(0.15, 1.00, 0.05)
	_add_setting("Kepadatan vegetasi", "vegetation_density", _percent_labels(vegetation_values), vegetation_values)
	_add_setting("Anti-aliasing MSAA", "msaa_3d", ["Mati", "2x", "4x"], [0, 1, 2])
	_add_setting("Anti-aliasing FXAA", "fxaa_enabled", OFF_ON, BOOLS,
		func() -> bool: return _gfx.is_fxaa_supported())
	_add_setting("Filter anisotropik", "anisotropy_level", ["Mati", "2x", "4x", "8x", "16x"], [0, 1, 2, 3, 4])
	var particle_values: Array = _steps(0.10, 1.00, 0.05)
	_add_setting("Jumlah partikel", "particle_amount_ratio", _percent_labels(particle_values), particle_values)

	_section("Efek visual")
	_add_setting("SSAO (oklusi ambien)", "ssao_enabled", OFF_ON, BOOLS,
		func() -> bool: return _gfx.is_ssao_supported())
	_add_setting("SSR (pantulan layar)", "ssr_enabled", OFF_ON, BOOLS,
		func() -> bool: return _gfx.is_ssr_supported())
	_add_setting("Glow", "glow_enabled", OFF_ON, BOOLS)
	_add_setting("Kabut jarak", "fog_enabled", OFF_ON, BOOLS)
	_add_setting("Kabut volumetrik", "volumetric_fog_enabled", OFF_ON, BOOLS,
		func() -> bool: return _gfx.is_volumetric_fog_supported())
	_add_setting("Volume kabut lokal", "fog_volumes_enabled", OFF_ON, BOOLS,
		func() -> bool: return _gfx.is_volumetric_fog_supported())
	_add_setting("Reflection probe", "reflection_probes_enabled", OFF_ON, BOOLS)
	_add_setting("Lampu obor", "local_lights_enabled", OFF_ON, BOOLS)

	_section("Material dan karakter")
	_add_setting("Material ringan (hemat memori)", "use_low_end_shaders", OFF_ON, BOOLS)
	_add_setting("Simulasi kain pahlawan", "cloth_enabled", OFF_ON, BOOLS)
	_add_setting("Foot IK", "foot_ik_enabled", OFF_ON, BOOLS)

	_section("Lainnya")
	_add_row("Overlay FPS (F3)", OFF_ON,
		func() -> int: return 1 if _gfx.get_show_fps_overlay() else 0,
		func(index: int) -> void: _gfx.set_show_fps_overlay(index == 1))


func _section(caption: String) -> void:
	var label: Label = Label.new()
	label.text = caption.to_upper()
	label.custom_minimum_size.y = 46.0
	label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	label.add_theme_font_size_override(&"font_size", 17)
	label.add_theme_color_override(&"font_color", Color(GOLD, 0.62))
	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override(&"margin_left", 58)
	margin.add_child(label)
	_list.add_child(margin)


## Row backed by a numeric/bool key in GraphicsSettings; `values` maps 1:1 to `labels`.
func _add_setting(caption: String, key: String, labels: Array[String], values: Array, enabled: Callable = Callable()) -> void:
	_add_row(caption, labels,
		func() -> int: return _nearest_index(values, _gfx.get_setting(key, values[0])),
		func(index: int) -> void: _gfx.set_setting(key, values[index]),
		enabled)


func _add_row(caption: String, labels: Array[String], getter: Callable, setter: Callable, enabled: Callable = Callable(), display: Callable = Callable()) -> void:
	var row: Row = Row.new()
	row.labels = labels
	row.getter = getter
	row.setter = setter
	row.enabled = enabled
	row.display = display
	row.button = Button.new()
	row.button.text = caption
	MenuArt.style_button(row.button, _face, ROW_HEIGHT, FONT_SIZE)
	row.button.pressed.connect(_cycle.bind(row, 1, true))
	row.button.gui_input.connect(_on_row_input.bind(row))
	row.value_label = Label.new()
	row.value_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.value_label.offset_right = -22.0
	row.value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.value_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.value_label.add_theme_font_override(&"font", _face)
	row.value_label.add_theme_font_size_override(&"font_size", FONT_SIZE - 3)
	row.value_label.add_theme_color_override(&"font_color", GOLD)
	row.button.add_child(row.value_label)
	_list.add_child(row.button)
	_rows.append(row)


func _set_upscaling_mode(mode: int) -> void:
	if _gfx.is_upscaling_mode_supported(mode):
		_gfx.set_setting("upscaling_mode", mode)


func _on_row_input(event: InputEvent, row: Row) -> void:
	if row.button.disabled:
		return
	var step: int = 0
	var mouse: InputEventMouseButton = event as InputEventMouseButton
	if event.is_action_pressed(&"ui_left", true):
		step = -1
	elif event.is_action_pressed(&"ui_right", true):
		step = 1
	elif mouse and mouse.pressed and mouse.button_index == MOUSE_BUTTON_RIGHT:
		step = -1
	if step == 0:
		return
	_cycle(row, step, false)
	row.button.accept_event()


## Arrow keys / d-pad clamp at the ends; Enter or a click wraps around.
func _cycle(row: Row, step: int, wrap: bool) -> void:
	var count: int = row.labels.size()
	var index: int = int(row.getter.call())
	var next: int = clampi(index + step, 0, count - 1)
	if wrap:
		next = posmod(index + step, count) if index >= 0 else 0
	if next == index:
		return
	row.setter.call(next)
	refresh()


static func _steps(low: float, high: float, step: float) -> Array:
	var values: Array = []
	for percent: int in range(roundi(low * 100.0), roundi(high * 100.0) + 1, roundi(step * 100.0)):
		values.append(float(percent) / 100.0)
	return values


static func _percent_labels(values: Array) -> Array[String]:
	var labels: Array[String] = []
	for value: Variant in values:
		labels.append("%d%%" % roundi(float(value) * 100.0))
	return labels


static func _nearest_index(values: Array, current: Variant) -> int:
	var best: int = 0
	var best_diff: float = INF
	for i: int in values.size():
		var diff: float = absf(float(values[i]) - float(current))
		if diff < best_diff:
			best_diff = diff
			best = i
	return best
