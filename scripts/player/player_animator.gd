class_name PlayerAnimator
extends Node

@export var controller: PlayerController
@export var animation_player: AnimationPlayer
@export var model_root: Node3D
@export_range(0.0, 0.5, 0.01) var default_blend_time: float = 0.18
@export_range(2.0, 25.0, 0.5) var blend_space_smoothing: float = 11.0

# Clip stance ground speeds (m/s) measured from biomechanical strides at 1.0x cadence.
const NAT_WALK_SPEED: float = 1.50
const NAT_COMBAT_WALK_SPEED: float = 1.60
const NAT_JOG_SPEED: float = 3.20
const NAT_RUN_SPEED: float = 4.70
const NAT_SPRINT_SPEED: float = 6.90
const NAT_BACK_SPEED: float = 1.35
const NAT_STRAFE_SPEED: float = 1.40

var expr_jumping: bool = false
var expr_falling: bool = false
var expr_grounded: bool = true
var expr_moving: bool = false
var expr_stopping: bool = false
var expr_turn_left: bool = false
var expr_turn_right: bool = false
var expr_in_combat: bool = false
var expr_to_combat: bool = false
var expr_to_explore: bool = false
var expr_to_unarmed: bool = false
var expr_to_armed: bool = false
var expr_exit_land_explore: bool = false
var expr_exit_land_combat: bool = false
var expr_exit_land_unarmed: bool = false
var expr_exit_stop: bool = false
var expr_exit_turn: bool = false

var _action: AnimationNodeAnimation
var _anim_tree: AnimationTree
var _playback: AnimationNodeStateMachinePlayback
var _active_clip: StringName = &"Idle"
var _blend_pos: Vector2 = Vector2.ZERO
var _combat_blend_pos: Vector2 = Vector2.ZERO
var _time_scale: float = 1.0
var _stop_latch_timer: float = 0.0
var _had_fast_motion: bool = false
var _last_sm_node: StringName = &"Ground"
var _sm_elapsed: float = 0.0


func _ready() -> void:
	if not animation_player and model_root and is_instance_valid(model_root):
		animation_player = model_root.find_child("AnimationPlayer", true, false) as AnimationPlayer

	if not controller or not is_instance_valid(controller):
		push_warning("PlayerAnimator has no valid PlayerController assigned.")
		return
	if not animation_player or not is_instance_valid(animation_player):
		push_warning("PlayerAnimator has no valid AnimationPlayer assigned.")
		return

	_build_animation_tree()


