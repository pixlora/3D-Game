class_name BaseLevel
extends Node3D

@export var level_name: String = ""
@export var player_spawn: Marker3D


func get_player_spawn_transform() -> Transform3D:
	if player_spawn and is_instance_valid(player_spawn):
		return player_spawn.global_transform
	push_warning("BaseLevel '%s' has no valid player_spawn assigned; defaulting to origin." % name)
	return Transform3D.IDENTITY


func _get_configuration_warnings() -> PackedStringArray:
	var warnings: PackedStringArray = PackedStringArray()
	if not player_spawn:
		warnings.append("Assign a Marker3D to player_spawn so MainController knows where to spawn the player.")
	return warnings
