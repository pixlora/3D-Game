class_name BossFogGate
extends Node3D

@export var fog_mesh: MeshInstance3D
@export var blocker_shape: CollisionShape3D

var _sealed: bool = false


func _ready() -> void:
	set_sealed(false)


func set_sealed(sealed: bool) -> void:
	_sealed = sealed
	if fog_mesh and is_instance_valid(fog_mesh):
		fog_mesh.visible = sealed
	if blocker_shape and is_instance_valid(blocker_shape):
		blocker_shape.set_deferred(&"disabled", not sealed)


func is_sealed() -> bool:
	return _sealed
