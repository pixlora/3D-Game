extends SkeletonModifier3D
## The two Vale rigs share rest axes. Keep the imported arm performance and
## solve the unkeyed shins and boots in the sagittal plane after blending.

var gait: float = 0.0
var cycle: float = 0.0
var pace: float = 0.0
var aim: float = 0.0
var strike: float = 0.0
var brace: float = 0.0
var recoil: float = 0.0
var clock: float = 0.0
var _hips: int
var _head: int
var _spine: int
var _legs: Array[int] = []
var _rest: Array[Quaternion] = []
var _lengths: Vector2


func _ready() -> void:
	var rig: Skeleton3D = get_skeleton()
	_hips = rig.find_bone("Hips")
	_head = rig.find_bone("Head")
	_spine = rig.find_bone("Spine")
	for side: String in [".L", ".R"]:
		for bone: String in ["UpperLeg", "LowerLeg", "Foot"]:
			_legs.append(rig.find_bone(bone + side))
	if -1 in _legs or mini(_hips, mini(_head, _spine)) < 0:
		push_warning("Vale pose disabled on incompatible rig")
		active = false
		return
	for id: int in _legs:
		_rest.append(rig.get_bone_rest(id).basis.get_rotation_quaternion())
	_lengths = Vector2(rig.get_bone_rest(_legs[1]).origin.length(), rig.get_bone_rest(_legs[2]).origin.length())


func _process_modification() -> void:
	var rig: Skeleton3D = get_skeleton()
	var breath: float = sin(clock * 2.35)
	var sway: float = sin(clock * 1.31) * (1.0 - gait)
	var transfer: float = cos(cycle) * gait
	var drop: float = 0.023 + 0.008 * breath + 0.045 * brace
	drop += gait * (0.014 + 0.041 * pow(cos(cycle), 2.0))
	var hips: Vector3 = rig.get_bone_rest(_hips).origin
	hips += Vector3(0.014 * sway + 0.029 * gait * sin(cycle), -drop, 0.053 * recoil - 0.072 * strike)
	rig.set_bone_pose_position(_hips, hips)
	_turn(rig, _spine, Vector3(-0.032 * breath - 0.17 * strike + 0.16 * recoil,
			0.085 * transfer + 0.28 * strike - 0.14 * brace, 0.026 * sway - 0.08 * recoil))
	_turn(rig, _head, Vector3(0.033 * breath, aim - 0.055 * transfer - 0.14 * strike, -0.02 * sway))
	_leg(rig, 0, cycle, drop, 1.0)
	_leg(rig, 3, cycle + PI, drop, -1.0)


func _turn(rig: Skeleton3D, id: int, angles: Vector3) -> void:
	rig.set_bone_pose_rotation(id, rig.get_bone_pose_rotation(id) * Quaternion.from_euler(angles))


func _leg(rig: Skeleton3D, index: int, angle: float, drop: float, side: float) -> void:
	var a: float = _lengths.x
	var b: float = _lengths.y
	var swing: float = maxf(0.0, sin(angle)) * gait
	var lift: float = swing * swing * lerpf(0.095, 0.21, pace)
	# Left boot travels from back to front over the first half of Walk/Charge.
	var forward: float = -cos(angle) * gait * lerpf(0.24, 0.35, pace)
	forward += side * (0.065 * (1.0 - gait) + 0.115 * brace) - 0.065 * strike
	var height: float = a + b - drop - lift
	var reach: float = minf(Vector2(height, forward).length(), a + b - 0.001)
	var bend: float = acos(clampf((reach * reach - a * a - b * b) / (2.0 * a * b), -1.0, 1.0))
	var thigh: float = atan2(forward, height) + atan2(b * sin(bend), a + b * cos(bend))
	# Rest joints already have a small bend. Cancel the chain at the ankle for flat contact.
	var flex: float = thigh - 0.048
	var knee: float = 0.125 - bend
	var boot: float = -flex - knee - swing * 0.27
	rig.set_bone_pose_rotation(_legs[index], _rest[index] * Quaternion(Vector3.RIGHT, flex))
	rig.set_bone_pose_rotation(_legs[index + 1], _rest[index + 1] * Quaternion(Vector3.RIGHT, knee))
	rig.set_bone_pose_rotation(_legs[index + 2], _rest[index + 2] * Quaternion(Vector3.RIGHT, boot))
