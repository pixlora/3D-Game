class_name GraphicsPreset
extends Resource
## Data-driven graphics quality preset applied at runtime by GraphicsSettings.
## Presets never mutate source assets (.glb, .png, .tres materials, or core shaders).

@export_group("Identity")
@export var id: StringName = &"high"
@export var display_name: String = "Tinggi"
@export var description: String = ""

@export_group("Resolution & Frame Pacing")
@export_range(0.60, 1.00, 0.05) var render_scale: float = 1.0
## 0 = Bilinear, 1 = FSR 1.0 (Forward+/Mobile only), 2 = FSR 2.2 (Forward+/Mobile only).
@export_range(0, 2, 1) var upscaling_mode: int = 0
## 0 = unlimited, otherwise 30 / 45 / 60 FPS cap.
@export var fps_limit: int = 0
## Matches DisplayServer.VSyncMode (0 = Off, 1 = Enabled, 2 = Adaptive, 3 = Mailbox).
@export_range(0, 3, 1) var vsync_mode: int = 1
@export var dynamic_resolution_enabled: bool = false
@export_range(0.60, 1.00, 0.05) var dynamic_resolution_min_scale: float = 0.60
@export_range(0.60, 1.00, 0.05) var dynamic_resolution_max_scale: float = 1.00
@export_range(16.0, 50.0, 0.5) var dynamic_resolution_target_ms: float = 33.3

@export_group("Shadows")
## 0 = Off, 1 = Very Low, 2 = Low, 3 = Medium, 4 = High.
@export_range(0, 4, 1) var shadow_quality: int = 4
@export var shadow_atlas_size: int = 4096
## Matches DirectionalLight3D.ShadowMode (0 = Orthogonal, 1 = 2 Splits, 2 = 4 Splits).
@export_range(0, 2, 1) var shadow_splits: int = 2
@export_range(0.0, 200.0, 5.0) var shadow_max_distance: float = 160.0
## Matches RenderingServer.ShadowQuality (0 = Hard, 1..4 = Soft Very Low..High).
@export_range(0, 4, 1) var shadow_soft_filter_quality: int = 3
@export var shadow_blend_splits: bool = true
@export_range(0.0, 3.0, 0.1) var shadow_blur: float = 1.6
@export var undergrowth_cast_shadows: bool = true

@export_group("Geometry & Filtering")
@export_range(0.35, 1.00, 0.05) var visibility_range_scale: float = 1.0
@export_range(0.0, 10.0, 0.25) var mesh_lod_threshold: float = 1.0
@export_range(0.15, 1.00, 0.05) var vegetation_density: float = 1.0
## Matches Viewport.MSAA (0 = Disabled, 1 = 2x, 2 = 4x, 3 = 8x).
@export_range(0, 3, 1) var msaa_3d: int = 1
@export var fxaa_enabled: bool = true
## Matches Viewport.AnisotropicFiltering (0 = Off, 1 = 2x, 2 = 4x, 3 = 8x, 4 = 16x).
@export_range(0, 4, 1) var anisotropy_level: int = 4

@export_group("Atmosphere & Post")
@export var ssao_enabled: bool = true
## Matches RenderingServer.EnvironmentSSAOQuality (0 = VL, 1 = Low, 2 = Medium, 3 = High).
@export_range(0, 3, 1) var ssao_quality: int = 2
@export var ssr_enabled: bool = true
@export_range(8, 64, 4) var ssr_max_steps: int = 32
@export var glow_enabled: bool = true
@export var fog_enabled: bool = true
@export var volumetric_fog_enabled: bool = true
@export var volumetric_fog_volume_size: int = 128
@export var fog_volumes_enabled: bool = true
@export var reflection_probes_enabled: bool = true

@export_group("VFX & Character CPU")
@export_range(0.10, 1.00, 0.05) var particle_amount_ratio: float = 1.0
@export var cloth_enabled: bool = true
@export var foot_ik_enabled: bool = true

@export_group("Low-End Runtime Fallbacks")
## Swaps heavy PBR shaders to lightweight runtime equivalents without touching source assets.
@export var use_low_end_shaders: bool = false
@export var local_lights_enabled: bool = true


func to_settings_dict() -> Dictionary:
	return {
		"render_scale": render_scale,
		"upscaling_mode": upscaling_mode,
		"fps_limit": fps_limit,
		"vsync_mode": vsync_mode,
		"dynamic_resolution_enabled": dynamic_resolution_enabled,
		"dynamic_resolution_min_scale": dynamic_resolution_min_scale,
		"dynamic_resolution_max_scale": dynamic_resolution_max_scale,
		"dynamic_resolution_target_ms": dynamic_resolution_target_ms,
		"shadow_quality": shadow_quality,
		"shadow_atlas_size": shadow_atlas_size,
		"shadow_splits": shadow_splits,
		"shadow_max_distance": shadow_max_distance,
		"shadow_soft_filter_quality": shadow_soft_filter_quality,
		"shadow_blend_splits": shadow_blend_splits,
		"shadow_blur": shadow_blur,
		"undergrowth_cast_shadows": undergrowth_cast_shadows,
		"visibility_range_scale": visibility_range_scale,
		"mesh_lod_threshold": mesh_lod_threshold,
		"vegetation_density": vegetation_density,
		"msaa_3d": msaa_3d,
		"fxaa_enabled": fxaa_enabled,
		"anisotropy_level": anisotropy_level,
		"ssao_enabled": ssao_enabled,
		"ssao_quality": ssao_quality,
		"ssr_enabled": ssr_enabled,
		"ssr_max_steps": ssr_max_steps,
		"glow_enabled": glow_enabled,
		"fog_enabled": fog_enabled,
		"volumetric_fog_enabled": volumetric_fog_enabled,
		"volumetric_fog_volume_size": volumetric_fog_volume_size,
		"fog_volumes_enabled": fog_volumes_enabled,
		"reflection_probes_enabled": reflection_probes_enabled,
		"particle_amount_ratio": particle_amount_ratio,
		"cloth_enabled": cloth_enabled,
		"foot_ik_enabled": foot_ik_enabled,
		"use_low_end_shaders": use_low_end_shaders,
		"local_lights_enabled": local_lights_enabled,
	}
