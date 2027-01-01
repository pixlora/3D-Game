class_name HeroFootIK
extends SkeletonModifier3D

## Modular TwoBoneIK3D foot placement, pelvis compensation, and terrain-normal alignment
## executed directly before HeroClothController inside Skeleton3D's modifier stack.

@export var controller: PlayerController
@export var enabled: bool = true
@export_range(0.0, 1.0, 0.05) var max_idle_weight: float = 0.92
@export_range(0.0, 1.0, 0.05) var max_walk_weight: float = 0.65
@export_range(0.0, 1.0, 0.05) var max_jog_weight: float = 0.42
@export_range(0.0, 1.0, 0.05) var max_run_weight: float = 0.25
@export_range(0.0, 1.0, 0.05) var max_sprint_weight: float = 0.12
@export_range(0.05, 0.35, 0.01) var max_hip_drop: float = 0.25
@export_range(10.0, 40.0, 1.0) var max_foot_slope_deg: float = 32.0

const ANKLE_REST_Y: float = 0.115
const RAY_UP: float = 0.55
const RAY_DOWN: float = 0.65

var _skeleton: Skeleton3D
var _idx_hips: int = -1
var _idx_thigh_l: int = -1
var _idx_thigh_r: int = -1
var _idx_foot_l: int = -1
var _idx_foot_r: int = -1

var _target_l: Marker3D
var _target_r: Marker3D
var _pole_l: Marker3D
var _pole_r: Marker3D
var _ik: TwoBoneIK3D
var _slope_aligner: _SlopeAlignModifier
var _pipeline_attached: bool = false

var _hip_drop_y: float = 0.0
var _delta_l: float = 0.0
var _delta_r: float = 0.0
var _mode_weight: float = 0.0
var _err_l_m: float = 0.0
var _err_r_m: float = 0.0
var _shared: Dictionary = {
	"foot_l_idx": -1,
	"foot_r_idx": -1,
	"norm_l": Vector3.UP,
	"norm_r": Vector3.UP,
	"w_l": 0.0,
	"w_r": 0.0,
	"max_slope_rad": deg_to_rad(32.0),
}


class _SlopeAlignModifier:
	extends SkeletonModifier3D

	var shared_data: Dictionary = {}

	func _process_modification() -> void:
		var sk: Skeleton3D = get_skeleton()
		if not sk or not is_instance_valid(sk):
			return
		var max_rad: float = float(shared_data.get("max_slope_rad", 0.55))
		var sk_basis_inv: Basis = sk.global_transform.basis.inverse().orthonormalized()

		for pair: Array in [
			[int(shared_data.get("foot_l_idx", -1)), shared_data.get("norm_l", Vector3.UP) as Vector3, float(shared_data.get("w_l", 0.0))],
			[int(shared_data.get("foot_r_idx", -1)), shared_data.get("norm_r", Vector3.UP) as Vector3, float(shared_data.get("w_r", 0.0))],
		]:
			var f_idx: int = int(pair[0])
			var world_n: Vector3 = (pair[1] as Vector3).normalized()
			var w: float = float(pair[2])
			if f_idx < 0 or w <= 0.01:
				continue
			var local_n: Vector3 = (sk_basis_inv * world_n).normalized()
			var ang: float = acos(clampf(local_n.dot(Vector3.UP), -1.0, 1.0))
			if ang < 0.005:
				continue
			var clamped_ang: float = minf(ang, max_rad) * w
			var axis: Vector3 = Vector3.UP.cross(local_n)
			if axis.length_squared() < 1e-6:
				continue
			var q_align := Quaternion(axis.normalized(), clamped_ang)
			var gp: Transform3D = sk.get_bone_global_pose(f_idx)
			gp.basis = Basis(q_align) * gp.basis
			sk.set_bone_global_pose(f_idx, gp)


