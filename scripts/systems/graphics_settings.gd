class_name GraphicsSettingsManager
extends Node
## Centralized runtime graphics settings manager (Autoload: GraphicsSettings).
## Manages data-driven GraphicsPreset resources, GPU auto-detection, persistence
## in user://vale.cfg (preserving legacy [game] keys), renderer switching via
## relaunch, dynamic resolution, and non-destructive runtime application across
## Viewport, RenderingServer, WorldEnvironment, lights, vegetation, VFX, and CPU modifiers.

signal settings_changed
signal preset_changed(preset_id: StringName)

const DEFAULT_CONFIG_PATH: String = "user://vale.cfg"
const SECTION_GAME: String = "game"
const SECTION_GRAPHICS: String = "graphics"

const RENDER_SCALE_MIN: float = 0.60
const RENDER_SCALE_MAX: float = 1.00

const RENDERER_FORWARD_PLUS: StringName = &"forward_plus"
const RENDERER_MOBILE: StringName = &"mobile"
const RENDERER_COMPATIBILITY: StringName = &"gl_compatibility"
const RENDERERS: Array[StringName] = [
	RENDERER_FORWARD_PLUS,
	RENDERER_MOBILE,
	RENDERER_COMPATIBILITY,
]

const PRESET_AUTO: StringName = &"auto"
const PRESET_VERY_LOW: StringName = &"very_low"
const PRESET_LOW: StringName = &"low"
const PRESET_MEDIUM: StringName = &"medium"
const PRESET_HIGH: StringName = &"high"
const PRESET_CUSTOM: StringName = &"custom"

const PRESET_ORDER: Array[StringName] = [
	PRESET_AUTO,
	PRESET_VERY_LOW,
	PRESET_LOW,
	PRESET_MEDIUM,
	PRESET_HIGH,
	PRESET_CUSTOM,
]
const BENCHMARK_PRESET_IDS: Array[String] = ["very_low", "low", "medium", "high"]

const GROUP_VEGETATION: StringName = &"quality_vegetation"
const GROUP_UNDERGROWTH: StringName = &"quality_shadow_undergrowth"
const GROUP_PARTICLES: StringName = &"quality_particles"
const GROUP_FOG_VOLUME: StringName = &"quality_fog_volume"
const GROUP_REFLECTION_PROBE: StringName = &"quality_reflection_probe"
const GROUP_VIS_RANGE: StringName = &"quality_visibility_range"
const GROUP_CLOTH: StringName = &"quality_cloth"
const GROUP_FOOT_IK: StringName = &"quality_foot_ik"
const GROUP_WORLD_ENV: StringName = &"quality_world_environment"
const GROUP_SUN_LIGHT: StringName = &"quality_sun_light"
const GROUP_LOCAL_LIGHTS: StringName = &"quality_local_lights"
const GROUP_LOW_END_MATS: StringName = &"quality_low_end_materials"
const GROUP_FPS_OVERLAY: StringName = &"fps_overlay"

const LOW_END_SHADER_MAP: Dictionary = {
	"res://shaders/terrain_verdant_splat.gdshader": {
		"shader": "res://shaders/low_end/terrain_verdant_splat_low.gdshader",
		"params": ["soil_albedo", "rock_albedo", "stone_albedo", "uv_scale_soil", "uv_scale_rock", "uv_scale_road", "wet_level_y"],
	},
	"res://shaders/stone_moss_triplanar.gdshader": {
		"shader": "res://shaders/low_end/stone_moss_planar_low.gdshader",
		"params": ["stone_albedo", "moss_albedo", "triplanar_scale", "moss_threshold", "moss_sharpness", "moss_tint"],
	},
	"res://shaders/old_growth.gdshader": {
		"shader": "res://shaders/low_end/old_growth_low.gdshader",
		"params": ["bark", "moss_height"],
	},
	"res://shaders/foliage_wind.gdshader": {
		"shader": "res://shaders/low_end/foliage_wind_low.gdshader",
		"params": ["albedo_tex", "alpha_scissor", "wind_strength", "wind_speed", "canopy"],
	},
	"res://shaders/water_river_pbr.gdshader": {
		"shader": "res://shaders/low_end/water_river_low.gdshader",
		"params": ["normal_tex_a", "shallow_color", "deep_color", "foam_color", "flow_speed", "normal_scale"],
	},
}

const META_ORIG_INSTANCE_COUNT: StringName = &"_gfx_orig_visible_instances"
const META_ORIG_CAST_SHADOW: StringName = &"_gfx_orig_cast_shadow"
const META_ORIG_VIS_END: StringName = &"_gfx_orig_vis_end"
const META_ORIG_VIS_MARGIN: StringName = &"_gfx_orig_vis_margin"
const META_ORIG_AMOUNT_RATIO: StringName = &"_gfx_orig_amount_ratio"
const META_ORIG_VISIBLE: StringName = &"_gfx_orig_visible"
const META_ORIG_ENV: StringName = &"_gfx_orig_env"
const META_RUNTIME_ENV: StringName = &"_gfx_runtime_env"
const META_ORIG_SUN: StringName = &"_gfx_orig_sun"
const META_ORIG_MAT_OVERRIDE: StringName = &"_gfx_orig_mat_override"
const META_ORIG_SURF_MATS: StringName = &"_gfx_orig_surf_mats"

const PRESET_PATHS: Dictionary = {
	&"very_low": "res://resources/graphics/preset_very_low.tres",
	&"low": "res://resources/graphics/preset_low.tres",
	&"medium": "res://resources/graphics/preset_medium.tres",
	&"high": "res://resources/graphics/preset_high.tres",
}

const PRESET_LABELS: Dictionary = {
	&"auto": "Otomatis",
	&"very_low": "Sangat Rendah",
	&"low": "Rendah",
	&"medium": "Sedang",
	&"high": "Tinggi",
	&"custom": "Kustom",
}

const RENDERER_LABELS: Dictionary = {
	&"forward_plus": "Forward+ (Vulkan)",
	&"mobile": "Mobile (Vulkan)",
	&"gl_compatibility": "Compatibility (OpenGL)",
}

