class_name HeroClothController
extends SpringBoneSimulator3D

## Configures multi-chain real-time cloth dynamics and leg/torso collision
## capsules on HeroWarriorSkeleton so cape, tabard, and skirt drape naturally.

@export var controller: PlayerController
@export_range(0.0, 2.0, 0.05) var wind_strength: float = 0.18
@export_range(0.0, 1.0, 0.02) var movement_drag_scale: float = 0.065

var _wind_time: float = 0.0


func _ready() -> void:
	var skeleton: Skeleton3D = get_parent() as Skeleton3D
	if not skeleton or not is_instance_valid(skeleton):
		push_warning("HeroClothController requires Skeleton3D parent.")
		return

	_setup_body_colliders(skeleton)
	_setup_cloth_chains(skeleton)
	active = true


func _physics_process(delta: float) -> void:
	_wind_time += delta
	# Gentle multi-frequency outdoor breeze so resting cloth feels alive without jitter
	var breeze := Vector3(
		sin(_wind_time * 1.15) * 0.22 + sin(_wind_time * 2.45 + 0.8) * 0.08,
		0.03 * sin(_wind_time * 1.9),
		cos(_wind_time * 0.92 + 0.4) * 0.34 + sin(_wind_time * 2.1) * 0.10
	) * wind_strength

	var drag := Vector3.ZERO
	if controller and is_instance_valid(controller):
		var vel: Vector3 = controller.velocity
		drag = Vector3(-vel.x, clampf(-vel.y * 0.25, -0.5, 0.5), -vel.z) * movement_drag_scale
		drag = drag.limit_length(0.55)

	external_force = breeze + drag


func _setup_body_colliders(skeleton: Skeleton3D) -> void:
	var collider_specs: Array[Dictionary] = [
		{"name": "ColHips", "bone": "Hips", "radius": 0.105, "height": 0.24, "offset": Vector3(0.0, 0.04, 0.0)},
		{"name": "ColSpine", "bone": "Spine", "radius": 0.115, "height": 0.28, "offset": Vector3(0.0, 0.10, 0.0)},
		{"name": "ColUpperLegL", "bone": "UpperLeg.L", "radius": 0.068, "height": 0.36, "offset": Vector3(0.0, 0.18, 0.0)},
		{"name": "ColUpperLegR", "bone": "UpperLeg.R", "radius": 0.068, "height": 0.36, "offset": Vector3(0.0, 0.18, 0.0)},
		{"name": "ColLowerLegL", "bone": "LowerLeg.L", "radius": 0.075, "height": 0.34, "offset": Vector3(0.0, 0.17, 0.0)},
		{"name": "ColLowerLegR", "bone": "LowerLeg.R", "radius": 0.075, "height": 0.34, "offset": Vector3(0.0, 0.17, 0.0)},
	]

	for spec: Dictionary in collider_specs:
		var bone_name: String = spec["bone"]
		if skeleton.find_bone(bone_name) < 0:
			continue
		var col := SpringBoneCollisionCapsule3D.new()
		col.name = spec["name"]
		col.bone_name = bone_name
		col.radius = spec["radius"]
		col.height = spec["height"]
		col.position = spec["offset"]
		add_child(col)


func _setup_cloth_chains(skeleton: Skeleton3D) -> void:
	var chain_specs: Array[Dictionary] = [
		{"root": "Cape_L_01", "end": "Cape_L_04", "stiffness": 1.65, "drag": 0.52, "gravity": 0.45, "end_len": 0.14, "radius": 0.022},
		{"root": "Cape_C_01", "end": "Cape_C_04", "stiffness": 1.55, "drag": 0.52, "gravity": 0.45, "end_len": 0.14, "radius": 0.022},
		{"root": "Cape_R_01", "end": "Cape_R_04", "stiffness": 1.65, "drag": 0.52, "gravity": 0.45, "end_len": 0.14, "radius": 0.022},
		{"root": "Tabard_01", "end": "Tabard_03", "stiffness": 4.20, "drag": 0.68, "gravity": 1.15, "end_len": 0.10, "radius": 0.010},
		{"root": "Skirt_L_01", "end": "Skirt_L_02", "stiffness": 2.40, "drag": 0.60, "gravity": 0.50, "end_len": 0.08, "radius": 0.018},
		{"root": "Skirt_R_01", "end": "Skirt_R_02", "stiffness": 2.40, "drag": 0.60, "gravity": 0.50, "end_len": 0.08, "radius": 0.018},
	]

	var valid_chains: Array[Dictionary] = []
	for spec: Dictionary in chain_specs:
		if skeleton.find_bone(spec["root"]) >= 0 and skeleton.find_bone(spec["end"]) >= 0:
			valid_chains.append(spec)

	setting_count = valid_chains.size()
	for idx: int in range(valid_chains.size()):
		var spec: Dictionary = valid_chains[idx]
		set_root_bone_name(idx, spec["root"])
		set_end_bone_name(idx, spec["end"])
		set_center_from(idx, SpringBoneSimulator3D.CENTER_FROM_BONE)
		set_center_bone_name(idx, "Root")
		set_extend_end_bone(idx, true)
		set_end_bone_direction(idx, SkeletonModifier3D.BONE_DIRECTION_FROM_PARENT)
		set_end_bone_length(idx, spec["end_len"])
		set_stiffness(idx, spec["stiffness"])
		set_drag(idx, spec["drag"])
		set_gravity(idx, spec["gravity"])
		set_gravity_direction(idx, Vector3(0.0, -1.0, 0.0))
		set_radius(idx, spec["radius"])
		set_enable_all_child_collisions(idx, true)
