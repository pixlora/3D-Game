class_name ValeEnemy
extends CharacterBody3D

const Motion = preload("res://scripts/enemies/vale_motion.gd")

signal footfall
signal alerted

enum State { IDLE, PATROL, CHASE, ATTACK, HIT, STAGGER, DEAD, RETURN }

@export var stats: EnemyStats
@export var patrol: Path3D
@export var animations: AnimationPlayer
@export var aggro_radius: float = 13.0
@export var leash: float = 24.0
@export_range(1.0, 20.0, 0.5) var turn_rate: float = 8.0

@onready var hurtbox: Hurtbox = $HurtboxArea
@onready var arc: MeleeArc = $MeleeArc
@onready var agent: NavigationAgent3D = $NavigationAgent3D
var state: State = State.IDLE
var active: bool = false
var _player: PlayerController
var _home: Vector3
var _waypoint: int = 0
var _elapsed: float = 0.0
var _cooldown: float = 0.0
var _repath: float = 0.0
var _alternate: bool = false
var _duration: float = 0.0
var _motion: Motion
var _last_step: int = -1
var _watch: float = 0.0


func _ready() -> void:
	_home = global_position
	hurtbox.max_health = stats.health
	hurtbox.health = stats.health
	hurtbox.max_poise = stats.poise
	hurtbox.reset_poise()
	hurtbox.invulnerable = stats.boss
	hurtbox.damaged.connect(_damaged)
	hurtbox.died.connect(_die)
	arc.targets_player = true
	agent.target_desired_distance = 0.55
	floor_snap_length = 0.45
	add_to_group(&"vale_enemies")
	var rig: Skeleton3D = animations.get_parent().find_child("Skeleton3D", true, false) as Skeleton3D
	if rig:
		_motion = Motion.new()
		_motion.clock = fposmod(_home.x * 1.73 + _home.z, TAU)
		rig.add_child(_motion)
		animations.play(&"Idle")
		animations.seek(_motion.clock / TAU * animations.current_animation_length, true)


func engage(player: PlayerController) -> void:
	_player = player
	active = true
	hurtbox.invulnerable = false
	if stats.boss:
		_change(State.CHASE)


func _physics_process(delta: float) -> void:
	if not active or not is_instance_valid(_player) or _player.hurtbox.health <= 0.0:
		return
	if NavigationServer3D.map_get_iteration_id(agent.get_navigation_map()) == 0:
		return
	_elapsed += delta
	_cooldown -= delta
	_repath -= delta
	var offset: Vector3 = _player.global_position - global_position
	var distance: float = offset.length()
	var motion: Vector3 = Vector3.ZERO
	match state:
		State.IDLE, State.PATROL:
			if distance < aggro_radius and (distance < 5.0 or -global_basis.z.dot(offset.normalized()) > 0.2) and _can_see_player():
				_change(State.CHASE)
			elif _watch > 0.0:
				_watch -= delta
			elif patrol and patrol.curve and patrol.curve.point_count > 0:
				_change(State.PATROL)
				var point: Vector3 = patrol.to_global(patrol.curve.get_point_position(_waypoint))
				if global_position.distance_to(point) < 1.25 or _elapsed > 10.0:
					_waypoint = (_waypoint + 1) % patrol.curve.point_count
					_elapsed = 0.0
					_watch = 0.65 + 0.32 * (_waypoint % 3)
					_change(State.IDLE)
				else:
					motion = _follow(point, 1.25)
		State.RETURN:
			if _home.distance_to(global_position) < 1.3:
				_change(State.IDLE)
			else:
				motion = _follow(_home, stats.speed)
		State.CHASE:
			if not stats.boss and (distance > leash or global_position.distance_to(_home) > leash):
				_change(State.RETURN)
			elif distance <= stats.reach - 0.32 and _can_see_player():
				_face(offset)
				if _cooldown <= 0.0 and -global_basis.z.dot(offset.normalized()) > 0.55:
					_change(State.ATTACK)
				else:
					_play(&"Idle")
			else:
				var speed: float = stats.speed * (1.32 if _enraged() else 1.0)
				motion = _follow(_player.global_position, speed)
		State.ATTACK:
			var phase: float = _elapsed / _duration
			if phase < 0.28:
				_face(offset)
			# Commit forward once the wind-up ends. Dodges can now evade the line of attack.
			if not _alternate and phase > 0.28 and phase < 0.53 and distance > 1.32:
				motion = -global_basis.z * sin((phase - 0.28) * PI / 0.25) * 1.85
			if phase >= 0.43 and phase <= 0.64:
				arc.strike(stats.reach, stats.damage, 34.0 if stats.elite else 21.0, -0.05 if stats.elite and _alternate else 0.38)
			elif phase >= 1.0:
				_cooldown = 0.45 if _enraged() else 0.8
				_change(State.CHASE)
		State.HIT, State.STAGGER:
			if _elapsed >= _duration:
				_change(State.CHASE)
	var planar: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	var acceleration: float = 18.0 if state in [State.PATROL, State.CHASE, State.RETURN] else 34.0
	planar = planar.move_toward(motion, acceleration * delta)
	velocity = Vector3(planar.x, maxf(velocity.y - delta * 21.0, -30.0), planar.z)
	move_and_slide()
	_update_motion(delta, offset)