const SHADOW_TIER_LABELS: Array[String] = [
	"Mati",
	"Sangat Rendah",
	"Rendah",
	"Sedang",
	"Tinggi",
]

const UPSCALING_LABELS: Array[String] = [
	"Bilinear",
	"FSR 1.0",
	"FSR 2.2",
]

const FPS_LIMIT_CHOICES: Array[int] = [30, 45, 60, 0]

## Dynamic resolution smoothing & hysteresis tuning.
const DYN_RES_EVAL_INTERVAL_SEC: float = 0.25
const DYN_RES_STEP: float = 0.05
const DYN_RES_DOWN_RATIO: float = 1.08
const DYN_RES_UP_RATIO: float = 0.78
const DYN_RES_DOWN_COOLDOWN_SEC: float = 0.60
const DYN_RES_UP_COOLDOWN_SEC: float = 1.50
const DYN_RES_EMA_ALPHA: float = 0.20

var _config_path: String = DEFAULT_CONFIG_PATH
var _presets: Dictionary = {}
var _settings: Dictionary = {}
var _preset_mode: StringName = PRESET_AUTO
var _resolved_preset_id: StringName = PRESET_HIGH
var _selected_renderer: StringName = RENDERER_FORWARD_PLUS
var _active_renderer: StringName = RENDERER_FORWARD_PLUS
var _show_fps_overlay: bool = false
var _effective_render_scale: float = 1.0
var _skip_legacy_render_sync: bool = false
var _low_end_shaders: Dictionary = {}
var _low_end_mat_cache: Dictionary = {}

# Dynamic resolution runtime state.
var _dyn_last_tick_usec: int = 0
var _dyn_ema_ms: float = 16.6
var _dyn_eval_accum: float = 0.0
var _dyn_cooldown: float = 0.0
var _dyn_initialized: bool = false


func _ready() -> void:
	# Keep processing while menus pause gameplay so overlay/settings stay responsive.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_active_renderer = _normalize_renderer(StringName(RenderingServer.get_current_rendering_method()))
	_selected_renderer = _active_renderer
	_load_presets()
	load_settings()
	apply_all()
	_update_dynamic_resolution_processing()


func _process(delta: float) -> void:
	if not bool(_settings.get("dynamic_resolution_enabled", false)):
		set_process(false)
		return
	if get_tree().paused:
		_dyn_last_tick_usec = 0
		return

	var now_usec: int = Time.get_ticks_usec()
	var frame_ms: float = 0.0
	if _dyn_last_tick_usec > 0:
		frame_ms = float(now_usec - _dyn_last_tick_usec) * 0.001
	else:
		frame_ms = (delta / maxf(Engine.time_scale, 0.0001)) * 1000.0
	_dyn_last_tick_usec = now_usec

	if frame_ms <= 0.0 or frame_ms > 2000.0:
		return

	if not _dyn_initialized:
		_dyn_ema_ms = frame_ms
		_dyn_initialized = true
	else:
		_dyn_ema_ms = lerpf(_dyn_ema_ms, frame_ms, DYN_RES_EMA_ALPHA)

	var dt_sec: float = frame_ms * 0.001
	_dyn_cooldown = maxf(0.0, _dyn_cooldown - dt_sec)
	_dyn_eval_accum += dt_sec
	if _dyn_eval_accum < DYN_RES_EVAL_INTERVAL_SEC:
		return
	_dyn_eval_accum = 0.0

	if _dyn_cooldown > 0.0:
		return

	var target_ms: float = clampf(float(_settings.get("dynamic_resolution_target_ms", 33.3)), 16.0, 50.0)
	var min_scale: float = clampf(float(_settings.get("dynamic_resolution_min_scale", RENDER_SCALE_MIN)), RENDER_SCALE_MIN, RENDER_SCALE_MAX)
	var max_scale: float = clampf(float(_settings.get("dynamic_resolution_max_scale", RENDER_SCALE_MAX)), min_scale, RENDER_SCALE_MAX)
	var next_scale: float = _effective_render_scale

	if _dyn_ema_ms > target_ms * DYN_RES_DOWN_RATIO and _effective_render_scale > min_scale + 0.001:
		next_scale = maxf(min_scale, _effective_render_scale - DYN_RES_STEP)
		_dyn_cooldown = DYN_RES_DOWN_COOLDOWN_SEC
	elif _dyn_ema_ms < target_ms * DYN_RES_UP_RATIO and _effective_render_scale < max_scale - 0.001:
		next_scale = minf(max_scale, _effective_render_scale + DYN_RES_STEP)
		_dyn_cooldown = DYN_RES_UP_COOLDOWN_SEC

	if absf(next_scale - _effective_render_scale) >= 0.005:
		_effective_render_scale = snappedf(clampf(next_scale, min_scale, max_scale), 0.01)
		var vp: Viewport = get_viewport()
		if vp:
			vp.scaling_3d_scale = _effective_render_scale


func set_config_path_for_test(path: String) -> void:
	_config_path = path


func reset_config_path() -> void:
	_config_path = DEFAULT_CONFIG_PATH


func get_active_renderer() -> StringName:
	return _active_renderer


func get_selected_renderer() -> StringName:
	return _selected_renderer


func get_renderer_label(renderer_id: StringName) -> String:
	return str(RENDERER_LABELS.get(renderer_id, String(renderer_id)))


func requires_renderer_restart() -> bool:
	return _selected_renderer != _active_renderer


func set_selected_renderer(renderer_id: StringName, persist: bool = true) -> void:
	var normalized: StringName = _normalize_renderer(renderer_id)
	if normalized == _selected_renderer:
		return
	_selected_renderer = normalized
	if persist:
		save_settings()
	settings_changed.emit()


func restart_with_configured_renderer() -> Error:
	var args: PackedStringArray = PackedStringArray()
	var existing: PackedStringArray = OS.get_cmdline_args()
	var skip_next: bool = false
	var has_path: bool = false
	for arg: String in existing:
		if skip_next:
			skip_next = false
			continue
		if arg == "--rendering-method":
			skip_next = true
			continue
		if arg.begins_with("--rendering-method="):
			continue
		if arg == "--path":
			has_path = true
		args.append(arg)
	if not has_path and not OS.has_feature("template"):
		args.append("--path")
		args.append(ProjectSettings.globalize_path("res://"))
	args.append("--rendering-method")
	args.append(String(_selected_renderer))

	var pid: int = OS.create_instance(args)
	if pid <= 0:
		push_error("Failed to relaunch with renderer '%s'." % String(_selected_renderer))
		return FAILED
	get_tree().quit()
	return OK


