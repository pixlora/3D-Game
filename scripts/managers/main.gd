class_name MainController
extends Node

@export var initial_level_scene: PackedScene
@export var player_scene: PackedScene
@export var level_root: Node3D
@export var entity_root: Node3D
@export var effect_root: Node3D

var _current_level: BaseLevel
var _player: PlayerController
var _is_transitioning: bool = false


func _ready() -> void:
	if not initial_level_scene or not player_scene:
		push_error("MainController requires initial_level_scene and player_scene to be assigned.")
		return
	_load_level_immediate(initial_level_scene)


func request_level_change(next_level_scene: PackedScene) -> void:
	if not next_level_scene or _is_transitioning:
		return
	_is_transitioning = true
	call_deferred(&"_swap_level_deferred", next_level_scene)


func get_current_level() -> BaseLevel:
	return _current_level


func get_player() -> PlayerController:
	return _player


func _swap_level_deferred(next_level_scene: PackedScene) -> void:
	_load_level_immediate(next_level_scene)
	_is_transitioning = false


func _load_level_immediate(level_packed: PackedScene) -> void:
	if not level_root or not entity_root:
		push_error("MainController requires level_root and entity_root to be assigned.")
		return

	var instance: Node = level_packed.instantiate()
	if not instance is BaseLevel:
		push_error("Loaded level '%s' does not extend BaseLevel." % level_packed.resource_path)
		if is_instance_valid(instance):
			instance.free()
		return

	if _current_level and is_instance_valid(_current_level):
		_current_level.queue_free()

	_current_level = instance
	level_root.add_child(_current_level)
	_ensure_player_at_spawn()


func _ensure_player_at_spawn() -> void:
	if not _player or not is_instance_valid(_player):
		var player_node: Node = player_scene.instantiate()
		if not player_node is PlayerController:
			push_error("Player scene '%s' does not have PlayerController root." % player_scene.resource_path)
			if is_instance_valid(player_node):
				player_node.free()
			return
		_player = player_node
		entity_root.add_child(_player)

	if _current_level and is_instance_valid(_current_level):
		_player.align_to_spawn_transform(_current_level.get_player_spawn_transform())
