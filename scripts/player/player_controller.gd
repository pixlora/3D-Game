class_name PlayerController
extends CharacterBody3D

signal movement_state_changed(state_name: StringName)
signal grounded_changed(is_grounded: bool)
signal combat_stance_changed(in_combat: bool)
signal weapon_equipped_changed(equipped: bool)

@export var camera_rig: ThirdPersonCamera
@export var visual_root: Node3D

@export_group("Movement")
@export_range(0.5, 10.0, 0.05) var walk_speed: float = 1.55
@export_range(1.0, 12.0, 0.05) var jog_speed: float = 3.35
@export_range(1.0, 15.0, 0.1) var run_speed: float = 5.2
@export_range(2.0, 20.0, 0.1) var sprint_speed: float = 7.8
@export_range(0.5, 10.0, 0.05) var combat_walk_speed: float = 1.65
@export_range(1.0, 60.0, 0.5) var ground_acceleration: float = 25.0
@export_range(1.0, 60.0, 0.5) var ground_deceleration: float = 31.0
@export_range(1.0, 60.0, 0.5) var pivot_acceleration: float = 42.0
@export_range(0.5, 30.0, 0.5) var air_acceleration: float = 6.5
@export_range(1.0, 30.0, 0.5) var rotation_speed: float = 10.5
@export_range(0.0, 0.35, 0.01) var max_turn_bank_rad: float = 0.11

@export_group("Directional Facing & Stance")
@export var strafe_facing_enabled: bool = false
@export var combat_stance_enabled: bool = false
@export var weapon_equipped: bool = true

@export_group("Jump & Gravity")
@export_range(1.0, 20.0, 0.1) var jump_velocity: float = 7.2
@export_range(1.0, 40.0, 0.5) var gravity: float = 20.0
@export_range(5.0, 60.0, 1.0) var max_fall_speed: float = 32.0
@export_range(0.0, 0.4, 0.01) var coyote_time: float = 0.12
@export_range(0.0, 0.4, 0.01) var jump_buffer_time: float = 0.12

@onready var hurtbox: Hurtbox = $Hurtbox
@onready var combat: PlayerCombat = $Combat

var _walk_toggled: bool = false
var _jog_toggled: bool = false
var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _was_on_floor: bool = false
var _just_landed: bool = false
var _current_state: StringName = &"idle"
var _is_moving_input: bool = false
var _target_speed: float = 0.0
var _turn_rate_yaw: float = 0.0
var _turn_bank_rad: float = 0.0
var _strafe_forward_override: Vector3 = Vector3.ZERO
var _sprinting: bool = false


func _ready() -> void:
	hurtbox.damaged.connect(combat.react)
	hurtbox.died.connect(combat.die)
	combat.arc.landed.connect(_on_strike)
	hurtbox.damaged.connect(_on_wounded)
	_was_on_floor = is_on_floor()


func _on_strike(_victim: Hurtbox) -> void:
	if camera_rig:
		camera_rig.impact(0.84 if combat.swing == PlayerCombat.Swing.HEAVY else 0.48)


func _on_wounded(staggered: bool) -> void:
	if camera_rig:
		camera_rig.impact(1.0 if staggered else 0.75)


func _unhandled_input(event: InputEvent) -> void:
	combat.handle_input(event)
	if combat.state != PlayerCombat.State.FREE:
		return
	if event.is_action_pressed(&"walk_toggle"):
		_walk_toggled = not _walk_toggled
		if _walk_toggled:
			_jog_toggled = false
	elif event.is_action_pressed(&"jog_toggle"):
		_jog_toggled = not _jog_toggled
		if _jog_toggled:
			_walk_toggled = false
	elif event.is_action_pressed(&"combat_stance"):
		set_combat_stance(not combat_stance_enabled)
	elif event.is_action_pressed(&"jump"):
		_jump_buffer_timer = jump_buffer_time