func get_preset_mode() -> StringName:
	return _preset_mode


func get_resolved_preset_id() -> StringName:
	return _resolved_preset_id


func get_preset_label(preset_id: StringName) -> String:
	return str(PRESET_LABELS.get(preset_id, String(preset_id)))


func get_active_preset_label() -> String:
	if _preset_mode == PRESET_AUTO:
		return "%s (%s)" % [get_preset_label(PRESET_AUTO), get_preset_label(_resolved_preset_id)]
	return get_preset_label(_preset_mode)


func get_preset_resource(preset_id: StringName) -> GraphicsPreset:
	return _presets.get(preset_id) as GraphicsPreset


func get_benchmark_preset_ids() -> Array[String]:
	return BENCHMARK_PRESET_IDS.duplicate()


func get_setting(key: String, fallback: Variant = null) -> Variant:
	return _settings.get(key, fallback)


func get_all_settings() -> Dictionary:
	return _settings.duplicate(true)


func get_effective_render_scale() -> float:
	return _effective_render_scale


func get_show_fps_overlay() -> bool:
	return _show_fps_overlay


func set_show_fps_overlay(enabled: bool, persist: bool = true) -> void:
	_show_fps_overlay = enabled
	_apply_fps_overlay()
	if persist:
		save_settings()
	settings_changed.emit()


func is_upscaling_mode_supported(mode: int, renderer_id: StringName = _active_renderer) -> bool:
	if mode == Viewport.SCALING_3D_MODE_BILINEAR:
		return true
	return renderer_id == RENDERER_FORWARD_PLUS or renderer_id == RENDERER_MOBILE


func is_fxaa_supported(renderer_id: StringName = _active_renderer) -> bool:
	return renderer_id == RENDERER_FORWARD_PLUS or renderer_id == RENDERER_MOBILE


func is_ssao_supported(renderer_id: StringName = _active_renderer) -> bool:
	return renderer_id == RENDERER_FORWARD_PLUS or renderer_id == RENDERER_COMPATIBILITY


func is_ssr_supported(renderer_id: StringName = _active_renderer) -> bool:
	return renderer_id == RENDERER_FORWARD_PLUS


func is_volumetric_fog_supported(renderer_id: StringName = _active_renderer) -> bool:
	return renderer_id == RENDERER_FORWARD_PLUS


func detect_recommended_preset_id(adapter_override: String = "") -> StringName:
	var raw_name: String = adapter_override if not adapter_override.is_empty() else RenderingServer.get_video_adapter_name()
	var name_lc: String = raw_name.to_lower()
	if name_lc.is_empty():
		return PRESET_HIGH
	if (
		"celeron" in name_lc
		or "pentium" in name_lc
		or "(jsl)" in name_lc
		or "jasperlake" in name_lc
		or "(glk)" in name_lc
		or "uhd graphics 600" in name_lc
		or "uhd graphics 605" in name_lc
		or "llvmpipe" in name_lc
		or "swiftshader" in name_lc
	):
		return PRESET_VERY_LOW
	if "intel" in name_lc and ("uhd" in name_lc or "hd graphics" in name_lc or "iris" in name_lc):
		return PRESET_LOW
	if (
		("radeon(tm) graphics" in name_lc)
		or ("vega 3" in name_lc)
		or ("vega 6" in name_lc)
		or ("vega 8" in name_lc)
		or ("geforce mx1" in name_lc)
		or ("geforce mx2" in name_lc)
		or ("geforce mx3" in name_lc)
		or ("gt 7" in name_lc)
		or ("gt 10" in name_lc)
	):
		return PRESET_LOW
	return PRESET_HIGH


func load_settings() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	var loaded: bool = FileAccess.file_exists(_config_path) and cfg.load(_config_path) == OK

	var has_graphics_section: bool = loaded and cfg.has_section(SECTION_GRAPHICS)
	var saved_mode: StringName = StringName(str(cfg.get_value(SECTION_GRAPHICS, "preset_mode", "auto")))
	if saved_mode not in PRESET_ORDER:
		saved_mode = PRESET_AUTO

	_selected_renderer = _normalize_renderer(StringName(str(cfg.get_value(SECTION_GRAPHICS, "renderer", String(_active_renderer)))))
	_show_fps_overlay = bool(cfg.get_value(SECTION_GRAPHICS, "show_fps_overlay", false))

	if saved_mode == PRESET_AUTO:
		_preset_mode = PRESET_AUTO
		_resolved_preset_id = detect_recommended_preset_id()
		_copy_preset_into_settings(_resolved_preset_id)
	elif saved_mode == PRESET_CUSTOM:
		_preset_mode = PRESET_CUSTOM
		_resolved_preset_id = detect_recommended_preset_id()
		_copy_preset_into_settings(_resolved_preset_id)
		for key_var: Variant in _settings.keys():
			var key: String = str(key_var)
			if cfg.has_section_key(SECTION_GRAPHICS, key):
				_settings[key] = cfg.get_value(SECTION_GRAPHICS, key)
	else:
		_preset_mode = saved_mode
		_resolved_preset_id = saved_mode
		_copy_preset_into_settings(saved_mode)

	# Honor legacy [game]/render if migrating from an older vale.cfg without [graphics].
	if not has_graphics_section and loaded and cfg.has_section_key(SECTION_GAME, "render"):
		var legacy_render_pct: float = clampf(float(cfg.get_value(SECTION_GAME, "render", 100.0)), RENDER_SCALE_MIN * 100.0, RENDER_SCALE_MAX * 100.0)
		var preset_render_pct: float = roundf(float(_settings.get("render_scale", 1.0)) * 100.0)
		if absf(legacy_render_pct - preset_render_pct) >= 1.0 and legacy_render_pct < 99.5:
			_settings["render_scale"] = legacy_render_pct / 100.0
			_preset_mode = PRESET_CUSTOM

	_clamp_settings()
	_effective_render_scale = float(_settings.get("render_scale", 1.0))