func _ready() -> void:
	_skeleton = get_parent() as Skeleton3D
	if not _skeleton or not is_instance_valid(_skeleton):
		push_warning("HeroFootIK requires Skeleton3D parent.")
		return

	_idx_hips = _skeleton.find_bone("Hips")
	_idx_thigh_l = _skeleton.find_bone("UpperLeg.L")
	_idx_thigh_r = _skeleton.find_bone("UpperLeg.R")
	_idx_foot_l = _skeleton.find_bone("Foot.L")
	_idx_foot_r = _skeleton.find_bone("Foot.R")
	if _idx_hips < 0 or _idx_thigh_l < 0 or _idx_thigh_r < 0 or _idx_foot_l < 0 or _idx_foot_r < 0:
		push_warning("HeroFootIK missing required leg/hip bones on Skeleton3D.")
		return

	_shared["foot_l_idx"] = _idx_foot_l
	_shared["foot_r_idx"] = _idx_foot_r
	_shared["max_slope_rad"] = deg_to_rad(max_foot_slope_deg)

	_target_l = Marker3D.new()
	_target_l.name = "FootIKTargetL"
	_target_l.position = Vector3(-0.17, ANKLE_REST_Y, 0.0)
	_target_r = Marker3D.new()
	_target_r.name = "FootIKTargetR"
	_target_r.position = Vector3(0.22, ANKLE_REST_Y, 0.0)
	_pole_l = Marker3D.new()
	_pole_l.name = "KneeIKPoleL"
	_pole_l.position = Vector3(-0.17, 0.50, -0.70)
	_pole_r = Marker3D.new()
	_pole_r.name = "KneeIKPoleR"
	_pole_r.position = Vector3(0.20, 0.50, -0.70)

	_ik = TwoBoneIK3D.new()
	_ik.name = "LegTwoBoneIK"
	_ik.influence = 0.0
	_slope_aligner = _SlopeAlignModifier.new()
	_slope_aligner.name = "FootSlopeAligner"
	_slope_aligner.shared_data = _shared

	call_deferred(&"_attach_pipeline")


func _attach_pipeline() -> void:
	if _pipeline_attached or not _skeleton or not is_instance_valid(_skeleton):
		return
	_pipeline_attached = true

	for mk: Marker3D in [_target_l, _target_r, _pole_l, _pole_r]:
		_skeleton.add_child(mk)

	var my_idx: int = get_index()
	_skeleton.add_child(_ik)
	_skeleton.move_child(_ik, my_idx + 1)

	_ik.setting_count = 2
	var leg_specs: Array[Array] = [
		[0, "UpperLeg.L", "LowerLeg.L", "Foot.L", _target_l, _pole_l],
		[1, "UpperLeg.R", "LowerLeg.R", "Foot.R", _target_r, _pole_r],
	]
	for spec: Array in leg_specs:
		var i: int = int(spec[0])
		_ik.set_root_bone_name(i, str(spec[1]))
		_ik.set_middle_bone_name(i, str(spec[2]))
		_ik.set_end_bone_name(i, str(spec[3]))
		_ik.set_target_node(i, _ik.get_path_to(spec[4] as Node))
		_ik.set_pole_node(i, _ik.get_path_to(spec[5] as Node))
		_ik.set_pole_direction(i, SkeletonModifier3D.SECONDARY_DIRECTION_PLUS_Z)
		_ik.set_extend_end_bone(i, false)

	_skeleton.add_child(_slope_aligner)
	_skeleton.move_child(_slope_aligner, my_idx + 2)


