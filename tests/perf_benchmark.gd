extends SceneTree
## Real-time Verdant Vale performance benchmark across zones.
## Drives the player with real movement/camera/combat inputs along the vale_route waypoints
## (no teleportation, no injected damage) and writes CSV rows to user://perf_report.csv.
##
## Usage (non-headless, single command):
##   godot --path . --script tests/perf_benchmark.gd
## Optional user arguments after `--`:
##   --tag=baseline          Label written into the `preset` column (default: active preset or "baseline")
##   --preset=<id>           Apply a GraphicsSettings preset id (when GraphicsSettings exists)
##   --presets=all           Run each preset exposed by GraphicsSettings sequentially
##   --title-sec=2.5         Title camera sample duration in seconds
##   --warmup-frames=20      Warm-up frames skipped after scene start / preset change
##   --zone-timeout=60       Max real-time seconds spent trying to reach a single waypoint
##   --arena-sec=5.0         Extra sample duration inside the Boss Arena
##   --no-combat             Walk route without initiating attack swings during boss/encounter
##   --append                Append to user://perf_report.csv instead of overwriting

const REPORT_PATH: String = "user://perf_report.csv"
const CSV_HEADER: String = "timestamp,preset,renderer,driver,gpu,viewport,render_scale,eff_res,zone,frames,avg_fps,avg_ms,one_pct_low_fps,p95_ms,p99_ms,gpu_ms_avg,cpu_ms_avg,draw_calls_avg,primitives_avg,vram_mb_max,completed"

const SEGMENTS: Array[Dictionary] = [
	{"zone": "spawn_to_gate", "points": [Vector2(0.0, 74.0)]},
	{"zone": "forest_path", "points": [Vector2(2.0, 63.0), Vector2(4.0, 49.0), Vector2(11.0, 33.0), Vector2(11.0, 27.0)]},
	{"zone": "river_bridge", "points": [Vector2(22.0, 13.0), Vector2(22.0, -14.0)]},
	{"zone": "ancient_ruins", "points": [Vector2(7.0, -26.0), Vector2(0.0, -35.0), Vector2(-2.0, -55.0)]},
	{"zone": "boss_arena", "points": [Vector2(0.0, -75.5), Vector2(0.0, -81.0)]},
]

var _tag_override: String = ""
var _preset_arg: String = ""
var _run_all_presets: bool = false
var _title_sec: float = 2.5
var _warmup_frames: int = 20
var _zone_timeout_sec: float = 60.0
var _arena_sec: float = 5.0
var _combat_enabled: bool = true
var _append: bool = false

var _game: MainController
var _player: PlayerController
var _level: VerdantValeLevel


func _initialize() -> void:
	_parse_args()
	_run.call_deferred()


func _parse_args() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--tag="):
			_tag_override = arg.substr(6)
		elif arg.begins_with("--preset="):
			_preset_arg = arg.substr(9)
		elif arg == "--presets=all":
			_run_all_presets = true
		elif arg.begins_with("--title-sec="):
			_title_sec = maxf(0.5, float(arg.substr(12)))
		elif arg.begins_with("--warmup-frames="):
			_warmup_frames = maxi(0, int(arg.substr(16)))
		elif arg.begins_with("--zone-timeout="):
			_zone_timeout_sec = maxf(5.0, float(arg.substr(15)))
		elif arg.begins_with("--arena-sec="):
			_arena_sec = maxf(1.0, float(arg.substr(12)))
		elif arg == "--no-combat":
			_combat_enabled = false
		elif arg == "--append":
			_append = true


func _run() -> void:
	# Disable VSync during measurement so raw GPU/CPU frame times are not clamped to refresh rate.
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var main_packed: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene")) as PackedScene
	_game = main_packed.instantiate() as MainController
	root.add_child(_game)
	# Enable after Main/FpsOverlay _ready() so the overlay never clears benchmark timing.
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	await _wait_process_frames(4)

	var preset_list: Array[String] = _resolve_preset_list()
	_prepare_csv()

	for idx: int in preset_list.size():
		var preset_id: String = preset_list[idx]
		if idx > 0:
			_game.ui.return_requested.emit()
			await _wait_process_frames(6)
		_apply_preset_if_available(preset_id)
		var label: String = _tag_override if (not _tag_override.is_empty() and preset_list.size() == 1) else preset_id
		await _benchmark_single_run(label)

	print("PERF_REPORT_PATH=%s" % ProjectSettings.globalize_path(REPORT_PATH))
	quit(0)


