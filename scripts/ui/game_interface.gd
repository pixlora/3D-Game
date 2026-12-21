class_name GameInterface
extends CanvasLayer

signal play_requested
signal retry_requested
signal return_requested

enum Page { TITLE, PLAY, PAUSED, OPTIONS, CONTROLS, CONFIRM, DEFEAT, VICTORY, GRAPHICS }

const GOLD: Color = Color("edd19a")
const SETTINGS: String = "user://vale.cfg"
@onready var hud: ValeHUD = $HUD
@onready var menu: MenuArt = $Menu
@onready var choices: VBoxContainer = $Menu/Choices
var page: Page = Page.TITLE
var _parent_page: Page = Page.TITLE
var _settings: ConfigFile = ConfigFile.new()
var _pending: Callable
var _player: PlayerController


func _ready() -> void:
	if FileAccess.file_exists(SETTINGS):
		_settings.load(SETTINGS)
	_apply_settings()


func bind_world(player: PlayerController, vale: VerdantValeLevel) -> void:
	_player = player
	hud.bind_world(player, vale)
	_apply_settings()


func _input(event: InputEvent) -> void:
	var pause: bool = event.is_action_pressed(&"pause_game")
	if page == Page.PLAY and pause and _player.hurtbox.health > 0.0:
		show_page(Page.PAUSED)
	elif page != Page.PLAY and (pause or event.is_action_pressed(&"ui_cancel")):
		if page == Page.PAUSED:
			play_requested.emit()
		elif page in [Page.OPTIONS, Page.GRAPHICS, Page.CONTROLS, Page.CONFIRM]:
			show_page(_parent_page)
	else:
		return
	get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and page == Page.PLAY and is_instance_valid(_player) and _player.hurtbox.health > 0.0:
		show_page(Page.PAUSED)


func show_page(next: Page) -> void:
	page = next
	get_tree().paused = page != Page.PLAY
	menu.visible = get_tree().paused
	hud.visible = not menu.visible
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if menu.visible else Input.MOUSE_MODE_CAPTURED
	for child: Node in choices.get_children():
		choices.remove_child(child)
		child.queue_free()
	if not menu.visible:
		return
	choices.position.y = 455
	var focus_target: Control = null
	match page:
		Page.TITLE, Page.PAUSED:
			_parent_page = page
			var first: bool = page == Page.TITLE
			menu.heading("AETHERION" if first else "Jeda", "VERDANT VALE")
			_button("Mulai Permainan" if first else "Lanjutkan", play_requested.emit)
			_button("Pengaturan", show_page.bind(Page.OPTIONS))
			_button("Grafis", show_page.bind(Page.GRAPHICS))
			_button("Panduan Kontrol", show_page.bind(Page.CONTROLS))
			if not first:
				_button("Mulai Ulang", _confirm.bind("Ulangi dari gerbang?", retry_requested.emit))
				_button("Menu Utama", _confirm.bind("Kembali ke menu?", return_requested.emit))
			_button("Keluar", _confirm.bind("Keluar dari game?", get_tree().quit))
		Page.OPTIONS:
			menu.heading("Pengaturan", "AETHERION")
			_setting("Volume utama", "volume", 0, 100, 5, 75)
			_setting("Sensitivitas kamera", "look", 25, 200, 5, 100)
			_setting("Skala render 3D", "render", 60, 100, 5, 100)
			_button("Kembali", show_page.bind(_parent_page))
		Page.GRAPHICS:
			menu.heading("Grafis", "AETHERION", "↑  ↓    Pilih        ←  →    Ubah nilai        Esc    Kembali")
			var graphics: GraphicsPage = GraphicsPage.new()
			graphics.setup(menu.face)
			graphics.restart_requested.connect(_confirm.bind("Mulai ulang dengan renderer baru?", graphics.restart_with_renderer))
			choices.add_child(graphics)
			_button("Kembalikan Default", graphics.restore_defaults)
			_button("Kembali", show_page.bind(_parent_page))
			# Explicit links keep gamepad focus from jumping over the scroll area.
			var reset_button: Control = choices.get_child(1) as Control
			var last_row: Control = graphics.get_last_focus()
			if last_row:
				reset_button.focus_neighbor_top = reset_button.get_path_to(last_row)
				last_row.focus_neighbor_bottom = last_row.get_path_to(reset_button)
			focus_target = graphics.get_first_focus()
		Page.CONTROLS:
			menu.heading("Kontrol", "AETHERION")
			for line: String in ["W A S D      Bergerak      ·      Shift      Lari", "Spasi          Lompat         ·      Q          Hindar", "Klik kiri       Serang ringan / kombo", "Klik kanan  Serang berat", "Klik tengah  Kunci atau lepas target", "C                 Sikap tempur    ·    R   Ramuan", "Esc              Jeda             ·      F3        FPS"]:
				_label(line)
			_button("Kembali", show_page.bind(_parent_page))
		Page.CONFIRM:
			_button("Batal", show_page.bind(_parent_page))
			_button("Ya, lanjutkan", _pending)
		Page.DEFEAT, Page.VICTORY:
			var won: bool = page == Page.VICTORY
			menu.heading("Kemenangan" if won else "Gugur", "VERDANT VALE")
			_label("Gerbang utara telah dibebaskan." if won else "Mulai lagi dari pintu masuk lembah.")
			_button("Main Lagi" if won else "Coba Lagi", retry_requested.emit)
			_button("Menu Utama", return_requested.emit)
	if focus_target:
		focus_target.grab_focus()
		return
	for child: Node in choices.get_children():
		var control: Control = child as Control
		if control.focus_mode == Control.FOCUS_ALL:
			control.grab_focus()
			break