func _process_modification() -> void:
	var sk: Skeleton3D = get_skeleton()
	if not sk or not is_instance_valid(sk) or not _pipeline_attached:
		return

	var dt: float = clampf(get_process_delta_time(), 0.001, 0.05)

	var desired_mode_w: float = 0.0
	var grounded: bool = true
	if controller and is_instance_valid(controller):
		grounded = controller.is_on_floor()
		if enabled and grounded and controller.combat.state == PlayerCombat.State.ATTACK:
			desired_mode_w = max_walk_weight
		elif enabled and grounded and controller.combat.state == PlayerCombat.State.FREE:
			match controller.get_movement_state():
				&"idle", &"stop", &"land", &"turn_left", &"turn_right":
					desired_mode_w = max_idle_weight
				&"walk", &"combat_walk", &"walk_backward", &"strafe_left", &"strafe_right":
					desired_mode_w = max_walk_weight
				&"jog":
					desired_mode_w = max_jog_weight
				&"run":
					desired_mode_w = max_run_weight
				&"sprint":
					desired_mode_w = max_sprint_weight
				_:
					desired_mode_w = 0.0
	elif enabled:
		desired_mode_w = max_idle_weight

	_mode_weight = lerpf(_mode_weight, desired_mode_w, 1.0 - exp(-12.0 * dt))
	if not enabled or _mode_weight < 0.01:
		_hip_drop_y = lerpf(_hip_drop_y, 0.0, 1.0 - exp(-14.0 * dt))
		_ik.influence = 0.0
		_shared["w_l"] = 0.0
		_shared["w_r"] = 0.0
		return

	var foot_l_sk: Transform3D = sk.get_bone_global_pose(_idx_foot_l)
	var foot_r_sk: Transform3D = sk.get_bone_global_pose(_idx_foot_r)
	var thigh_l_sk: Transform3D = sk.get_bone_global_pose(_idx_thigh_l)
	var thigh_r_sk: Transform3D = sk.get_bone_global_pose(_idx_thigh_r)
	var hips_sk: Transform3D = sk.get_bone_global_pose(_idx_hips)

	var anim_l: Vector3 = foot_l_sk.origin
	var anim_r: Vector3 = foot_r_sk.origin
	var lift_l: float = maxf(0.0, anim_l.y - ANKLE_REST_Y)
	var lift_r: float = maxf(0.0, anim_r.y - ANKLE_REST_Y)
	var stance_l: float = 1.0 - _smoothstep(0.025, 0.085, lift_l)
	var stance_r: float = 1.0 - _smoothstep(0.025, 0.085, lift_r)

	var space: PhysicsDirectSpaceState3D = sk.get_world_3d().direct_space_state
	var sk_xf: Transform3D = sk.global_transform
	var foot_l_w: Vector3 = sk_xf * anim_l
	var foot_r_w: Vector3 = sk_xf * anim_r
	var base_floor_y: float = sk_xf.origin.y

	var hit_l: Dictionary = _cast_foot_ray(space, foot_l_w)
	var hit_r: Dictionary = _cast_foot_ray(space, foot_r_w)

	var raw_dl: float = clampf((hit_l["position"] as Vector3).y - base_floor_y, -0.30, 0.25) if not hit_l.is_empty() else 0.0
	var raw_dr: float = clampf((hit_r["position"] as Vector3).y - base_floor_y, -0.30, 0.25) if not hit_r.is_empty() else 0.0
	var norm_l: Vector3 = (hit_l["normal"] as Vector3).normalized() if not hit_l.is_empty() else Vector3.UP
	var norm_r: Vector3 = (hit_r["normal"] as Vector3).normalized() if not hit_r.is_empty() else Vector3.UP

	var smooth_rate: float = 1.0 - exp(-16.0 * dt)
	_delta_l = lerpf(_delta_l, raw_dl, smooth_rate)
	_delta_r = lerpf(_delta_r, raw_dr, smooth_rate)
	_shared["norm_l"] = ((_shared["norm_l"] as Vector3).lerp(norm_l, smooth_rate)).normalized()
	_shared["norm_r"] = ((_shared["norm_r"] as Vector3).lerp(norm_r, smooth_rate)).normalized()

	var lowest_foot_delta: float = minf(_delta_l * stance_l, _delta_r * stance_r)
	var target_hip_drop: float = clampf(minf(0.0, lowest_foot_delta) * _mode_weight, -max_hip_drop, 0.0)
	_hip_drop_y = lerpf(_hip_drop_y, target_hip_drop, smooth_rate)

	if absf(_hip_drop_y) > 0.001:
		hips_sk.origin.y += _hip_drop_y
		sk.set_bone_global_pose(_idx_hips, hips_sk)

	var tgt_l_ground := Vector3(anim_l.x, anim_l.y + _delta_l, anim_l.z)
	var tgt_r_ground := Vector3(anim_r.x, anim_r.y + _delta_r, anim_r.z)
	_target_l.position = anim_l.lerp(tgt_l_ground, stance_l)
	_target_r.position = anim_r.lerp(tgt_r_ground, stance_r)

	# Keep knee pole markers squarely ahead (-Z in Godot character local space) to guarantee zero outward/backward twist
	_pole_l.position = Vector3(thigh_l_sk.origin.x * 0.55 + anim_l.x * 0.45, maxf(0.28, thigh_l_sk.origin.y - 0.38), -0.70)
	_pole_r.position = Vector3(thigh_r_sk.origin.x * 0.55 + anim_r.x * 0.45, maxf(0.28, thigh_r_sk.origin.y - 0.38), -0.70)

	_ik.influence = _mode_weight
	_shared["w_l"] = _mode_weight * stance_l
	_shared["w_r"] = _mode_weight * stance_r

	_err_l_m = absf(_delta_l) * (1.0 - _mode_weight * stance_l)
	_err_r_m = absf(_delta_r) * (1.0 - _mode_weight * stance_r)


func _cast_foot_ray(space: PhysicsDirectSpaceState3D, foot_world: Vector3) -> Dictionary:
	var from_p := Vector3(foot_world.x, foot_world.y + RAY_UP, foot_world.z)
	var to_p := Vector3(foot_world.x, foot_world.y - RAY_DOWN, foot_world.z)
	var q := PhysicsRayQueryParameters3D.create(from_p, to_p, 1)
	if controller and is_instance_valid(controller):
		q.exclude = [controller.get_rid()]
	return space.intersect_ray(q)


func _smoothstep(edge0: float, edge1: float, x: float) -> float:
	var t: float = clampf((x - edge0) / maxf(edge1 - edge0, 1e-5), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


func get_last_hip_drop() -> float:
	return _hip_drop_y


func get_last_ik_influence() -> float:
	return _ik.influence if _ik else 0.0