func _resolve_preset_list() -> Array[String]:
	var settings_node: Node = root.get_node_or_null("GraphicsSettings")
	if _run_all_presets and settings_node and settings_node.has_method(&"get_benchmark_preset_ids"):
		var raw: Variant = settings_node.call(&"get_benchmark_preset_ids")
		if raw is Array:
			var ids: Array[String] = []
			for item: Variant in (raw as Array):
				ids.append(str(item))
			if not ids.is_empty():
				return ids
	if not _preset_arg.is_empty():
		return [_preset_arg]
	return ["baseline"]


func _apply_preset_if_available(preset_id: String) -> void:
	if preset_id != "baseline":
		var settings_node: Node = root.get_node_or_null("GraphicsSettings")
		if settings_node and settings_node.has_method(&"apply_preset_by_id"):
			settings_node.call(&"apply_preset_by_id", preset_id)
		else:
			push_warning("GraphicsSettings autoload not available; running preset '%s' with current settings." % preset_id)
	# Keep frame pacing uncapped during benchmarks so true hardware headroom is visible.
	Engine.max_fps = 0
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)


func _benchmark_single_run(preset_label: String) -> void:
	print("=== BENCHMARK PRESET: %s ===" % preset_label)
	_player = _game.get_player()
	_level = _game.get_current_level() as VerdantValeLevel
	await _wait_process_frames(_warmup_frames)

	var all_samples: Array[float] = []
	var all_gpu_ms: float = 0.0
	var all_cpu_ms: float = 0.0
	var all_draws: float = 0.0
	var all_prims: float = 0.0
	var all_vram_max: float = 0.0
	var all_completed: bool = true

	var title_stats: Dictionary = await _sample_duration(_title_sec)
	_write_and_print_row(preset_label, "title", title_stats, true)
	_accumulate_overall(title_stats, all_samples)
	all_gpu_ms += float(title_stats["gpu_ms_sum"])
	all_cpu_ms += float(title_stats["cpu_ms_sum"])
	all_draws += float(title_stats["draws_sum"])
	all_prims += float(title_stats["prims_sum"])
	all_vram_max = maxf(all_vram_max, float(title_stats["vram_max"]))

	_game.ui.play_requested.emit()
	_player = _game.get_player()
	_level = _game.get_current_level() as VerdantValeLevel
	await _wait_process_frames(_warmup_frames)

	var route_alive: bool = true
	for seg: Dictionary in SEGMENTS:
		var zone_name: String = str(seg["zone"])
		var points_raw: Array = seg["points"] as Array
		var zone_stats: Dictionary = _new_stats()
		var zone_ok: bool = true
		if route_alive:
			for pt_var: Variant in points_raw:
				var goal: Vector2 = pt_var as Vector2
				var ok: bool = await _walk_and_sample(goal, zone_stats)
				if not ok:
					zone_ok = false
					route_alive = false
					all_completed = false
					break
			if zone_name == "boss_arena" and zone_ok:
				await _sample_arena_combat(zone_stats, _arena_sec)
		else:
			zone_ok = false

		Input.action_release(&"move_forward")
		Input.action_release(&"sprint")
		if int(zone_stats["frames"]) > 0:
			_write_and_print_row(preset_label, zone_name, zone_stats, zone_ok)
			_accumulate_overall(zone_stats, all_samples)
			all_gpu_ms += float(zone_stats["gpu_ms_sum"])
			all_cpu_ms += float(zone_stats["cpu_ms_sum"])
			all_draws += float(zone_stats["draws_sum"])
			all_prims += float(zone_stats["prims_sum"])
			all_vram_max = maxf(all_vram_max, float(zone_stats["vram_max"]))
		else:
			print("  [%s] skipped (player stopped earlier)" % zone_name)

	var overall: Dictionary = {
		"samples": all_samples,
		"frames": all_samples.size(),
		"gpu_ms_sum": all_gpu_ms,
		"cpu_ms_sum": all_cpu_ms,
		"draws_sum": all_draws,
		"prims_sum": all_prims,
		"vram_max": all_vram_max,
	}
	_write_and_print_row(preset_label, "overall", overall, all_completed)


func _sample_duration(seconds: float) -> Dictionary:
	var stats: Dictionary = _new_stats()
	var start_usec: int = Time.get_ticks_usec()
	var last_usec: int = start_usec
	while float(Time.get_ticks_usec() - start_usec) * 0.000001 < seconds:
		await process_frame
		var now_usec: int = Time.get_ticks_usec()
		_record_sample(stats, float(now_usec - last_usec) * 0.001)
		last_usec = now_usec
	return stats