func _physics_process(delta: float) -> void:
	if not _anim_tree or not controller or not is_instance_valid(controller):
		return

	var grounded: bool = controller.is_on_floor()
	var state: StringName = controller.get_movement_state()
	var horiz_speed: float = controller.get_horizontal_speed()
	var local_vel: Vector3 = controller.get_local_velocity()
	var fwd_vel: float = -local_vel.z
	var right_vel: float = local_vel.x
	var is_moving_in: bool = controller.is_moving_input()
	var in_combat: bool = controller.is_combat_stance()
	var equipped: bool = controller.is_weapon_equipped()

	if horiz_speed > 2.2:
		_had_fast_motion = true
	elif horiz_speed < 0.25 and not is_moving_in:
		_had_fast_motion = false

	_stop_latch_timer = maxf(0.0, _stop_latch_timer - delta)
	if grounded and not is_moving_in and _had_fast_motion and horiz_speed > 1.25:
		_stop_latch_timer = 0.14
		_had_fast_motion = false

	expr_grounded = grounded
	expr_jumping = (not grounded) and (state == &"jump" or controller.velocity.y > 0.2)
	expr_falling = (not grounded) and not expr_jumping
	expr_moving = grounded and is_moving_in and horiz_speed > 0.30
	expr_in_combat = in_combat
	expr_to_combat = in_combat and equipped
	expr_to_explore = (not in_combat) and equipped
	expr_to_unarmed = not equipped
	expr_to_armed = equipped and (not in_combat)
	expr_stopping = grounded and (not is_moving_in) and (not in_combat) and equipped and (_stop_latch_timer > 0.0 or controller.is_stopping()) and animation_player.has_animation(&"Stop")

	var turn_yaw: float = controller.get_turn_rate_yaw()
	var in_place_turn: bool = grounded and (not in_combat) and equipped and horiz_speed < 1.05 and absf(turn_yaw) > 2.2
	expr_turn_left = in_place_turn and turn_yaw > 0.0 and animation_player.has_animation(&"TurnLeft")
	expr_turn_right = in_place_turn and turn_yaw < 0.0 and animation_player.has_animation(&"TurnRight")

	var cur_node_pre: StringName = _playback.get_current_node() if _playback else &"Ground"
	if cur_node_pre != _last_sm_node:
		_last_sm_node = cur_node_pre
		_sm_elapsed = 0.0
	else:
		_sm_elapsed += delta

	var land_done: bool = expr_moving or _sm_elapsed >= (_clip_len(&"Land", 0.53) - 0.14)
	expr_exit_land_explore = land_done and equipped and (not in_combat)
	expr_exit_land_combat = land_done and equipped and in_combat
	expr_exit_land_unarmed = land_done and (not equipped)
	expr_exit_stop = expr_moving or _sm_elapsed >= (_clip_len(&"Stop", 0.60) - 0.16)
	expr_exit_turn = expr_moving or (not expr_turn_left and not expr_turn_right and _sm_elapsed >= 0.14)

	# 4-tier Explore BlendSpace2D target: Walk (0.24) -> Jog (0.48) -> Run (0.72) -> Sprint (1.00)
	var target_blend := Vector2.ZERO
	var target_combat_blend := Vector2.ZERO
	if horiz_speed > 0.10:
		var bs_y: float = 0.0
		var cbs_y: float = 0.0
		if fwd_vel >= 0.0:
			if fwd_vel <= controller.walk_speed:
				bs_y = (fwd_vel / maxf(controller.walk_speed, 0.01)) * 0.24
			elif fwd_vel <= controller.jog_speed:
				bs_y = 0.24 + ((fwd_vel - controller.walk_speed) / maxf(controller.jog_speed - controller.walk_speed, 0.01)) * 0.24
			elif fwd_vel <= controller.run_speed:
				bs_y = 0.48 + ((fwd_vel - controller.jog_speed) / maxf(controller.run_speed - controller.jog_speed, 0.01)) * 0.24
			else:
				bs_y = 0.72 + clampf((fwd_vel - controller.run_speed) / maxf(controller.sprint_speed - controller.run_speed, 0.01), 0.0, 1.0) * 0.28

			if fwd_vel <= controller.combat_walk_speed:
				cbs_y = (fwd_vel / maxf(controller.combat_walk_speed, 0.01)) * 0.35
			elif fwd_vel <= controller.run_speed:
				cbs_y = 0.35 + ((fwd_vel - controller.combat_walk_speed) / maxf(controller.run_speed - controller.combat_walk_speed, 0.01)) * 0.40
			else:
				cbs_y = 0.75 + clampf((fwd_vel - controller.run_speed) / maxf(controller.sprint_speed - controller.run_speed, 0.01), 0.0, 1.0) * 0.25
		else:
			bs_y = -clampf((-fwd_vel) / maxf(controller.walk_speed, 0.01), 0.0, 1.0) * 0.28
			cbs_y = -clampf((-fwd_vel) / maxf(controller.combat_walk_speed, 0.01), 0.0, 1.0) * 0.35

		var bs_x: float = clampf(right_vel / maxf(controller.walk_speed, 0.01), -1.0, 1.0) * 0.28
		var cbs_x: float = clampf(right_vel / maxf(controller.combat_walk_speed, 0.01), -1.0, 1.0) * 0.35
		if not controller.is_strafe_active() and fwd_vel > 0.45:
			bs_x *= 0.25
			cbs_x *= 0.25
		target_blend = Vector2(bs_x, bs_y)
		target_combat_blend = Vector2(cbs_x, cbs_y)

	var alpha: float = 1.0 - exp(-blend_space_smoothing * delta)
	_blend_pos = _blend_pos.lerp(target_blend, alpha)
	_combat_blend_pos = _combat_blend_pos.lerp(target_combat_blend, alpha)

	_anim_tree.set(&"parameters/LocomotionSM/Ground/blend_position", _blend_pos)
	_anim_tree.set(&"parameters/LocomotionSM/UnarmedGround/blend_position", _blend_pos)
	_anim_tree.set(&"parameters/LocomotionSM/CombatGround/blend_position", _combat_blend_pos)

	var current_sm_node: StringName = _playback.get_current_node() if _playback else &"Ground"
	var target_scale: float = 1.0
	if current_sm_node == &"Ground" or current_sm_node == &"UnarmedGround":
		target_scale = _compute_cadence_scale(horiz_speed, _blend_pos, false)
	elif current_sm_node == &"CombatGround":
		target_scale = _compute_cadence_scale(horiz_speed, _combat_blend_pos, true)
	_time_scale = lerpf(_time_scale, target_scale, 1.0 - exp(-14.0 * delta))
	_anim_tree.set(&"parameters/LocoSpeed/scale", _time_scale)

	_active_clip = _resolve_active_clip_name(current_sm_node, state, horiz_speed, _blend_pos, _combat_blend_pos, equipped, in_combat)


