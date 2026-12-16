class_name PlayerController
extends CharacterBody3D

signal movement_state_changed(state_name: StringName)
signal grounded_changed(is_grounded: bool)

@export var camera_rig: ThirdPersonCamera
@export var visual_root: Node3D

@export_group("Movement")
@export_range(0.5, 10.0, 0.1) var walk_speed: float = 2.2
@export_range(1.0, 15.0, 0.1) var run_speed: float = 5.2
@export_range(2.0, 20.0, 0.1) var sprint_speed: float = 7.8
@export_range(1.0, 60.0, 0.5) var ground_acceleration: float = 28.0
@export_range(1.0, 60.0, 0.5) var ground_deceleration: float = 24.0
@export_range(0.5, 30.0, 0.5) var air_acceleration: float = 6.5
@export_range(1.0, 30.0, 0.5) var rotation_speed: float = 11.0

@export_group("Jump & Gravity")
@export_range(1.0, 20.0, 0.1) var jump_velocity: float = 7.2
@export_range(1.0, 40.0, 0.5) var gravity: float = 20.0
@export_range(5.0, 60.0, 1.0) var max_fall_speed: float = 32.0
@export_range(0.0, 0.4, 0.01) var coyote_time: float = 0.12
@export_range(0.0, 0.4, 0.01) var jump_buffer_time: float = 0.12

var _walk_toggled: bool = false
var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _was_on_floor: bool = false
var _current_state: StringName = &"idle"


func _ready() -> void:
	_was_on_floor = is_on_floor()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"walk_toggle"):
		_walk_toggled = not _walk_toggled
	elif event.is_action_pressed(&"jump"):
		_jump_buffer_timer = jump_buffer_time


func _physics_process(delta: float) -> void:
	var on_floor_now: bool = is_on_floor()
	if on_floor_now:
		_coyote_timer = coyote_time
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)

	var input_vec: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	var move_dir: Vector3 = _get_camera_relative_direction(input_vec)
	var is_moving: bool = move_dir.length_squared() > 0.0001

	var target_speed: float = 0.0
	if is_moving:
		if Input.is_action_pressed(&"sprint") and not _walk_toggled:
			target_speed = sprint_speed
		elif _walk_toggled:
			target_speed = walk_speed
		else:
			target_speed = run_speed

	var desired_horizontal: Vector3 = move_dir * target_speed
	var horizontal_vel: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	var accel_rate: float = ground_acceleration if on_floor_now else air_acceleration
	if not is_moving and on_floor_now:
		accel_rate = ground_deceleration

	horizontal_vel = horizontal_vel.move_toward(desired_horizontal, accel_rate * delta)
	velocity.x = horizontal_vel.x
	velocity.z = horizontal_vel.z

	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		velocity.y = jump_velocity
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0
	elif not on_floor_now:
		velocity.y = maxf(velocity.y - gravity * delta, -max_fall_speed)

	move_and_slide()

	if is_moving and visual_root and is_instance_valid(visual_root):
		# Visual root forward faces -Z, matching Blender glTF export orientation.
		var target_yaw: float = atan2(-move_dir.x, -move_dir.z)
		visual_root.rotation.y = lerp_angle(visual_root.rotation.y, target_yaw, 1.0 - exp(-rotation_speed * delta))

	var grounded_after: bool = is_on_floor()
	if grounded_after != _was_on_floor:
		_was_on_floor = grounded_after
		grounded_changed.emit(grounded_after)

	var next_state: StringName = _resolve_movement_state(grounded_after, is_moving, target_speed)
	if next_state != _current_state:
		_current_state = next_state
		movement_state_changed.emit(_current_state)


func get_movement_state() -> StringName:
	return _current_state


func align_to_spawn_transform(spawn_transform: Transform3D) -> void:
	global_transform = spawn_transform
	velocity = Vector3.ZERO
	if visual_root and is_instance_valid(visual_root):
		visual_root.rotation = Vector3.ZERO
	if camera_rig and is_instance_valid(camera_rig):
		var forward: Vector3 = -spawn_transform.basis.z
		forward.y = 0.0
		if forward.length_squared() > 0.0001:
			forward = forward.normalized()
			var yaw: float = atan2(-forward.x, -forward.z)
			camera_rig.set_orbit_angles(yaw, deg_to_rad(-14.0))


func _get_camera_relative_direction(input_vec: Vector2) -> Vector3:
	if input_vec.is_zero_approx():
		return Vector3.ZERO

	var yaw_basis: Basis = global_transform.basis
	if camera_rig and is_instance_valid(camera_rig):
		yaw_basis = camera_rig.get_yaw_basis()

	# Zero Y before normalizing so looking steeply down or up never slows horizontal speed.
	var forward: Vector3 = -yaw_basis.z
	forward.y = 0.0
	forward = forward.normalized()

	var right: Vector3 = yaw_basis.x
	right.y = 0.0
	right = right.normalized()

	var direction: Vector3 = (right * input_vec.x) + (forward * -input_vec.y)
	if direction.length_squared() > 1.0:
		direction = direction.normalized()
	return direction


func _resolve_movement_state(grounded: bool, is_moving: bool, target_speed: float) -> StringName:
	if not grounded:
		return &"jump" if velocity.y > 0.0 else &"fall"
	if not is_moving:
		return &"idle"
	if is_equal_approx(target_speed, sprint_speed):
		return &"sprint"
	if is_equal_approx(target_speed, walk_speed):
		return &"walk"
	return &"run"