func _physics_process(delta: float) -> void:
	_just_landed = false
	var on_floor_now: bool = is_on_floor()
	if on_floor_now:
		_coyote_timer = coyote_time
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)

	var input_vec: Vector2 = Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	var input_mag: float = clampf(input_vec.length(), 0.0, 1.0)
	var move_dir: Vector3 = _get_camera_relative_direction(input_vec)
	combat.tick(delta, move_dir)
	var busy: bool = combat.state != PlayerCombat.State.FREE
	if busy:
		_jump_buffer_timer = 0.0
	var is_moving: bool = not busy and move_dir.length_squared() > 0.0001
	_is_moving_input = is_moving

	# A locked sprint closes distance. Lateral and retreat inputs keep the guard gait.
	var can_sprint: bool = not is_instance_valid(combat.target) or -input_vec.y > 0.85
	_sprinting = is_moving and can_sprint and not _walk_toggled and not strafe_facing_enabled \
			and Input.is_action_pressed(&"sprint") and combat.use_sprint(delta)
	var active_strafe: bool = is_strafe_active()
	var target_speed: float = 0.0
	if is_moving:
		if _sprinting:
			target_speed = sprint_speed
		elif is_combat_stance() and not strafe_facing_enabled:
			target_speed = combat_walk_speed * (1.0 - 0.12 * maxf(input_vec.y, 0.0))
		elif _walk_toggled or strafe_facing_enabled or input_mag < 0.52:
			target_speed = walk_speed
		elif _jog_toggled or input_mag < 0.85:
			target_speed = jog_speed
		else:
			target_speed = run_speed
	_target_speed = target_speed

	var desired_horizontal: Vector3 = move_dir * target_speed
	var horizontal_vel: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	var accel_rate: float = ground_acceleration if on_floor_now else air_acceleration
	if not is_moving and on_floor_now:
		accel_rate = ground_deceleration
	elif on_floor_now and not horizontal_vel.is_zero_approx():
		var opposition: float = -horizontal_vel.normalized().dot(move_dir.normalized())
		accel_rate = lerpf(ground_acceleration, pivot_acceleration, smoothstep(0.0, 0.9, opposition))

	horizontal_vel = combat.motion() if busy else horizontal_vel.move_toward(desired_horizontal, accel_rate * delta)
	velocity.x = horizontal_vel.x
	velocity.z = horizontal_vel.z

	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		velocity.y = jump_velocity
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0
	elif not on_floor_now:
		velocity.y = maxf(velocity.y - gravity * delta, -max_fall_speed)

	move_and_slide()

	var horiz_after: float = get_horizontal_speed()
	if visual_root and is_instance_valid(visual_root):
		var prev_yaw: float = visual_root.rotation.y
		var desired_facing: Vector3 = Vector3.ZERO
		if busy:
			desired_facing = combat.action_facing()
		elif is_instance_valid(combat.target):
			desired_facing = combat.facing()
		elif active_strafe:
			desired_facing = _get_strafe_facing_direction()
		elif is_moving:
			desired_facing = move_dir

		if desired_facing.length_squared() > 0.0001:
			# Visual root forward faces -Z, matching Blender glTF export orientation.
			var target_yaw: float = atan2(-desired_facing.x, -desired_facing.z)
			var speed_t: float = clampf(horiz_after / maxf(sprint_speed, 0.01), 0.0, 1.0)
			var effective_rot: float = lerpf(rotation_speed * 1.1, rotation_speed * 0.68, speed_t)
			if busy:
				visual_root.rotation.y = rotate_toward(prev_yaw, target_yaw, 19.0 * delta)
			else:
				var pivot: float = smoothstep(0.6, 2.8, absf(angle_difference(prev_yaw, target_yaw)))
				effective_rot = lerpf(effective_rot, 18.0, pivot)
				visual_root.rotation.y = lerp_angle(prev_yaw, target_yaw, 1.0 - exp(-effective_rot * delta))

		var raw_turn_rate: float = wrapf(visual_root.rotation.y - prev_yaw, -PI, PI) / maxf(delta, 0.0001)
		_turn_rate_yaw = lerpf(_turn_rate_yaw, raw_turn_rate, 1.0 - exp(-14.0 * delta))

		# Subtle physical banking lean when carving turns at jog/run/sprint speeds; zero at rest.
		var speed_factor: float = clampf((horiz_after - walk_speed) / maxf(sprint_speed - walk_speed, 0.1), 0.0, 1.0)
		var target_bank: float = clampf(-_turn_rate_yaw * 0.022 * speed_factor, -max_turn_bank_rad, max_turn_bank_rad)
		if busy or active_strafe or not is_on_floor():
			target_bank = 0.0
		_turn_bank_rad = lerpf(_turn_bank_rad, target_bank, 1.0 - exp(-10.0 * delta))
		visual_root.rotation.z = _turn_bank_rad

	var grounded_after: bool = is_on_floor()
	if grounded_after != _was_on_floor:
		_just_landed = grounded_after and not _was_on_floor
		_was_on_floor = grounded_after
		grounded_changed.emit(grounded_after)

	var next_state: StringName = _resolve_movement_state(grounded_after, is_moving, target_speed, horiz_after)
	if next_state != _current_state:
		_current_state = next_state
		movement_state_changed.emit(_current_state)


func get_movement_state() -> StringName:
	return _current_state