func _confirm(title: String, callback: Callable) -> void:
	_pending = callback
	menu.heading(title, "PROGRES SESI AKAN HILANG")
	show_page(Page.CONFIRM)


func _button(caption: String, callback: Callable) -> void:
	var button: Button = Button.new()
	button.text = caption
	MenuArt.style_button(button, menu.face)
	button.pressed.connect(callback)
	choices.add_child(button)


func _label(caption: String) -> Label:
	var label: Label = Label.new()
	label.text = caption
	label.custom_minimum_size.y = 42.0
	label.add_theme_font_size_override(&"font_size", 23)
	label.add_theme_color_override(&"font_color", Color("efe8d7"))
	choices.add_child(label)
	return label


func _setting(caption: String, key: String, low: int, high: int, increment: int, fallback: int) -> void:
	var label: Label = _label(caption)
	var slider: HSlider = HSlider.new()
	slider.min_value = low
	slider.max_value = high
	slider.step = increment
	var current_value: float = float(_settings.get_value("game", key, fallback))
	if key == "render":
		var gfx: Node = get_node_or_null("/root/GraphicsSettings")
		if gfx and gfx.has_method(&"get_setting"):
			current_value = float(gfx.call(&"get_setting", "render_scale", current_value / 100.0)) * 100.0
	slider.value = current_value
	slider.custom_minimum_size.y = 40
	var track: StyleBoxFlat = StyleBoxFlat.new()
	track.bg_color = Color("475349")
	track.content_margin_top = 3
	track.content_margin_bottom = 3
	var fill: StyleBoxFlat = track.duplicate() as StyleBoxFlat
	fill.bg_color = GOLD
	slider.add_theme_stylebox_override(&"slider", track)
	slider.add_theme_stylebox_override(&"grabber_area", fill)
	slider.add_theme_stylebox_override(&"grabber_area_highlight", fill)
	choices.add_child(slider)
	label.text = "%s     %d%%" % [caption, slider.value]
	slider.value_changed.connect(func(value: float) -> void:
		label.text = "%s     %d%%" % [caption, value]
		if FileAccess.file_exists(SETTINGS):
			_settings.load(SETTINGS)
		_settings.set_value("game", key, value)
		_apply_settings()
		if _settings.save(SETTINGS) != OK:
			push_warning("Cannot save Vale settings.")
		if key == "render":
			var gfx: Node = get_node_or_null("/root/GraphicsSettings")
			if gfx and gfx.has_method(&"set_setting"):
				gfx.call(&"set_setting", "render_scale", value / 100.0, true, true)
	)


func _apply_settings() -> void:
	var volume: float = _settings.get_value("game", "volume", 75.0)
	AudioServer.set_bus_mute(0, volume <= 0.0)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.001, volume / 100.0)))
	var gfx: Node = get_node_or_null("/root/GraphicsSettings")
	if not gfx:
		get_viewport().scaling_3d_scale = float(_settings.get_value("game", "render", 100)) / 100.0
	if is_instance_valid(_player):
		var sensitivity: float = float(_settings.get_value("game", "look", 100)) / 100.0
		_player.camera_rig.mouse_sensitivity = 0.0028 * sensitivity
		_player.camera_rig.gamepad_sensitivity = 2.4 * sensitivity
