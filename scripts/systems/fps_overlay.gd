extends CanvasLayer
## Debug overlay showing FPS, frame time percentiles, renderer, GPU, and draw stats.
## Toggled with F3. Hidden by default so it incurs zero per-frame work when closed.

const TOGGLE_KEY: Key = KEY_F3
## Label text and percentile sort run at this interval only to avoid per-frame allocations.
const REFRESH_INTERVAL_SEC: float = 0.25
const SAMPLE_CAPACITY: int = 240

@export var label: Label

var _accum_time: float = 0.0
var _accum_frames: int = 0
var _last_tick_usec: int = 0
var _samples_ms: PackedFloat64Array = PackedFloat64Array()
var _scratch_ms: PackedFloat64Array = PackedFloat64Array()
var _sample_write_idx: int = 0
var _sample_count: int = 0
var _adapter_name: String = ""
var _renderer_label: String = ""
var _preset_override: String = ""
var _owns_render_timer: bool = false


func _ready() -> void:
	# Must keep working while the tree is paused (title/pause/options menus).
	process_mode = Node.PROCESS_MODE_ALWAYS
	_samples_ms.resize(SAMPLE_CAPACITY)
	_scratch_ms.resize(SAMPLE_CAPACITY)
	_adapter_name = RenderingServer.get_video_adapter_name()
	if _adapter_name.is_empty():
		_adapter_name = "Unknown/Dummy"
	_renderer_label = "%s (%s)" % [
		RenderingServer.get_current_rendering_method(),
		RenderingServer.get_current_rendering_driver_name(),
	]
	add_to_group(&"fps_overlay")
	var settings_node: Node = get_node_or_null("/root/GraphicsSettings")
	var initial_visible: bool = false
	if settings_node and settings_node.has_method(&"get_show_fps_overlay"):
		initial_visible = bool(settings_node.call(&"get_show_fps_overlay"))
	_set_overlay_visible(initial_visible)


func set_preset_label(preset_name: String) -> void:
	_preset_override = preset_name


func set_overlay_visible(value: bool) -> void:
	_set_overlay_visible(value)


func _input(event: InputEvent) -> void:
	var key_event: InputEventKey = event as InputEventKey
	if key_event and key_event.pressed and not key_event.echo and key_event.keycode == TOGGLE_KEY:
		_set_overlay_visible(not visible)
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	var now_usec: int = Time.get_ticks_usec()
	var frame_ms: float = 0.0
	if _last_tick_usec > 0:
		frame_ms = float(now_usec - _last_tick_usec) * 0.001
	else:
		frame_ms = (delta / maxf(Engine.time_scale, 0.0001)) * 1000.0
	_last_tick_usec = now_usec

	if frame_ms > 0.0:
		_samples_ms[_sample_write_idx] = frame_ms
		_sample_write_idx = (_sample_write_idx + 1) % SAMPLE_CAPACITY
		if _sample_count < SAMPLE_CAPACITY:
			_sample_count += 1

	# Use unscaled time so Engine.time_scale / hitstop does not distort refresh cadence.
	_accum_time += delta / maxf(Engine.time_scale, 0.0001)
	_accum_frames += 1
	if _accum_time < REFRESH_INTERVAL_SEC:
		return

	var avg_ms: float = (_accum_time / float(_accum_frames)) * 1000.0
	var p95_ms: float = _percentile(0.95)
	var p99_ms: float = _percentile(0.99)

	var vp: Viewport = get_viewport()
	var vp_rid: RID = vp.get_viewport_rid()
	var win_size: Vector2i = DisplayServer.window_get_size()
	var base_w: float = float(win_size.x) if win_size.x > 0 else vp.get_visible_rect().size.x
	var base_h: float = float(win_size.y) if win_size.y > 0 else vp.get_visible_rect().size.y
	var scale_3d: float = vp.scaling_3d_scale
	var eff_w: int = roundi(base_w * scale_3d)
	var eff_h: int = roundi(base_h * scale_3d)
	var gpu_ms: float = RenderingServer.viewport_get_measured_render_time_gpu(vp_rid)
	var cpu_ms: float = RenderingServer.viewport_get_measured_render_time_cpu(vp_rid)

	var draw_calls: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var primitives: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	var vram_mb: float = float(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)) / 1048576.0
	var preset_name: String = _resolve_preset_name()

	if label:
		label.text = (
			"FPS: %d  |  Frame: %.2f ms  (p95: %.2f  p99: %.2f)\n"
			+ "GPU: %.2f ms  |  CPU render: %.2f ms\n"
			+ "Preset: %s  |  Scale: %d%% (%dx%d)\n"
			+ "Draws: %d  |  Prims: %d  |  VRAM: %.1f MB\n"
			+ "Renderer: %s  |  %s"
		) % [
			Engine.get_frames_per_second(),
			avg_ms,
			p95_ms,
			p99_ms,
			gpu_ms,
			cpu_ms,
			preset_name,
			roundi(scale_3d * 100.0),
			eff_w,
			eff_h,
			draw_calls,
			primitives,
			vram_mb,
			_renderer_label,
			_adapter_name,
		]

	_accum_time = 0.0
	_accum_frames = 0


func _percentile(q: float) -> float:
	if _sample_count <= 0:
		return 0.0
	# Copy active window into preallocated buffer before sorting.
	var active: PackedFloat64Array = _scratch_ms
	active.resize(_sample_count)
	for i: int in _sample_count:
		active[i] = _samples_ms[i]
	active.sort()
	var idx: int = clampi(int(round(q * float(_sample_count - 1))), 0, _sample_count - 1)
	var value: float = active[idx]
	_scratch_ms = active
	return value


func _resolve_preset_name() -> String:
	if not _preset_override.is_empty():
		return _preset_override
	var settings_node: Node = get_node_or_null("/root/GraphicsSettings")
	if settings_node and settings_node.has_method(&"get_active_preset_label"):
		return str(settings_node.call(&"get_active_preset_label"))
	return "Default"


func _set_overlay_visible(value: bool) -> void:
	visible = value
	set_process(value)
	var vp: Viewport = get_viewport()
	if vp:
		if value:
			RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(), true)
			_owns_render_timer = true
		elif _owns_render_timer:
			RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(), false)
			_owns_render_timer = false
	_accum_time = 0.0
	_accum_frames = 0
	_last_tick_usec = 0
	_sample_write_idx = 0
	_sample_count = 0
