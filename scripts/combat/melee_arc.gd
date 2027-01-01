class_name MeleeArc
extends Area3D

signal landed(victim: Hurtbox)

const SWING: AudioStream = preload("res://assets/audio/blade_swing.wav")
const CLASH: AudioStream = preload("res://assets/audio/steel_impact.wav")

var targets_player: bool = false
var _victims: Array[Hurtbox] = []
var _open: bool = false


func _ready() -> void:
	collision_layer = 8
	collision_mask = 16
	monitorable = false
	# Track candidates continuously so the first active tick sees existing overlaps.
	var volume: CollisionShape3D = CollisionShape3D.new()
	var sphere: SphereShape3D = SphereShape3D.new()
	sphere.radius = 3.6
	volume.shape = sphere
	add_child(volume)
	position.y = 1.0


func close() -> void:
	_open = false
	_victims.clear()


func strike(reach: float, damage: float, impact: float, min_dot: float = 0.25, yaw: float = 0.0) -> void:
	if not _open:
		_open = true
		_sound(SWING, 0.82 if damage >= 60.0 else 1.0)
	var aim: Vector3 = (-global_basis.z).rotated(Vector3.UP, yaw)
	aim.y = 0.0
	aim = aim.normalized()
	for area: Area3D in get_overlapping_areas():
		var victim: Hurtbox = area as Hurtbox
		if not victim or victim in _victims or (victim.get_parent() is PlayerController) != targets_player:
			continue
		var offset: Vector3 = victim.global_position + Vector3.UP - global_position
		if offset.length_squared() > reach * reach:
			continue
		offset.y = 0.0
		if aim.dot(offset.normalized()) < min_dot:
			continue
		if not clear_path(self, victim):
			continue
		_victims.append(victim)
		if victim.receive_hit(damage, impact):
			landed.emit(victim)
			_sound(CLASH, 0.93 if targets_player else 1.05)


func _sound(stream: AudioStream, pitch: float) -> void:
	if AudioServer.get_driver_name() == "Dummy":
		return
	var sound: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	sound.bus = &"SFX"
	sound.stream = stream
	sound.volume_db = -5.0
	sound.max_distance = 26.0
	sound.unit_size = 5.0
	sound.pitch_scale = pitch * randf_range(0.94, 1.06)
	add_child(sound)
	sound.finished.connect(sound.queue_free)
	sound.play()


static func clear_path(origin: Node3D, victim: Hurtbox) -> bool:
	var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		origin.global_position, victim.global_position + Vector3.UP, 1)
	return origin.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
