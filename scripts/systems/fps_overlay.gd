extends CanvasLayer
## Debug overlay showing FPS and frametime. Toggled with F3. Hidden by default.
## Registered as an Autoload so it works in every scene without editing them.

const TOGGLE_KEY: Key = KEY_F3
## Label text is rebuilt at this interval only, to avoid per-frame string allocation.
const REFRESH_INTERVAL_SEC: float = 0.25

@export var label: Label

var _accum_time: float = 0.0
var _accum_frames: int = 0


func _ready() -> void:
	# Must keep working while the tree is paused (future pause menu).
	process_mode = Node.PROCESS_MODE_ALWAYS
	_set_overlay_visible(false)


func _input(event: InputEvent) -> void:
	var key_event: InputEventKey = event as InputEventKey
	if key_event and key_event.pressed and not key_event.echo and key_event.keycode == TOGGLE_KEY:
		_set_overlay_visible(not visible)
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	# Use unscaled time so Engine.time_scale / hitstop does not distort the readout.
	_accum_time += delta / maxf(Engine.time_scale, 0.0001)
	_accum_frames += 1
	if _accum_time < REFRESH_INTERVAL_SEC:
		return

	var avg_ms: float = (_accum_time / float(_accum_frames)) * 1000.0
	if label:
		label.text = "FPS: %d\nFrame: %.2f ms" % [Engine.get_frames_per_second(), avg_ms]
	_accum_time = 0.0
	_accum_frames = 0


func _set_overlay_visible(value: bool) -> void:
	visible = value
	# Skip all per-frame work while hidden.
	set_process(value)
	_accum_time = 0.0
	_accum_frames = 0
