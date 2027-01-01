extends SkeletonModifier3D
## Transfer the weapon's momentum through the torso without rotating the planted legs.

@export var combat: PlayerCombat

var _spine: int
var _chest: int
var _neck: int


func _ready() -> void:
	var rig: Skeleton3D = get_skeleton()
	_spine = rig.find_bone("Spine")
	_chest = rig.find_bone("Chest")
	_neck = rig.find_bone("Neck")
	if mini(_spine, mini(_chest, _neck)) < 0:
		push_warning("Combat pose needs Spine, Chest and Neck on the hero rig.")
		active = false


func _process_modification() -> void:
	if not is_instance_valid(combat):
		return
	var progress: float = combat.phase()
	var weight: float = smoothstep(0.0, 0.23, progress) * (1.0 - smoothstep(0.59, 0.87, progress))
	var twist: float = 0.0
	var lean: float = 0.0
	var bank: float = 0.0
	match combat.state:
		PlayerCombat.State.ATTACK:
			var cut: float = combat.swing_progress()
			match combat.swing:
				PlayerCombat.Swing.CUT:
					twist = lerpf(-0.32, 0.86, cut)
				PlayerCombat.Swing.RETURN_CUT:
					twist = lerpf(0.88, -0.36, cut)
				PlayerCombat.Swing.HEAVY:
					twist = lerpf(0.12, 0.35, cut)
					lean = lerpf(0.12, -0.21, cut)
		PlayerCombat.State.DODGE:
			var local_dir: Vector3 = combat.local_dodge_direction()
			bank = -local_dir.x * 0.31
			lean = local_dir.z * 0.19
		_:
			return
	var rotation_delta: Basis = Basis.from_euler(Vector3(lean, twist, bank) * weight)
	var rig: Skeleton3D = get_skeleton()
	_rotate_bone(rig, _spine, Basis.IDENTITY.slerp(rotation_delta, 0.54))
	_rotate_bone(rig, _chest, Basis.IDENTITY.slerp(rotation_delta, 0.46))
	_rotate_bone(rig, _neck, Basis.IDENTITY.slerp(rotation_delta.inverse(), 0.62))


func _rotate_bone(rig: Skeleton3D, bone: int, rotation_delta: Basis) -> void:
	var pose: Transform3D = rig.get_bone_global_pose(bone)
	pose.basis = rotation_delta * pose.basis
	rig.set_bone_global_pose(bone, pose)