func _walk_and_sample(goal: Vector2, stats: Dictionary) -> bool:
	Input.action_press(&"move_forward")
	if goal.y > 60.0:
		Input.action_press(&"sprint")
	else:
		Input.action_release(&"sprint")

	var start_usec: int = Time.get_ticks_usec()
	var last_usec: int = start_usec
	var last_attack_usec: int = start_usec
	while float(Time.get_ticks_usec() - start_usec) * 0.000001 < _zone_timeout_sec:
		await process_frame
		var now_usec: int = Time.get_ticks_usec()
		_record_sample(stats, float(now_usec - last_usec) * 0.001)
		last_usec = now_usec

		if not is_instance_valid(_player) or _player.hurtbox.health <= 0.0:
			push_warning("Benchmark player fell before %s at %s" % [goal, _player.global_position if is_instance_valid(_player) else Vector3.ZERO])
			return false
		if paused:
			return _game.ui.page == GameInterface.Page.VICTORY

		var diff: Vector2 = goal - Vector2(_player.global_position.x, _player.global_position.z)
		if diff.length() < 0.9:
			return true
		_player.camera_rig.set_orbit_angles(atan2(-diff.x, -diff.y), -0.15)
		if _combat_enabled and float(now_usec - last_attack_usec) * 0.000001 >= 0.25:
			last_attack_usec = now_usec
			if _player.hurtbox.health <= 105.0 and _player.combat.flask_charges > 0 and _player.combat.heal_cooldown < 0.25:
				_press(&"heal")
			else:
				_attack_nearby_guard()

	push_warning("Benchmark timed out heading to %s at %s" % [goal, _player.global_position])
	return false


func _sample_arena_combat(stats: Dictionary, seconds: float) -> void:
	Input.action_release(&"move_forward")
	Input.action_release(&"sprint")
	var start_usec: int = Time.get_ticks_usec()
	var last_usec: int = start_usec
	var last_action_usec: int = start_usec
	while float(Time.get_ticks_usec() - start_usec) * 0.000001 < seconds:
		await process_frame
		var now_usec: int = Time.get_ticks_usec()
		_record_sample(stats, float(now_usec - last_usec) * 0.001)
		last_usec = now_usec
		if not is_instance_valid(_player) or _player.hurtbox.health <= 0.0 or paused:
			break
		if _combat_enabled and is_instance_valid(_level) and is_instance_valid(_level.guardian):
			if float(now_usec - last_action_usec) * 0.000001 >= 0.22:
				last_action_usec = now_usec
				if not _player.combat.target:
					_press(&"lock_target")
				if _player.hurtbox.health <= 105.0 and _player.combat.flask_charges > 0 and _player.combat.heal_cooldown < 0.25:
					_press(&"heal")
				elif _player.global_position.distance_to(_level.guardian.global_position) < 3.2:
					_press(&"attack_light")


func _attack_nearby_guard() -> void:
	for node: Node in get_nodes_in_group(&"vale_enemies"):
		var enemy: ValeEnemy = node as ValeEnemy
		if not enemy or not enemy.active or enemy.stats.boss:
			continue
		var offset: Vector3 = enemy.global_position - _player.global_position
		if offset.length() < 2.6 and offset.normalized().dot(-_player.camera_rig.get_yaw_basis().z) > 0.35:
			Input.action_release(&"sprint")
			_press(&"attack_light")
			break


func _press(action: StringName) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventAction = InputEventAction.new()
		event.action = action
		event.pressed = pressed
		Input.parse_input_event(event)


func _new_stats() -> Dictionary:
	var samples: Array[float] = []
	return {
		"samples": samples,
		"frames": 0,
		"gpu_ms_sum": 0.0,
		"cpu_ms_sum": 0.0,
		"draws_sum": 0.0,
		"prims_sum": 0.0,
		"vram_max": 0.0,
	}


func _record_sample(stats: Dictionary, frame_ms: float) -> void:
	if frame_ms <= 0.0:
		return
	var samples: Array[float] = stats["samples"] as Array[float]
	samples.append(frame_ms)
	stats["frames"] = int(stats["frames"]) + 1
	var vp_rid: RID = root.get_viewport_rid()
	stats["gpu_ms_sum"] = float(stats["gpu_ms_sum"]) + RenderingServer.viewport_get_measured_render_time_gpu(vp_rid)
	stats["cpu_ms_sum"] = float(stats["cpu_ms_sum"]) + RenderingServer.viewport_get_measured_render_time_cpu(vp_rid)
	stats["draws_sum"] = float(stats["draws_sum"]) + Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	stats["prims_sum"] = float(stats["prims_sum"]) + Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
	var vram_mb: float = Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0
	stats["vram_max"] = maxf(float(stats["vram_max"]), vram_mb)