func get_horizontal_speed() -> float:
	return Vector2(velocity.x, velocity.z).length()


func get_desired_speed() -> float:
	return _target_speed


func is_moving_input() -> bool:
	return _is_moving_input


func is_stopping() -> bool:
	return is_on_floor() and not _is_moving_input and get_horizontal_speed() > 1.25


func get_turn_rate_yaw() -> float:
	return _turn_rate_yaw


func get_just_landed() -> bool:
	return _just_landed


func is_strafe_active() -> bool:
	return strafe_facing_enabled or (is_combat_stance() and not _sprinting)


func set_strafe_facing(enabled: bool, world_forward_dir: Vector3 = Vector3.ZERO) -> void:
	strafe_facing_enabled = enabled
	world_forward_dir.y = 0.0
	_strafe_forward_override = world_forward_dir.normalized() if world_forward_dir.length_squared() > 0.0001 else Vector3.ZERO


func set_combat_stance(in_combat: bool) -> void:
	if in_combat and not weapon_equipped:
		set_weapon_equipped(true)
	if combat_stance_enabled == in_combat:
		return
	combat_stance_enabled = in_combat
	combat_stance_changed.emit(combat_stance_enabled)


func is_combat_stance() -> bool:
	return combat_stance_enabled or (weapon_equipped and is_instance_valid(combat.target))


func set_weapon_equipped(equipped: bool) -> void:
	if weapon_equipped == equipped:
		return
	weapon_equipped = equipped
	if not weapon_equipped and combat_stance_enabled:
		combat_stance_enabled = false
		combat_stance_changed.emit(false)
	weapon_equipped_changed.emit(weapon_equipped)


func is_weapon_equipped() -> bool:
	return weapon_equipped


func set_jog_toggled(enabled: bool) -> void:
	_jog_toggled = enabled
	if _jog_toggled:
		_walk_toggled = false


func is_jog_toggled() -> bool:
	return _jog_toggled


func is_walk_toggled() -> bool:
	return _walk_toggled


func get_local_velocity() -> Vector3:
	if not visual_root or not is_instance_valid(visual_root):
		return Vector3.ZERO
	var horiz := Vector3(velocity.x, 0.0, velocity.z)
	return visual_root.global_transform.basis.inverse() * horiz


func align_to_spawn_transform(spawn_transform: Transform3D) -> void:
	global_position = spawn_transform.origin
	global_basis = Basis.IDENTITY
	combat.target = null
	if camera_rig:
		camera_rig.focus = null
	velocity = Vector3.ZERO
	_turn_rate_yaw = 0.0
	_turn_bank_rad = 0.0
	if visual_root and is_instance_valid(visual_root):
		visual_root.rotation = Vector3.ZERO
	if camera_rig and is_instance_valid(camera_rig):
		var forward: Vector3 = -spawn_transform.basis.z
		forward.y = 0.0
		if forward.length_squared() > 0.0001:
			forward = forward.normalized()
			var yaw: float = atan2(-forward.x, -forward.z)
			if visual_root:
				visual_root.rotation.y = yaw
			camera_rig.set_orbit_angles(yaw, deg_to_rad(-10.0))
			camera_rig.global_position = camera_rig.target_anchor.global_position
			reset_physics_interpolation()
			camera_rig.reset_physics_interpolation()


func _get_strafe_facing_direction() -> Vector3:
	if _strafe_forward_override.length_squared() > 0.0001:
		return _strafe_forward_override
	if camera_rig and is_instance_valid(camera_rig):
		var fwd: Vector3 = -camera_rig.get_yaw_basis().z
		fwd.y = 0.0
		if fwd.length_squared() > 0.0001:
			return fwd.normalized()
	return Vector3.ZERO


func _get_camera_relative_direction(input_vec: Vector2) -> Vector3:
	if input_vec.is_zero_approx():
		return Vector3.ZERO
	if is_instance_valid(combat.target):
		# Orbit tangentially even while the damped camera is still catching up.
		var towards: Vector3 = combat.facing()
		return towards.cross(Vector3.UP) * input_vec.x - towards * input_vec.y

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


func _resolve_movement_state(grounded: bool, is_moving: bool, target_speed: float, _horiz_speed: float) -> StringName:
	if not grounded:
		return &"jump" if velocity.y > 0.0 else &"fall"
	if not is_moving:
		return &"idle"
	if target_speed >= sprint_speed - 0.1:
		return &"sprint"
	if target_speed >= run_speed - 0.6:
		return &"run"
	if target_speed >= jog_speed - 0.6:
		return &"jog"
	if is_combat_stance():
		return &"combat_walk"
	return &"walk"