func _update_motion(delta: float, offset: Vector3) -> void:
	if not _motion:
		return
	var speed: float = Vector2(get_real_velocity().x, get_real_velocity().z).length()
	var moving: bool = state in [State.PATROL, State.RETURN, State.CHASE] and speed > 0.22
	var blend: float = 1.0 - exp(-12.0 * delta)
	_motion.clock += delta
	_motion.gait = lerpf(_motion.gait, 1.0 if moving else 0.0, blend)
	_motion.pace = lerpf(_motion.pace, smoothstep(1.25, 3.2, speed), blend)
	if moving:
		var walking: bool = state == State.PATROL
		var clip: StringName = &"Walk" if walking else (&"Charge" if stats.elite else &"Chase")
		_play(clip)
		var stride: float = 1.24 if walking else (2.25 if stats.elite else 1.94)
		animations.speed_scale = clampf(speed * animations.current_animation_length / stride, 0.65, 2.05)
		_motion.cycle = TAU * animations.current_animation_position / animations.current_animation_length
		var step: int = int(_motion.cycle / PI)
		if _last_step != step and _last_step >= 0 and is_on_floor():
			footfall.emit()
		_last_step = step
	else:
		_last_step = -1
		animations.speed_scale = 1.0
		if state in [State.PATROL, State.CHASE, State.RETURN]:
			_play(&"Idle")
	var look: float = sin(_motion.clock * 1.22) * 0.32
	if state in [State.CHASE, State.ATTACK]:
		look = clampf(angle_difference(rotation.y, atan2(-offset.x, -offset.z)), -0.53, 0.53)
	_motion.aim = lerpf(_motion.aim, look, blend)
	var phase: float = _elapsed / _duration if state == State.ATTACK else 0.0
	_motion.brace = smoothstep(0.0, 0.29, phase) * (1.0 - smoothstep(0.58, 0.96, phase))
	_motion.strike = smoothstep(0.32, 0.53, phase) * (1.0 - smoothstep(0.56, 0.91, phase))
	_motion.recoil = move_toward(_motion.recoil, 0.0, delta * 4.5)


func _can_see_player() -> bool:
	return MeleeArc.clear_path(arc, _player.hurtbox)


func _enraged() -> bool:
	return stats.boss and hurtbox.health <= stats.health * 0.5


func _face(direction: Vector3) -> void:
	if Vector2(direction.x, direction.z).length_squared() > 0.001:
		var rate: float = turn_rate * (0.55 if state == State.ATTACK else 1.0)
		rotation.y = rotate_toward(rotation.y, atan2(-direction.x, -direction.z), rate * get_physics_process_delta_time())


func _follow(destination: Vector3, speed: float) -> Vector3:
	if _repath <= 0.0:
		agent.target_position = destination
		_repath = 0.23
	var direction: Vector3 = agent.get_next_path_position() - global_position
	direction.y = 0.0
	if agent.is_navigation_finished() and state == State.CHASE and _can_see_player():
		direction = destination - global_position
		direction.y = 0.0
	_face(direction)
	var heading: Vector3 = direction.normalized()
	return heading * speed * smoothstep(-0.45, 0.78, -global_basis.z.dot(heading))


func _change(next: State) -> void:
	if state == next:
		return
	arc.close()
	_elapsed = 0.0
	_repath = 0.0
	if next == State.CHASE and state in [State.IDLE, State.PATROL, State.RETURN]:
		alerted.emit()
	animations.speed_scale = 1.0
	state = next
	match state:
		State.IDLE: _play(&"Idle")
		State.PATROL: _play(&"Walk")
		State.ATTACK:
			_alternate = not _alternate
			var clip: StringName = &"Attack" if _alternate else &"LungeAttack"
			if stats.elite:
				clip = &"AttackSweep" if _alternate else &"AttackCleave"
			var rate: float = 1.23 if _enraged() else 1.0
			animations.play(clip, 0.09, rate)
			_duration = animations.get_animation(clip).length / rate
		State.HIT:
			animations.play(&"HitReact", 0.06, 2.0)
			_duration = 0.34
		State.STAGGER:
			animations.play(&"Stagger", 0.07)
			_duration = 1.05
		State.DEAD: animations.play(&"Death", 0.1)


func _play(clip: StringName) -> void:
	if animations.current_animation != clip:
		animations.play(clip, 0.14)


func _damaged(staggered: bool) -> void:
	if _motion:
		_motion.recoil = 0.62 if stats.elite else 1.0
	if staggered:
		_change(State.STAGGER)
	elif not stats.elite and state != State.STAGGER:
		_change(State.HIT)
	elif state in [State.IDLE, State.PATROL, State.RETURN]:
		_change(State.CHASE)


func _die() -> void:
	if _motion:
		_motion.active = false
	_change(State.DEAD)
	active = false
	collision_layer = 0
	collision_mask = 0
	hurtbox.monitorable = false