func _accumulate_overall(zone_stats: Dictionary, all_samples: Array[float]) -> void:
	var zs: Array[float] = zone_stats["samples"] as Array[float]
	all_samples.append_array(zs)


func _prepare_csv() -> void:
	if _append and FileAccess.file_exists(REPORT_PATH):
		return
	var file: FileAccess = FileAccess.open(REPORT_PATH, FileAccess.WRITE)
	if not file:
		push_error("Cannot open %s for writing." % REPORT_PATH)
		return
	file.store_line(CSV_HEADER)
	file.close()


func _write_and_print_row(preset_label: String, zone_name: String, stats: Dictionary, completed: bool) -> void:
	var samples: Array[float] = (stats["samples"] as Array[float]).duplicate()
	var n: int = samples.size()
	if n <= 0:
		return
	samples.sort()
	var total_ms: float = 0.0
	for ms: float in samples:
		total_ms += ms
	var avg_ms: float = total_ms / float(n)
	var avg_fps: float = 1000.0 / maxf(avg_ms, 0.001)
	var p95_ms: float = samples[clampi(int(round(0.95 * float(n - 1))), 0, n - 1)]
	var p99_ms: float = samples[clampi(int(round(0.99 * float(n - 1))), 0, n - 1)]
	# Standard 1% low: 1000 / mean of the slowest ceil(1%) frames.
	var slow_count: int = maxi(1, int(ceil(float(n) * 0.01)))
	var slow_sum: float = 0.0
	for i: int in range(n - slow_count, n):
		slow_sum += samples[i]
	var one_pct_low_fps: float = 1000.0 / maxf(slow_sum / float(slow_count), 0.001)

	var gpu_avg: float = float(stats["gpu_ms_sum"]) / float(n)
	var cpu_avg: float = float(stats["cpu_ms_sum"]) / float(n)
	var draws_avg: float = float(stats["draws_sum"]) / float(n)
	var prims_avg: float = float(stats["prims_sum"]) / float(n)
	var vram_max: float = float(stats["vram_max"])

	var win_size: Vector2i = DisplayServer.window_get_size()
	var base_w: float = float(win_size.x) if win_size.x > 0 else root.get_visible_rect().size.x
	var base_h: float = float(win_size.y) if win_size.y > 0 else root.get_visible_rect().size.y
	var scale_3d: float = root.scaling_3d_scale
	var vp_str: String = "%dx%d" % [roundi(base_w), roundi(base_h)]
	var eff_str: String = "%dx%d" % [roundi(base_w * scale_3d), roundi(base_h * scale_3d)]
	var gpu_name: String = RenderingServer.get_video_adapter_name().replace(",", ";")
	if gpu_name.is_empty():
		gpu_name = "Unknown/Dummy"
	var renderer: String = RenderingServer.get_current_rendering_method()
	var driver: String = RenderingServer.get_current_rendering_driver_name()
	var ts: String = Time.get_datetime_string_from_system(false, true)

	var row: String = "%s,%s,%s,%s,%s,%s,%.2f,%s,%s,%d,%.1f,%.2f,%.1f,%.2f,%.2f,%.2f,%.2f,%.0f,%.0f,%.1f,%s" % [
		ts,
		preset_label,
		renderer,
		driver,
		gpu_name,
		vp_str,
		scale_3d,
		eff_str,
		zone_name,
		n,
		avg_fps,
		avg_ms,
		one_pct_low_fps,
		p95_ms,
		p99_ms,
		gpu_avg,
		cpu_avg,
		draws_avg,
		prims_avg,
		vram_max,
		"true" if completed else "false",
	]
	print(
		"  [%-13s] frames=%4d  avg=%5.1f FPS (%.2f ms)  1%%low=%5.1f  p95=%6.2f  p99=%6.2f  gpu=%5.2f  cpu=%5.2f  draws=%4.0f  prims=%7.0f  vram=%.1fMB  ok=%s"
		% [zone_name, n, avg_fps, avg_ms, one_pct_low_fps, p95_ms, p99_ms, gpu_avg, cpu_avg, draws_avg, prims_avg, vram_max, str(completed)]
	)

	var file: FileAccess = FileAccess.open(REPORT_PATH, FileAccess.READ_WRITE)
	if not file:
		push_error("Cannot append to %s." % REPORT_PATH)
		return
	file.seek_end()
	file.store_line(row)
	file.close()


func _wait_process_frames(count: int) -> void:
	for i: int in count:
		await process_frame