func save_settings() -> Error:
	var cfg: ConfigFile = ConfigFile.new()
	if FileAccess.file_exists(_config_path):
		cfg.load(_config_path)

	cfg.set_value(SECTION_GRAPHICS, "preset_mode", String(_preset_mode))
	cfg.set_value(SECTION_GRAPHICS, "renderer", String(_selected_renderer))
	cfg.set_value(SECTION_GRAPHICS, "show_fps_overlay", _show_fps_overlay)
	for key_var: Variant in _settings.keys():
		var key: String = str(key_var)
		cfg.set_value(SECTION_GRAPHICS, key, _settings[key])

	# Mirror render scale to legacy [game]/render so older tooling stays consistent.
	if not _skip_legacy_render_sync:
		cfg.set_value(SECTION_GAME, "render", roundi(float(_settings.get("render_scale", 1.0)) * 100.0))

	var err: Error = cfg.save(_config_path)
	if err != OK:
		push_warning("Cannot save graphics settings to '%s' (err %d)." % [_config_path, err])
	return err


func apply_preset_by_id(preset_id: String, persist: bool = false) -> void:
	apply_preset(StringName(preset_id), persist)


func apply_preset(preset_id: StringName, persist: bool = true) -> void:
	if preset_id == PRESET_AUTO:
		_preset_mode = PRESET_AUTO
		_resolved_preset_id = detect_recommended_preset_id()
		_copy_preset_into_settings(_resolved_preset_id)
	elif preset_id == PRESET_CUSTOM:
		_preset_mode = PRESET_CUSTOM
	elif _presets.has(preset_id):
		_preset_mode = preset_id
		_resolved_preset_id = preset_id
		_copy_preset_into_settings(preset_id)
	else:
		push_warning("Unknown graphics preset '%s'." % String(preset_id))
		return

	_clamp_settings()
	_effective_render_scale = float(_settings.get("render_scale", 1.0))
	_reset_dynamic_resolution_state()
	apply_all()
	_update_dynamic_resolution_processing()
	if persist:
		save_settings()
	preset_changed.emit(_preset_mode)
	settings_changed.emit()


func set_setting(key: String, value: Variant, persist: bool = true, mark_custom: bool = true) -> void:
	if not _settings.has(key):
		push_warning("Unknown graphics setting key '%s'." % key)
		return
	_settings[key] = value
	if mark_custom and _preset_mode != PRESET_CUSTOM:
		_preset_mode = PRESET_CUSTOM
		preset_changed.emit(_preset_mode)
	_clamp_settings()
	if key == "render_scale":
		_effective_render_scale = float(_settings["render_scale"])
		_reset_dynamic_resolution_state()
	elif key in ["dynamic_resolution_enabled", "dynamic_resolution_min_scale", "dynamic_resolution_max_scale", "dynamic_resolution_target_ms"]:
		if key == "dynamic_resolution_enabled" and not bool(_settings["dynamic_resolution_enabled"]):
			_effective_render_scale = float(_settings["render_scale"])
		_reset_dynamic_resolution_state()
	apply_all()
	_update_dynamic_resolution_processing()
	if persist:
		save_settings()
	settings_changed.emit()


func apply_shadow_tier(tier: int, persist: bool = true) -> void:
	var clamped: int = clampi(tier, 0, 4)
	_settings["shadow_quality"] = clamped
	match clamped:
		0:
			_settings["shadow_atlas_size"] = 512
			_settings["shadow_splits"] = DirectionalLight3D.SHADOW_ORTHOGONAL
			_settings["shadow_max_distance"] = 0.0
			_settings["shadow_soft_filter_quality"] = RenderingServer.SHADOW_QUALITY_HARD
			_settings["shadow_blend_splits"] = false
			_settings["shadow_blur"] = 0.0
			_settings["undergrowth_cast_shadows"] = false
		1:
			_settings["shadow_atlas_size"] = 512
			_settings["shadow_splits"] = DirectionalLight3D.SHADOW_ORTHOGONAL
			_settings["shadow_max_distance"] = 30.0
			_settings["shadow_soft_filter_quality"] = RenderingServer.SHADOW_QUALITY_HARD
			_settings["shadow_blend_splits"] = false
			_settings["shadow_blur"] = 0.5
			_settings["undergrowth_cast_shadows"] = false
		2:
			_settings["shadow_atlas_size"] = 1024
			_settings["shadow_splits"] = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
			_settings["shadow_max_distance"] = 50.0
			_settings["shadow_soft_filter_quality"] = RenderingServer.SHADOW_QUALITY_HARD
			_settings["shadow_blend_splits"] = false
			_settings["shadow_blur"] = 0.8
			_settings["undergrowth_cast_shadows"] = false
		3:
			_settings["shadow_atlas_size"] = 2048
			_settings["shadow_splits"] = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
			_settings["shadow_max_distance"] = 90.0
			_settings["shadow_soft_filter_quality"] = RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW
			_settings["shadow_blend_splits"] = false
			_settings["shadow_blur"] = 1.2
			_settings["undergrowth_cast_shadows"] = false
		4:
			_settings["shadow_atlas_size"] = 4096
			_settings["shadow_splits"] = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
			_settings["shadow_max_distance"] = 160.0
			_settings["shadow_soft_filter_quality"] = RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM
			_settings["shadow_blend_splits"] = true
			_settings["shadow_blur"] = 1.6
			_settings["undergrowth_cast_shadows"] = true

	if _preset_mode != PRESET_CUSTOM:
		_preset_mode = PRESET_CUSTOM
		preset_changed.emit(_preset_mode)
	apply_all()
	if persist:
		save_settings()
	settings_changed.emit()


func restore_defaults(persist: bool = true) -> void:
	_selected_renderer = RENDERER_FORWARD_PLUS
	_show_fps_overlay = false
	apply_preset(PRESET_AUTO, persist)