func play_action(clip: StringName) -> float:
	_action.animation = clip
	_anim_tree.set(&"parameters/ActionShot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	return animation_player.get_animation(clip).length


func get_active_clip() -> StringName:
	return _active_clip


func get_blend_position() -> Vector2:
	return _combat_blend_pos if controller and controller.is_combat_stance() else _blend_pos


func get_time_scale() -> float:
	return _time_scale


func get_animation_tree() -> AnimationTree:
	return _anim_tree


func _build_animation_tree() -> void:
	_anim_tree = AnimationTree.new()
	_anim_tree.name = "HeroLocomotionTree"
	add_child(_anim_tree)

	var sm := AnimationNodeStateMachine.new()

	var ground := _make_ground_blend_space(false)
	sm.add_node(&"Ground", ground, Vector2(0.0, 0.0))

	var combat_ground := _make_combat_blend_space()
	sm.add_node(&"CombatGround", combat_ground, Vector2(0.0, -210.0))

	var unarmed_ground := _make_ground_blend_space(true)
	sm.add_node(&"UnarmedGround", unarmed_ground, Vector2(0.0, 210.0))

	_add_anim_state(sm, &"Stop", _pick_anim(&"Stop", &"Idle"), Vector2(-220.0, 120.0))
	_add_anim_state(sm, &"TurnLeft", _pick_anim(&"TurnLeft", &"Walk"), Vector2(-340.0, -40.0))
	_add_anim_state(sm, &"TurnRight", _pick_anim(&"TurnRight", &"Walk"), Vector2(-340.0, 50.0))
	_add_anim_state(sm, &"Jump", _pick_anim(&"Jump", &"Idle"), Vector2(260.0, -140.0))
	_add_anim_state(sm, &"Fall", _pick_anim(&"Fall", &"Jump"), Vector2(400.0, 0.0))
	_add_anim_state(sm, &"Land", _pick_anim(&"Land", &"Idle"), Vector2(260.0, 140.0))

	sm.add_transition(&"Start", &"Ground", _make_transition("", false, 0.0))

	# Exploration <-> Combat <-> Unarmed transitions (smooth 0.22s cross-fades)
	sm.add_transition(&"Ground", &"CombatGround", _make_transition("expr_to_combat", false, 0.22))
	sm.add_transition(&"CombatGround", &"Ground", _make_transition("expr_to_explore", false, 0.22))
	sm.add_transition(&"Ground", &"UnarmedGround", _make_transition("expr_to_unarmed", false, 0.22))
	sm.add_transition(&"UnarmedGround", &"Ground", _make_transition("expr_to_armed", false, 0.22))
	sm.add_transition(&"CombatGround", &"UnarmedGround", _make_transition("expr_to_unarmed", false, 0.22))
	sm.add_transition(&"UnarmedGround", &"CombatGround", _make_transition("expr_to_combat", false, 0.22))

	# Airborne & landing transitions
	sm.add_transition(&"Ground", &"Jump", _make_transition("expr_jumping", false, 0.08))
	sm.add_transition(&"Ground", &"Fall", _make_transition("expr_falling", false, 0.14))
	sm.add_transition(&"CombatGround", &"Jump", _make_transition("expr_jumping", false, 0.08))
	sm.add_transition(&"CombatGround", &"Fall", _make_transition("expr_falling", false, 0.14))
	sm.add_transition(&"UnarmedGround", &"Jump", _make_transition("expr_jumping", false, 0.08))
	sm.add_transition(&"UnarmedGround", &"Fall", _make_transition("expr_falling", false, 0.14))

	sm.add_transition(&"Jump", &"Fall", _make_transition("expr_falling", false, 0.16))
	sm.add_transition(&"Jump", &"Land", _make_transition("expr_grounded", false, 0.07))
	sm.add_transition(&"Fall", &"Land", _make_transition("expr_grounded", false, 0.07))

	sm.add_transition(&"Land", &"Ground", _make_transition("expr_exit_land_explore", false, 0.12))
	sm.add_transition(&"Land", &"CombatGround", _make_transition("expr_exit_land_combat", false, 0.14))
	sm.add_transition(&"Land", &"UnarmedGround", _make_transition("expr_exit_land_unarmed", false, 0.14))

	# Stopping & turning transitions
	sm.add_transition(&"Ground", &"Stop", _make_transition("expr_stopping", false, 0.10))
	sm.add_transition(&"Stop", &"Ground", _make_transition("expr_exit_stop", false, 0.14))

	sm.add_transition(&"Ground", &"TurnLeft", _make_transition("expr_turn_left", false, 0.10))
	sm.add_transition(&"TurnLeft", &"Ground", _make_transition("expr_exit_turn", false, 0.14))

	sm.add_transition(&"Ground", &"TurnRight", _make_transition("expr_turn_right", false, 0.10))
	sm.add_transition(&"TurnRight", &"Ground", _make_transition("expr_exit_turn", false, 0.14))

	var bt := AnimationNodeBlendTree.new()
	bt.add_node(&"LocomotionSM", sm, Vector2(-220.0, 80.0))
	var ts := AnimationNodeTimeScale.new()
	bt.add_node(&"LocoSpeed", ts, Vector2(60.0, 80.0))
	bt.connect_node(&"LocoSpeed", 0, &"LocomotionSM")
	_action = AnimationNodeAnimation.new()
	_action.animation = &"AttackLight"
	bt.add_node(&"Action", _action, Vector2(50.0, 280.0))
	var shot: AnimationNodeOneShot = AnimationNodeOneShot.new()
	shot.fadein_time = 0.07
	shot.fadeout_time = 0.11
	bt.add_node(&"ActionShot", shot, Vector2(320.0, 80.0))
	bt.connect_node(&"ActionShot", 0, &"LocoSpeed")
	bt.connect_node(&"ActionShot", 1, &"Action")
	bt.connect_node(&"output", 0, &"ActionShot")

	_anim_tree.tree_root = bt
	_anim_tree.anim_player = _anim_tree.get_path_to(animation_player)
	_anim_tree.advance_expression_base_node = _anim_tree.get_path_to(self)
	_anim_tree.active = true
	_playback = _anim_tree.get(&"parameters/LocomotionSM/playback") as AnimationNodeStateMachinePlayback


func _make_ground_blend_space(unarmed: bool) -> AnimationNodeBlendSpace2D:
	var bs := AnimationNodeBlendSpace2D.new()
	bs.blend_mode = AnimationNodeBlendSpace2D.BLEND_MODE_INTERPOLATED
	bs.min_space = Vector2(-0.6, -0.6)
	bs.max_space = Vector2(0.6, 1.1)
	bs.sync = true

	var idle_clip: StringName = _pick_anim(&"IdleUnarmed", &"Idle") if unarmed else &"Idle"
	var walk_clip: StringName = _pick_anim(&"WalkUnarmed", &"Walk") if unarmed else &"Walk"

	_add_bs_point(bs, idle_clip, Vector2(0.0, 0.0), &"Idle" if unarmed else idle_clip)
	_add_bs_point(bs, walk_clip, Vector2(0.0, 0.24), &"Walk" if unarmed else walk_clip)
	_add_bs_point(bs, _pick_anim(&"Jog", &"Walk"), Vector2(0.0, 0.48), &"Jog")
	_add_bs_point(bs, &"Run", Vector2(0.0, 0.72), &"Run")
	_add_bs_point(bs, &"Sprint", Vector2(0.0, 1.00), &"Sprint")
	_add_bs_point(bs, _pick_anim(&"WalkBackward", &"Walk"), Vector2(0.0, -0.28), &"WalkBackward")
	_add_bs_point(bs, _pick_anim(&"StrafeLeft", &"Walk"), Vector2(-0.28, 0.0), &"StrafeLeft")
	_add_bs_point(bs, _pick_anim(&"StrafeRight", &"Walk"), Vector2(0.28, 0.0), &"StrafeRight")
	return bs


func _make_combat_blend_space() -> AnimationNodeBlendSpace2D:
	var bs := AnimationNodeBlendSpace2D.new()
	bs.blend_mode = AnimationNodeBlendSpace2D.BLEND_MODE_INTERPOLATED
	bs.min_space = Vector2(-0.6, -0.6)
	bs.max_space = Vector2(0.6, 1.1)
	bs.sync = true

	_add_bs_point(bs, _pick_anim(&"CombatIdle", &"Idle"), Vector2(0.0, 0.0), &"CombatIdle")
	_add_bs_point(bs, _pick_anim(&"CombatWalk", &"Walk"), Vector2(0.0, 0.35), &"CombatWalk")
	_add_bs_point(bs, _pick_anim(&"CombatWalkBackward", &"WalkBackward"), Vector2(0.0, -0.35), &"CombatWalkBackward")
	_add_bs_point(bs, _pick_anim(&"CombatStrafeLeft", &"StrafeLeft"), Vector2(-0.35, 0.0), &"CombatStrafeLeft")
	_add_bs_point(bs, _pick_anim(&"CombatStrafeRight", &"StrafeRight"), Vector2(0.35, 0.0), &"CombatStrafeRight")
	_add_bs_point(bs, &"Run", Vector2(0.0, 0.75), &"Run")
	_add_bs_point(bs, &"Sprint", Vector2(0.0, 1.00), &"Sprint")
	return bs


func _add_bs_point(bs: AnimationNodeBlendSpace2D, anim_name: StringName, pos: Vector2, point_name: StringName) -> void:
	var n := AnimationNodeAnimation.new()
	n.animation = anim_name
	bs.add_blend_point(n, pos, -1, point_name)


func _add_anim_state(sm: AnimationNodeStateMachine, state_name: StringName, anim_name: StringName, pos: Vector2) -> void:
	var n := AnimationNodeAnimation.new()
	n.animation = anim_name
	sm.add_node(state_name, n, pos)


func _make_transition(expr: String, at_end: bool, xfade: float) -> AnimationNodeStateMachineTransition:
	var t := AnimationNodeStateMachineTransition.new()
	t.xfade_time = xfade
	t.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_AUTO
	if at_end:
		t.switch_mode = AnimationNodeStateMachineTransition.SWITCH_MODE_AT_END
	if not expr.is_empty():
		t.advance_expression = expr
	return t


func _pick_anim(preferred: StringName, fallback: StringName) -> StringName:
	if animation_player and animation_player.has_animation(preferred):
		return preferred
	return fallback


func _clip_len(anim_name: StringName, fallback: float) -> float:
	if animation_player and animation_player.has_animation(anim_name):
		return animation_player.get_animation(anim_name).length
	return fallback


func _compute_cadence_scale(speed: float, bpos: Vector2, is_combat: bool) -> float:
	if speed < 0.25:
		return 1.0
	var ref_speed: float = NAT_COMBAT_WALK_SPEED if is_combat else NAT_WALK_SPEED
	if is_combat:
		if bpos.y < -0.15:
			ref_speed = NAT_BACK_SPEED
		elif absf(bpos.x) > absf(bpos.y) and absf(bpos.x) > 0.15:
			ref_speed = NAT_STRAFE_SPEED
		elif bpos.y <= 0.35:
			ref_speed = NAT_COMBAT_WALK_SPEED
		elif bpos.y <= 0.75:
			var tc: float = (bpos.y - 0.35) / 0.40
			ref_speed = lerpf(NAT_COMBAT_WALK_SPEED, NAT_RUN_SPEED, tc)
		else:
			var tc2: float = clampf((bpos.y - 0.75) / 0.25, 0.0, 1.0)
			ref_speed = lerpf(NAT_RUN_SPEED, NAT_SPRINT_SPEED, tc2)
		return clampf(speed / maxf(ref_speed, 0.1), 0.84, 1.24)

	if bpos.y < -0.12:
		ref_speed = NAT_BACK_SPEED
	elif absf(bpos.x) > absf(bpos.y) and absf(bpos.x) > 0.12:
		ref_speed = NAT_STRAFE_SPEED
	elif bpos.y <= 0.24:
		ref_speed = NAT_WALK_SPEED
	elif bpos.y <= 0.48:
		var t1: float = (bpos.y - 0.24) / 0.24
		ref_speed = lerpf(NAT_WALK_SPEED, NAT_JOG_SPEED, t1)
	elif bpos.y <= 0.72:
		var t2: float = (bpos.y - 0.48) / 0.24
		ref_speed = lerpf(NAT_JOG_SPEED, NAT_RUN_SPEED, t2)
	else:
		var t3: float = clampf((bpos.y - 0.72) / 0.28, 0.0, 1.0)
		ref_speed = lerpf(NAT_RUN_SPEED, NAT_SPRINT_SPEED, t3)
	return clampf(speed / maxf(ref_speed, 0.1), 0.82, 1.24)


func _resolve_active_clip_name(
	sm_node: StringName,
	ctrl_state: StringName,
	speed: float,
	bpos: Vector2,
	cbpos: Vector2,
	equipped: bool,
	in_combat: bool,
) -> StringName:
	if ctrl_state == &"jump":
		return &"Jump"
	if ctrl_state == &"fall":
		return &"Fall"
	if sm_node in [&"Jump", &"Fall", &"Land", &"Stop", &"TurnLeft", &"TurnRight"]:
		return sm_node
	if sm_node == &"CombatGround" or (in_combat and equipped):
		if ctrl_state == &"sprint" or cbpos.y >= 0.86:
			return &"Sprint"
		if ctrl_state == &"run" or cbpos.y >= 0.56:
			return &"Run"
		if cbpos.y <= -0.18:
			return &"CombatWalkBackward"
		if absf(cbpos.x) > absf(cbpos.y) and absf(cbpos.x) >= 0.18:
			return &"CombatStrafeLeft" if cbpos.x < 0.0 else &"CombatStrafeRight"
		if ctrl_state == &"combat_walk" or speed >= 0.30 or cbpos.y >= 0.18:
			return &"CombatWalk"
		return &"CombatIdle"

	if ctrl_state == &"sprint" or bpos.y >= 0.86:
		return &"Sprint"
	if ctrl_state == &"run" or bpos.y >= 0.60:
		return &"Run"
	if ctrl_state == &"jog" or bpos.y >= 0.36:
		return &"Jog"
	if bpos.y <= -0.14:
		return &"WalkBackward"
	if absf(bpos.x) > absf(bpos.y) and absf(bpos.x) >= 0.14:
		return &"StrafeLeft" if bpos.x < 0.0 else &"StrafeRight"
	if ctrl_state == &"walk" or speed >= 0.30 or bpos.y >= 0.12:
		return &"WalkUnarmed" if not equipped else &"Walk"
	return &"IdleUnarmed" if not equipped else &"Idle"
