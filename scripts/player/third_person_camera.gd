class_name ThirdPersonCamera
extends Node3D

@export var target_anchor: Node3D
@export var excluded_body: PhysicsBody3D
@export var spring_arm: SpringArm3D
@export var camera: Camera3D

@export_group("Orbit")
@export var mouse_sensitivity: float = 0.0028
@export var gamepad_sensitivity: float = 2.4
@export_range(-85.0, 0.0, 0.5) var min_pitch_deg: float = -65.0
@export_range(0.0, 85.0, 0.5) var max_pitch_deg: float = 45.0
@export_range(1.0, 40.0, 0.5) var follow_speed: float = 14.0
@export var capture_mouse_on_ready: bool = true

var skip_motion: bool = false
var focus: Node3D
var _impact: float = 0.0
var _yaw: float = 0.0
var _pitch: float = deg_to_rad(-14.0)


func _ready() -> void:
	# Detach transform inheritance so SpringArm3D follows smoothly without physics step jitter.
	top_level = true

	if target_anchor and is_instance_valid(target_anchor):
		global_position = target_anchor.global_position

	if spring_arm and excluded_body and is_instance_valid(excluded_body):
		spring_arm.add_excluded_object(excluded_body.get_rid())

	if camera and is_instance_valid(camera):
		camera.current = true

	_apply_orbit_rotation()

	if capture_mouse_on_ready and DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if is_instance_valid(focus):
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if skip_motion:
			skip_motion = false
			return
		var motion: InputEventMouseMotion = event
		_yaw -= motion.relative.x * mouse_sensitivity
		_pitch -= motion.relative.y * mouse_sensitivity
		_pitch = clampf(_pitch, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))
		_apply_orbit_rotation()
		return

	if event.is_action_pressed(&"ui_cancel") and not event is InputEventJoypadButton:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return

	if event is InputEventMouseButton:
		var mouse_button: InputEventMouseButton = event
		if mouse_button.button_index == MOUSE_BUTTON_LEFT and mouse_button.pressed:
			if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and DisplayServer.get_name() != "headless":
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func impact(strength: float) -> void:
	_impact = maxf(_impact, strength)


func _process(delta: float) -> void:
	if camera and _impact > 0.0:
		_impact = maxf(0.0, _impact - delta * 6.0)
		camera.v_offset = sin(_impact * 9.0) * _impact * 0.04
		camera.h_offset = sin(_impact * 12.0) * _impact * 0.018
	var look_x: float = Input.get_axis(&"camera_left", &"camera_right")
	var look_y: float = Input.get_axis(&"camera_up", &"camera_down")
	if is_instance_valid(focus):
		var offset: Vector3 = focus.global_position + Vector3.UP - global_position
		var weight: float = 1.0 - exp(-10.0 * delta)
		# Use the undamped anchor for yaw so lateral dodges do not pull the orbit past the target.
		var bearing: Vector3 = focus.global_position - target_anchor.global_position
		var reach: float = Vector2(bearing.x, bearing.z).length()
		if reach > 0.20:
			_yaw = lerp_angle(_yaw, atan2(-bearing.x, -bearing.z), weight)
		var close_range: float = 1.0 - smoothstep(1.6, 5.5, reach)
		var pitch: float = atan2(offset.y, reach + spring_arm.spring_length) - 0.12 - close_range * 0.12
		_pitch = lerpf(_pitch, clampf(pitch, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg)), weight)
		_apply_orbit_rotation()
	elif not is_zero_approx(look_x) or not is_zero_approx(look_y):
		_yaw -= look_x * gamepad_sensitivity * delta
		_pitch -= look_y * gamepad_sensitivity * delta
		_pitch = clampf(_pitch, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))
		_apply_orbit_rotation()

	if target_anchor and is_instance_valid(target_anchor):
		var weight: float = 1.0 - exp(-follow_speed * delta)
		global_position = global_position.lerp(target_anchor.global_position, weight)


func get_yaw_basis() -> Basis:
	return Basis(Vector3.UP, _yaw)


func set_orbit_angles(yaw_rad: float, pitch_rad: float) -> void:
	_yaw = yaw_rad
	_pitch = clampf(pitch_rad, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))
	_apply_orbit_rotation()


func _apply_orbit_rotation() -> void:
	rotation = Vector3(_pitch, _yaw, 0.0)