func register_world(world_root: Node) -> void:
	if not world_root or not is_instance_valid(world_root):
		return
	var stack: Array[Node] = [world_root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		for child: Node in node.get_children():
			stack.append(child)

		if node is MultiMeshInstance3D:
			var mmi: MultiMeshInstance3D = node as MultiMeshInstance3D
			if not mmi.is_in_group(GROUP_VEGETATION):
				mmi.add_to_group(GROUP_VEGETATION)
			if mmi.multimesh and not mmi.has_meta(META_ORIG_INSTANCE_COUNT):
				mmi.set_meta(META_ORIG_INSTANCE_COUNT, mmi.multimesh.visible_instance_count)
			if str(mmi.name).begins_with("UndergrowthMM") or mmi.is_in_group(GROUP_UNDERGROWTH):
				if not mmi.is_in_group(GROUP_UNDERGROWTH):
					mmi.add_to_group(GROUP_UNDERGROWTH)
				if not mmi.has_meta(META_ORIG_CAST_SHADOW):
					mmi.set_meta(META_ORIG_CAST_SHADOW, mmi.cast_shadow)
		elif node is GPUParticles3D:
			var gp: GPUParticles3D = node as GPUParticles3D
			if not gp.is_in_group(GROUP_PARTICLES):
				gp.add_to_group(GROUP_PARTICLES)
			if not gp.has_meta(META_ORIG_AMOUNT_RATIO):
				gp.set_meta(META_ORIG_AMOUNT_RATIO, gp.amount_ratio)
		elif node is FogVolume:
			var fv: FogVolume = node as FogVolume
			if not fv.is_in_group(GROUP_FOG_VOLUME):
				fv.add_to_group(GROUP_FOG_VOLUME)
			if not fv.has_meta(META_ORIG_VISIBLE):
				fv.set_meta(META_ORIG_VISIBLE, fv.visible)
		elif node is ReflectionProbe:
			var rp: ReflectionProbe = node as ReflectionProbe
			if not rp.is_in_group(GROUP_REFLECTION_PROBE):
				rp.add_to_group(GROUP_REFLECTION_PROBE)
			if not rp.has_meta(META_ORIG_VISIBLE):
				rp.set_meta(META_ORIG_VISIBLE, rp.visible)
		elif node is WorldEnvironment:
			var we: WorldEnvironment = node as WorldEnvironment
			if not we.is_in_group(GROUP_WORLD_ENV):
				we.add_to_group(GROUP_WORLD_ENV)
			if we.environment and not we.has_meta(META_ORIG_ENV):
				we.set_meta(META_ORIG_ENV, we.environment)
				var runtime_env: Environment = we.environment.duplicate() as Environment
				we.set_meta(META_RUNTIME_ENV, runtime_env)
				we.environment = runtime_env
		elif node is DirectionalLight3D:
			var sun: DirectionalLight3D = node as DirectionalLight3D
			if not sun.is_in_group(GROUP_SUN_LIGHT):
				sun.add_to_group(GROUP_SUN_LIGHT)
			if not sun.has_meta(META_ORIG_SUN):
				sun.set_meta(META_ORIG_SUN, {
					"shadow_enabled": sun.shadow_enabled,
					"directional_shadow_mode": sun.directional_shadow_mode,
					"directional_shadow_max_distance": sun.directional_shadow_max_distance,
					"directional_shadow_blend_splits": sun.directional_shadow_blend_splits,
					"shadow_blur": sun.shadow_blur,
				})
		elif node is HeroClothController:
			if not node.is_in_group(GROUP_CLOTH):
				node.add_to_group(GROUP_CLOTH)
		elif node is HeroFootIK:
			if not node.is_in_group(GROUP_FOOT_IK):
				node.add_to_group(GROUP_FOOT_IK)
		elif node is OmniLight3D or node is SpotLight3D:
			var light: Light3D = node as Light3D
			if not light.is_in_group(GROUP_LOCAL_LIGHTS):
				light.add_to_group(GROUP_LOCAL_LIGHTS)
			if not light.has_meta(META_ORIG_VISIBLE):
				light.set_meta(META_ORIG_VISIBLE, light.visible)

		if node is MeshInstance3D:
			_register_low_end_material_targets(node as MeshInstance3D)
		elif node is MultiMeshInstance3D:
			_register_low_end_material_targets(node as MultiMeshInstance3D)

		if node is GeometryInstance3D:
			var gi: GeometryInstance3D = node as GeometryInstance3D
			if gi.visibility_range_end > 0.0 and not gi.has_meta(META_ORIG_VIS_END):
				gi.set_meta(META_ORIG_VIS_END, gi.visibility_range_end)
				gi.set_meta(META_ORIG_VIS_MARGIN, gi.visibility_range_end_margin)
				if not gi.is_in_group(GROUP_VIS_RANGE):
					gi.add_to_group(GROUP_VIS_RANGE)


func apply_all() -> void:
	_apply_viewport_and_display()
	_apply_rendering_server()
	_apply_world_environments()
	_apply_sun_lights()
	_apply_local_lights()
	_apply_low_end_materials()
	_apply_vegetation()
	_apply_visibility_ranges()
	_apply_particles()
	_apply_fog_volumes()
	_apply_reflection_probes()
	_apply_character_modifiers()
	_apply_fps_overlay()


func _apply_viewport_and_display() -> void:
	var vp: Viewport = get_viewport()
	if vp:
		var scale_target: float = _effective_render_scale if bool(_settings.get("dynamic_resolution_enabled", false)) else float(_settings.get("render_scale", 1.0))
		vp.scaling_3d_scale = clampf(scale_target, RENDER_SCALE_MIN, RENDER_SCALE_MAX)

		var req_mode: int = int(_settings.get("upscaling_mode", Viewport.SCALING_3D_MODE_BILINEAR))
		if not is_upscaling_mode_supported(req_mode):
			req_mode = Viewport.SCALING_3D_MODE_BILINEAR
		vp.scaling_3d_mode = req_mode as Viewport.Scaling3DMode

		vp.msaa_3d = clampi(int(_settings.get("msaa_3d", Viewport.MSAA_2X)), 0, 3) as Viewport.MSAA

		var fxaa: bool = bool(_settings.get("fxaa_enabled", true)) and is_fxaa_supported()
		vp.screen_space_aa = (Viewport.SCREEN_SPACE_AA_FXAA if fxaa else Viewport.SCREEN_SPACE_AA_DISABLED) as Viewport.ScreenSpaceAA

		vp.anisotropic_filtering_level = clampi(int(_settings.get("anisotropy_level", Viewport.ANISOTROPY_16X)), 0, 4) as Viewport.AnisotropicFiltering
		vp.mesh_lod_threshold = clampf(float(_settings.get("mesh_lod_threshold", 1.0)), 0.0, 10.0)

	Engine.max_fps = maxi(0, int(_settings.get("fps_limit", 0)))
	if DisplayServer.get_name() != "headless":
		var vsync: int = clampi(int(_settings.get("vsync_mode", DisplayServer.VSYNC_ENABLED)), 0, 3)
		DisplayServer.window_set_vsync_mode(vsync as DisplayServer.VSyncMode)


func _apply_rendering_server() -> void:
	var atlas_size: int = clampi(int(_settings.get("shadow_atlas_size", 4096)), 512, 8192)
	var soft_q: int = clampi(int(_settings.get("shadow_soft_filter_quality", RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM)), 0, 4)
	RenderingServer.directional_shadow_atlas_set_size(atlas_size, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(soft_q as RenderingServer.ShadowQuality)
	RenderingServer.positional_soft_shadow_filter_set_quality(soft_q as RenderingServer.ShadowQuality)

	if is_ssao_supported():
		var ssao_q: int = clampi(int(_settings.get("ssao_quality", RenderingServer.ENV_SSAO_QUALITY_MEDIUM)), 0, 3)
		RenderingServer.environment_set_ssao_quality(ssao_q as RenderingServer.EnvironmentSSAOQuality, true, 0.5, 2, 50.0, 300.0)

	if is_volumetric_fog_supported():
		var vf_size: int = clampi(int(_settings.get("volumetric_fog_volume_size", 128)), 32, 256)
		RenderingServer.environment_set_volumetric_fog_volume_size(vf_size, vf_size)


func _apply_world_environments() -> void:
	var use_ssao: bool = bool(_settings.get("ssao_enabled", true)) and is_ssao_supported()
	var use_ssr: bool = bool(_settings.get("ssr_enabled", true)) and is_ssr_supported()
	var use_glow: bool = bool(_settings.get("glow_enabled", true))
	var use_fog: bool = bool(_settings.get("fog_enabled", true))
	var use_vfog: bool = bool(_settings.get("volumetric_fog_enabled", true)) and is_volumetric_fog_supported()
	var ssr_steps: int = clampi(int(_settings.get("ssr_max_steps", 32)), 8, 64)

	for node: Node in get_tree().get_nodes_in_group(GROUP_WORLD_ENV):
		var we: WorldEnvironment = node as WorldEnvironment
		if not we or not is_instance_valid(we):
			continue
		var orig_env: Environment = we.get_meta(META_ORIG_ENV, null) as Environment
		var runtime_env: Environment = we.get_meta(META_RUNTIME_ENV, null) as Environment
		if not orig_env or not runtime_env:
			continue
		we.environment = runtime_env
		runtime_env.ssao_enabled = orig_env.ssao_enabled and use_ssao
		runtime_env.ssr_enabled = orig_env.ssr_enabled and use_ssr
		runtime_env.ssr_max_steps = mini(orig_env.ssr_max_steps, ssr_steps) if ssr_steps < orig_env.ssr_max_steps else ssr_steps
		runtime_env.glow_enabled = orig_env.glow_enabled and use_glow
		runtime_env.fog_enabled = orig_env.fog_enabled and use_fog
		runtime_env.volumetric_fog_enabled = orig_env.volumetric_fog_enabled and use_vfog


func _apply_sun_lights() -> void:
	var shadow_q: int = int(_settings.get("shadow_quality", 4))
	var splits: int = clampi(int(_settings.get("shadow_splits", DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS)), 0, 2)
	var max_dist: float = maxf(0.0, float(_settings.get("shadow_max_distance", 160.0)))
	var blend_splits: bool = bool(_settings.get("shadow_blend_splits", true))
	var blur: float = maxf(0.0, float(_settings.get("shadow_blur", 1.6)))

	for node: Node in get_tree().get_nodes_in_group(GROUP_SUN_LIGHT):
		var sun: DirectionalLight3D = node as DirectionalLight3D
		if not sun or not is_instance_valid(sun):
			continue
		var orig: Dictionary = sun.get_meta(META_ORIG_SUN, {}) as Dictionary
		var orig_shadow: bool = bool(orig.get("shadow_enabled", true))
		if shadow_q <= 0 or not orig_shadow:
			sun.shadow_enabled = false
		else:
			sun.shadow_enabled = true
			sun.directional_shadow_mode = splits as DirectionalLight3D.ShadowMode
			sun.directional_shadow_max_distance = max_dist
			sun.directional_shadow_blend_splits = blend_splits
			sun.shadow_blur = blur


func _apply_local_lights() -> void:
	var lights_on: bool = bool(_settings.get("local_lights_enabled", true))
	for node: Node in get_tree().get_nodes_in_group(GROUP_LOCAL_LIGHTS):
		var light: Light3D = node as Light3D
		if not light or not is_instance_valid(light):
			continue
		var orig_vis: bool = bool(light.get_meta(META_ORIG_VISIBLE, true))
		light.visible = orig_vis and lights_on


func _register_low_end_material_targets(gi: GeometryInstance3D) -> void:
	var matched: bool = false
	if gi.material_override is ShaderMaterial:
		var sm: ShaderMaterial = gi.material_override as ShaderMaterial
		if sm.shader and LOW_END_SHADER_MAP.has(sm.shader.resource_path):
			if not gi.has_meta(META_ORIG_MAT_OVERRIDE):
				gi.set_meta(META_ORIG_MAT_OVERRIDE, sm)
			matched = true

	if gi is MeshInstance3D:
		var mi: MeshInstance3D = gi as MeshInstance3D
		var surf_map: Dictionary = {}
		for idx: int in mi.get_surface_override_material_count():
			var mat: Material = mi.get_surface_override_material(idx)
			if mat is ShaderMaterial:
				var ssm: ShaderMaterial = mat as ShaderMaterial
				if ssm.shader and LOW_END_SHADER_MAP.has(ssm.shader.resource_path):
					surf_map[idx] = ssm
		if not surf_map.is_empty():
			if not mi.has_meta(META_ORIG_SURF_MATS):
				mi.set_meta(META_ORIG_SURF_MATS, surf_map)
			matched = true

	if matched and not gi.is_in_group(GROUP_LOW_END_MATS):
		gi.add_to_group(GROUP_LOW_END_MATS)


func _get_or_create_low_end_material(orig_mat: ShaderMaterial) -> ShaderMaterial:
	if _low_end_mat_cache.has(orig_mat):
		return _low_end_mat_cache[orig_mat] as ShaderMaterial
	if not orig_mat.shader:
		return orig_mat
	var src_path: String = orig_mat.shader.resource_path
	if not LOW_END_SHADER_MAP.has(src_path):
		return orig_mat
	var spec: Dictionary = LOW_END_SHADER_MAP[src_path] as Dictionary
	var target_path: String = str(spec["shader"])
	var shader_res: Shader = _low_end_shaders.get(target_path) as Shader
	if not shader_res:
		shader_res = ResourceLoader.load(target_path) as Shader
		if not shader_res:
			push_warning("Missing low-end fallback shader '%s'." % target_path)
			return orig_mat
		_low_end_shaders[target_path] = shader_res

	var low_mat: ShaderMaterial = ShaderMaterial.new()
	low_mat.shader = shader_res
	low_mat.resource_name = orig_mat.resource_name + "_LowEnd"
	var params: Array = spec["params"] as Array
	for param_var: Variant in params:
		var param_name: StringName = StringName(str(param_var))
		var val: Variant = orig_mat.get_shader_parameter(param_name)
		if val != null:
			low_mat.set_shader_parameter(param_name, val)

	_low_end_mat_cache[orig_mat] = low_mat
	return low_mat


func _apply_low_end_materials() -> void:
	var use_low: bool = bool(_settings.get("use_low_end_shaders", false))
	for node: Node in get_tree().get_nodes_in_group(GROUP_LOW_END_MATS):
		var gi: GeometryInstance3D = node as GeometryInstance3D
		if not gi or not is_instance_valid(gi):
			continue
		if gi.has_meta(META_ORIG_MAT_OVERRIDE):
			var orig_ov: ShaderMaterial = gi.get_meta(META_ORIG_MAT_OVERRIDE) as ShaderMaterial
			if orig_ov:
				gi.material_override = _get_or_create_low_end_material(orig_ov) if use_low else orig_ov
		if gi is MeshInstance3D and gi.has_meta(META_ORIG_SURF_MATS):
			var mi: MeshInstance3D = gi as MeshInstance3D
			var surf_map: Dictionary = gi.get_meta(META_ORIG_SURF_MATS) as Dictionary
			for idx_var: Variant in surf_map.keys():
				var idx: int = int(idx_var)
				var orig_surf: ShaderMaterial = surf_map[idx_var] as ShaderMaterial
				if orig_surf:
					mi.set_surface_override_material(idx, _get_or_create_low_end_material(orig_surf) if use_low else orig_surf)


func _apply_vegetation() -> void:
	var density: float = clampf(float(_settings.get("vegetation_density", 1.0)), 0.15, 1.0)
	var undergrowth_shadows: bool = bool(_settings.get("undergrowth_cast_shadows", true)) and int(_settings.get("shadow_quality", 4)) > 0

	for node: Node in get_tree().get_nodes_in_group(GROUP_VEGETATION):
		var mmi: MultiMeshInstance3D = node as MultiMeshInstance3D
		if not mmi or not is_instance_valid(mmi) or not mmi.multimesh:
			continue
		var mm: MultiMesh = mmi.multimesh
		var orig_vis: int = int(mmi.get_meta(META_ORIG_INSTANCE_COUNT, -1))
		if density >= 0.999:
			mm.visible_instance_count = orig_vis
		else:
			var base_count: int = mm.instance_count if orig_vis < 0 else mini(orig_vis, mm.instance_count)
			mm.visible_instance_count = clampi(int(round(float(base_count) * density)), 0, base_count)

	for node: Node in get_tree().get_nodes_in_group(GROUP_UNDERGROWTH):
		var ummi: MultiMeshInstance3D = node as MultiMeshInstance3D
		if not ummi or not is_instance_valid(ummi):
			continue
		var orig_cast: int = int(ummi.get_meta(META_ORIG_CAST_SHADOW, GeometryInstance3D.SHADOW_CASTING_SETTING_ON))
		ummi.cast_shadow = (orig_cast if undergrowth_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF) as GeometryInstance3D.ShadowCastingSetting


func _apply_visibility_ranges() -> void:
	var vis_scale: float = clampf(float(_settings.get("visibility_range_scale", 1.0)), 0.35, 1.0)
	for node: Node in get_tree().get_nodes_in_group(GROUP_VIS_RANGE):
		var gi: GeometryInstance3D = node as GeometryInstance3D
		if not gi or not is_instance_valid(gi):
			continue
		var orig_end: float = float(gi.get_meta(META_ORIG_VIS_END, 0.0))
		var orig_margin: float = float(gi.get_meta(META_ORIG_VIS_MARGIN, 0.0))
		if orig_end > 0.0:
			gi.visibility_range_end = orig_end * vis_scale
			gi.visibility_range_end_margin = orig_margin * vis_scale


func _apply_particles() -> void:
	var ratio: float = clampf(float(_settings.get("particle_amount_ratio", 1.0)), 0.10, 1.0)
	for node: Node in get_tree().get_nodes_in_group(GROUP_PARTICLES):
		var gp: GPUParticles3D = node as GPUParticles3D
		if not gp or not is_instance_valid(gp):
			continue
		var orig_ratio: float = float(gp.get_meta(META_ORIG_AMOUNT_RATIO, 1.0))
		gp.amount_ratio = clampf(orig_ratio * ratio, 0.05, 1.0)


func _apply_fog_volumes() -> void:
	var allow_fv: bool = bool(_settings.get("fog_volumes_enabled", true)) and is_volumetric_fog_supported()
	for node: Node in get_tree().get_nodes_in_group(GROUP_FOG_VOLUME):
		var fv: FogVolume = node as FogVolume
		if not fv or not is_instance_valid(fv):
			continue
		var orig_vis: bool = bool(fv.get_meta(META_ORIG_VISIBLE, true))
		fv.visible = orig_vis and allow_fv


func _apply_reflection_probes() -> void:
	var allow_rp: bool = bool(_settings.get("reflection_probes_enabled", true))
	for node: Node in get_tree().get_nodes_in_group(GROUP_REFLECTION_PROBE):
		var rp: ReflectionProbe = node as ReflectionProbe
		if not rp or not is_instance_valid(rp):
			continue
		var orig_vis: bool = bool(rp.get_meta(META_ORIG_VISIBLE, true))
		rp.visible = orig_vis and allow_rp


func _apply_character_modifiers() -> void:
	var cloth_on: bool = bool(_settings.get("cloth_enabled", true))
	for node: Node in get_tree().get_nodes_in_group(GROUP_CLOTH):
		var cloth: HeroClothController = node as HeroClothController
		if not cloth or not is_instance_valid(cloth):
			continue
		cloth.active = cloth_on
		cloth.set_physics_process(cloth_on)
		if not cloth_on:
			cloth.external_force = Vector3.ZERO

	var ik_on: bool = bool(_settings.get("foot_ik_enabled", true))
	for node: Node in get_tree().get_nodes_in_group(GROUP_FOOT_IK):
		var ik: HeroFootIK = node as HeroFootIK
		if not ik or not is_instance_valid(ik):
			continue
		ik.enabled = ik_on


func _apply_fps_overlay() -> void:
	for node: Node in get_tree().get_nodes_in_group(GROUP_FPS_OVERLAY):
		if node and is_instance_valid(node) and node.has_method(&"set_overlay_visible"):
			node.call(&"set_overlay_visible", _show_fps_overlay)


func _load_presets() -> void:
	_presets.clear()
	for id_var: Variant in PRESET_PATHS.keys():
		var preset_id: StringName = id_var as StringName
		var path: String = str(PRESET_PATHS[preset_id])
		var res: Resource = ResourceLoader.load(path)
		if res is GraphicsPreset:
			_presets[preset_id] = res
		else:
			push_error("Missing or invalid GraphicsPreset resource at '%s'." % path)


func _copy_preset_into_settings(preset_id: StringName) -> void:
	var preset: GraphicsPreset = _presets.get(preset_id) as GraphicsPreset
	if not preset:
		preset = _presets.get(PRESET_HIGH) as GraphicsPreset
	if not preset:
		push_error("No GraphicsPreset resources loaded.")
		return
	_settings = preset.to_settings_dict()


func _clamp_settings() -> void:
	_settings["render_scale"] = clampf(float(_settings.get("render_scale", 1.0)), RENDER_SCALE_MIN, RENDER_SCALE_MAX)
	var min_dyn: float = clampf(float(_settings.get("dynamic_resolution_min_scale", RENDER_SCALE_MIN)), RENDER_SCALE_MIN, RENDER_SCALE_MAX)
	var max_dyn: float = clampf(float(_settings.get("dynamic_resolution_max_scale", RENDER_SCALE_MAX)), min_dyn, RENDER_SCALE_MAX)
	_settings["dynamic_resolution_min_scale"] = min_dyn
	_settings["dynamic_resolution_max_scale"] = max_dyn
	_settings["dynamic_resolution_target_ms"] = clampf(float(_settings.get("dynamic_resolution_target_ms", 33.3)), 16.0, 50.0)
	_settings["upscaling_mode"] = clampi(int(_settings.get("upscaling_mode", 0)), 0, 2)
	_settings["fps_limit"] = maxi(0, int(_settings.get("fps_limit", 0)))
	_settings["vsync_mode"] = clampi(int(_settings.get("vsync_mode", 1)), 0, 3)
	_settings["shadow_quality"] = clampi(int(_settings.get("shadow_quality", 4)), 0, 4)
	_settings["shadow_atlas_size"] = clampi(int(_settings.get("shadow_atlas_size", 4096)), 512, 8192)
	_settings["shadow_splits"] = clampi(int(_settings.get("shadow_splits", 2)), 0, 2)
	_settings["shadow_max_distance"] = clampf(float(_settings.get("shadow_max_distance", 160.0)), 0.0, 200.0)
	_settings["shadow_soft_filter_quality"] = clampi(int(_settings.get("shadow_soft_filter_quality", 3)), 0, 4)
	_settings["shadow_blur"] = clampf(float(_settings.get("shadow_blur", 1.6)), 0.0, 3.0)
	_settings["visibility_range_scale"] = clampf(float(_settings.get("visibility_range_scale", 1.0)), 0.35, 1.0)
	_settings["mesh_lod_threshold"] = clampf(float(_settings.get("mesh_lod_threshold", 1.0)), 0.0, 10.0)
	_settings["vegetation_density"] = clampf(float(_settings.get("vegetation_density", 1.0)), 0.15, 1.0)
	_settings["msaa_3d"] = clampi(int(_settings.get("msaa_3d", 1)), 0, 3)
	_settings["anisotropy_level"] = clampi(int(_settings.get("anisotropy_level", 4)), 0, 4)
	_settings["ssao_quality"] = clampi(int(_settings.get("ssao_quality", 2)), 0, 3)
	_settings["ssr_max_steps"] = clampi(int(_settings.get("ssr_max_steps", 32)), 8, 64)
	_settings["volumetric_fog_volume_size"] = clampi(int(_settings.get("volumetric_fog_volume_size", 128)), 32, 256)
	_settings["particle_amount_ratio"] = clampf(float(_settings.get("particle_amount_ratio", 1.0)), 0.10, 1.0)


func _normalize_renderer(renderer_id: StringName) -> StringName:
	if renderer_id in RENDERERS:
		return renderer_id
	return RENDERER_FORWARD_PLUS


func _update_dynamic_resolution_processing() -> void:
	set_process(bool(_settings.get("dynamic_resolution_enabled", false)))


func _reset_dynamic_resolution_state() -> void:
	_dyn_last_tick_usec = 0
	_dyn_eval_accum = 0.0
	_dyn_cooldown = 0.0
	_dyn_initialized = false
