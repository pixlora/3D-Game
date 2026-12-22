class_name MenuArt
extends Control

const GOLD: Color = Color("dfbe81")
const IVORY: Color = Color("faf2dd")
## Accent used by menu buttons (differs slightly from GOLD used by the title art).
const DEFAULT_HINT: String = "↑  ↓    Pilih                 Enter    Konfirmasi"
const BUTTON_GOLD: Color = Color("edd19a")
var face: SystemFont = SystemFont.new()
var _shade: GradientTexture2D = GradientTexture2D.new()
var _title: String
var _subtitle: String
var _hint: String = DEFAULT_HINT


func _ready() -> void:
	face.font_names = PackedStringArray(["Georgia", "Times New Roman", "serif"])
	var gradient: Gradient = Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.23, 0.48, 0.71, 1.0])
	gradient.colors = PackedColorArray([Color("07110ff7"), Color("081410db"), Color("07120e87"), Color("08130d11"), Color("06110c18")])
	_shade.gradient = gradient
	_shade.width = 512
	_shade.height = 2
	_shade.fill_to = Vector2.RIGHT


func heading(title: String, subtitle: String, hint: String = DEFAULT_HINT) -> void:
	_title = title
	_subtitle = subtitle
	_hint = hint
	queue_redraw()


static func diamond(canvas: CanvasItem, c: Vector2, radius: float) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in 5:
		points.append(c + Vector2.UP.rotated(i * PI * 0.5) * radius)
	canvas.draw_polyline(points, GOLD, 1.6, true)
	canvas.draw_circle(c, radius * 0.34, GOLD, true, -1, true)


## Shared gold-trimmed menu button look. Height and font size are parameters so
## dense pages (graphics options) can reuse the exact styling of the main menu.
static func style_button(button: Button, face: Font, min_height: float = 63.0, font_size: int = 32) -> void:
	button.custom_minimum_size = Vector2(0, min_height)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override(&"font", face)
	button.add_theme_font_size_override(&"font_size", font_size)
	for kind: StringName in [&"normal", &"hover", &"focus", &"pressed", &"disabled"]:
		var style: StyleBoxFlat = StyleBoxFlat.new()
		style.bg_color = Color.TRANSPARENT if kind == &"normal" or kind == &"disabled" else Color(0.83, 0.67, 0.37, 0.11)
		style.content_margin_left = 58.0
		if kind != &"normal" and kind != &"disabled":
			style.border_color = Color(BUTTON_GOLD, 0.48)
			style.border_width_bottom = 1
			style.border_width_top = 1
		button.add_theme_stylebox_override(kind, style)
		button.add_theme_color_override("font_" + kind + "_color", BUTTON_GOLD)
	button.add_theme_color_override(&"font_color", Color("e3e2d9"))
	button.add_theme_color_override(&"font_disabled_color", Color(0.89, 0.89, 0.85, 0.38))
	button.mouse_entered.connect(func() -> void:
		if not button.disabled:
			button.grab_focus()
	)
	button.draw.connect(func() -> void:
		if button.has_focus():
			diamond(button, Vector2(26, min_height * 0.5 - 0.5), 11.0 if min_height > 55.0 else 8.0)
	)


func _draw() -> void:
	draw_texture_rect(_shade, Rect2(Vector2.ZERO, size), false)
	var base: Vector2 = Vector2(186, 206)
	draw_arc(base, 28, 0, TAU, 80, Color(GOLD, 0.6), 1.3, true)
	diamond(self, base, 19)
	for side: int in [-1, 1]:
		var d: Vector2 = Vector2(side, 0)
		for i: int in 3:
			draw_polyline(PackedVector2Array([base + d * 13, base + d * (39 - 5*i) + Vector2(0, -17 + i*10), base + d * (65 - 10*i) + Vector2(0, -21 + i*10)]), GOLD, 1.5, true)
		draw_line(base + Vector2(0, 20 * side), base + Vector2(0, 46 * side), GOLD, 2, true)
	var title_size: int = 100
	while face.get_string_size(_title, HORIZONTAL_ALIGNMENT_LEFT, -1, title_size).x > 770:
		title_size -= 2
	draw_string(face, Vector2(135, 365), _title, HORIZONTAL_ALIGNMENT_LEFT, -1, title_size, IVORY)
	var sub: String = "  ".join(_subtitle.split(""))
	draw_string(ThemeDB.fallback_font, Vector2(145, 405), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, GOLD)
	var start: float = 178 + ThemeDB.fallback_font.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	draw_line(Vector2(start, 398), Vector2(maxf(666, start + 40), 398), Color(GOLD, 0.65), 1.4)
	diamond(self, Vector2(maxf(676, start + 50), 398), 7)
	draw_string(ThemeDB.fallback_font, Vector2(145, size.y - 62), _hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("c2c8be"))
