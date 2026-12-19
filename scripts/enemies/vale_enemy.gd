class_name ValeEnemy
extends CharacterBody3D

enum State { IDLE, PATROL, CHASE, ATTACK, HIT, STAGGER, DEAD, RETURN }

@export var stats: EnemyStats
@export var patrol: Path3D
@export var animations: AnimationPlayer
@export var aggro_radius: float = 13.0
@export var leash: float = 24.0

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
			elif patrol and patrol.curve:
				_change(State.PATROL)
				var point: Vector3 = patrol.to_global(patrol.curve.get_point_position(_waypoint))
				if global_position.distance_to(point) < 1.25 or _elapsed > 10.0:
					_waypoint = (_waypoint + 1) % patrol.curve.point_count
					_elapsed = 0.0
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
				if _cooldown <= 0.0:
					_change(State.ATTACK)
				else:
					_play(&"Idle")
			else:
				var speed: float = stats.speed * (1.32 if _enraged() else 1.0)
				motion = _follow(_player.global_position, speed)
				_play(&"Charge" if stats.elite else &"Chase")
		State.ATTACK:
			var phase: float = _elapsed / _duration
			if phase < 0.28:
				_face(offset)
			elif phase >= 0.43 and phase <= 0.64:
				arc.strike(stats.reach, stats.damage, 34.0 if stats.elite else 21.0, -0.05 if stats.elite and _alternate else 0.38)
			elif phase >= 1.0:
				_cooldown = 0.45 if _enraged() else 0.8
				_change(State.CHASE)
		State.HIT, State.STAGGER:
			if _elapsed >= _duration:
				_change(State.CHASE)
	velocity = Vector3(motion.x, maxf(velocity.y - delta * 21.0, -30.0), motion.z)
	move_and_slide()


func _can_see_player() -> bool:
	return MeleeArc.clear_path(arc, _player.hurtbox)


func _enraged() -> bool:
	return stats.boss and hurtbox.health <= stats.health * 0.5


func _face(direction: Vector3) -> void:
	if Vector2(direction.x, direction.z).length_squared() > 0.001:
		rotation.y = atan2(-direction.x, -direction.z)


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
	return direction.normalized() * speed


func _change(next: State) -> void:
	if state == next:
		return
	arc.close()
	_elapsed = 0.0
	_repath = 0.0
	state = next
	match state:
		State.IDLE: _play(&"Idle")
		State.PATROL, State.RETURN: _play(&"Walk")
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
	if staggered:
		_change(State.STAGGER)
	elif not stats.elite and state != State.STAGGER:
		_change(State.HIT)
	elif state in [State.IDLE, State.PATROL, State.RETURN]:
		_change(State.CHASE)


func _die() -> void:
	_change(State.DEAD)
	active = false
	collision_layer = 0
	collision_mask = 0
	hurtbox.monitorable = false
