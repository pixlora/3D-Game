class_name PlayerAnimator
extends Node

@export var controller: PlayerController
@export var animation_player: AnimationPlayer
@export var model_root: Node3D
@export_range(0.0, 0.5, 0.01) var default_blend_time: float = 0.15

const STATE_TO_CLIP: Dictionary[StringName, StringName] = {
	&"idle": &"Idle",
	&"walk": &"Walk",
	&"run": &"Run",
	&"sprint": &"Sprint",
	&"jump": &"Jump",
	&"fall": &"Jump",
}

var _active_clip: StringName = &""


func _ready() -> void:
	if not animation_player and model_root and is_instance_valid(model_root):
		animation_player = model_root.find_child("AnimationPlayer", true, false) as AnimationPlayer

	if not controller or not is_instance_valid(controller):
		push_warning("PlayerAnimator has no valid PlayerController assigned.")
		return

	controller.movement_state_changed.connect(_on_movement_state_changed)
	_play_for_state(controller.get_movement_state(), 0.0)


func get_active_clip() -> StringName:
	return _active_clip


func _on_movement_state_changed(state_name: StringName) -> void:
	_play_for_state(state_name, default_blend_time)


func _play_for_state(state_name: StringName, blend_time: float) -> void:
	if not animation_player or not is_instance_valid(animation_player):
		return

	var target_clip: StringName = STATE_TO_CLIP.get(state_name, &"Idle")
	if not animation_player.has_animation(target_clip):
		return
	if _active_clip == target_clip and animation_player.is_playing():
		return

	_active_clip = target_clip
	animation_player.play(target_clip, blend_time)
