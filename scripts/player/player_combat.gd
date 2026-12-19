class_name PlayerCombat
extends Node

enum State { FREE, ATTACK, DODGE, STAGGER, DEAD }

@export var weapon: WeaponData
@export var max_stamina: float = 100.0
@export var regen_rate: float = 32.0
@export var dodge_cost: float = 22.0
@export var arc: MeleeArc
@export var animator: PlayerAnimator
@onready var actor: PlayerController = get_parent() as PlayerController
@onready var stamina: float = max_stamina

@export var flask_charges: int = 3
@export var flask_healing: float = 80.0
var heal_cooldown: float = 0.0
var state: State = State.FREE
var target: ValeEnemy
var _time: float = 0.0
var _duration: float = 0.0
var _regen_delay: float = 0.0
var _queued: StringName
var _buffer: float = 0.0
var _heavy: bool = false
var _second: bool = false
var _direction: Vector3
var _exhausted: bool = false


func handle_input(event: InputEvent) -> void:
	if state == State.DEAD:
		return
	if event.is_action_pressed(&"heal"):
		if state == State.FREE and heal_cooldown <= 0.0 and flask_charges > 0 and actor.hurtbox.health < actor.hurtbox.max_health:
			actor.hurtbox.health = minf(actor.hurtbox.max_health, actor.hurtbox.health + flask_healing)
			flask_charges -= 1
			heal_cooldown = 4.0
		return
	if event.is_action_pressed(&"lock_target"):
		target = null if is_instance_valid(target) else _find_target()
		return
	for action: StringName in [&"dodge", &"attack_light", &"attack_heavy"]:
		if event.is_action_pressed(action):
			_queued = action
			_buffer = 0.4
			return


func tick(delta: float, direction: Vector3) -> void:
	_time += delta
	heal_cooldown = maxf(0.0, heal_cooldown - delta)
	_regen_delay -= delta
	_buffer -= delta
	if _regen_delay <= 0.0 and state in [State.FREE, State.STAGGER]:
		stamina = minf(max_stamina, stamina + regen_rate * delta)
		if stamina >= 20.0:
			_exhausted = false
	if is_instance_valid(target):
		if not target.active or actor.global_position.distance_to(target.global_position) > 21.0 or not MeleeArc.clear_path(arc, target.hurtbox):
			target = null
	actor.camera_rig.focus = target
	if state == State.DEAD:
		return
	var phase: float = _time / maxf(_duration, 0.01)
	if state == State.DODGE:
		actor.hurtbox.invulnerable = phase >= 0.05 and phase < 0.61
	elif state == State.ATTACK:
		var start: float = 0.44 if _heavy else 0.32
		if phase >= start and phase <= start + 0.22:
			var strength: float = weapon.heavy_damage_multiplier if _heavy else (1.15 if _second else 1.0)
			arc.strike(weapon.reach_meters + 0.85, weapon.base_damage * strength, weapon.poise_damage * strength)
	var cancel: bool = state == State.ATTACK and phase >= (0.67 if _queued == &"dodge" else 0.77)
	if phase >= 1.0:
		state = State.FREE
		arc.close()
	if (state != State.FREE and not cancel) or _buffer <= 0.0 or not actor.is_on_floor():
		return
	if _queued == &"dodge" and stamina >= dodge_cost:
		_spend(dodge_cost)
		_direction = direction.normalized() if not direction.is_zero_approx() else -actor.visual_root.global_basis.z
		_start(State.DODGE, &"Dodge")
	elif _queued != &"dodge" and actor.weapon_equipped:
		var heavy: bool = _queued == &"attack_heavy"
		var cost: float = weapon.stamina_cost_heavy if heavy else weapon.stamina_cost_light
		if stamina < cost:
			return
		_spend(cost)
		_second = cancel and not _heavy and not _second and not heavy
		_heavy = heavy
		_direction = facing()
		_start(State.ATTACK, &"AttackHeavy" if heavy else (&"AttackLight2" if _second else &"AttackLight"))


func facing() -> Vector3:
	if is_instance_valid(target):
		var offset: Vector3 = target.global_position - actor.global_position
		return Vector3(offset.x, 0.0, offset.z).normalized()
	return -actor.camera_rig.get_yaw_basis().z


func motion() -> Vector3:
	var phase: float = _time / maxf(_duration, 0.01)
	if state == State.DODGE:
		return _direction * 8.4 * sin(PI * clampf(phase * 1.25, 0.0, 1.0))
	if state == State.ATTACK and phase > 0.14 and phase < 0.49:
		return _direction * 2.15
	return Vector3.ZERO


func use_sprint(delta: float) -> bool:
	if _exhausted or state != State.FREE:
		return false
	_spend(12.0 * delta)
	_exhausted = stamina <= 0.0
	return true


func react(staggered: bool) -> void:
	if staggered or state == State.FREE:
		_start(State.STAGGER, &"Stagger" if staggered else &"HitReact")


func die() -> void:
	target = null
	actor.camera_rig.focus = null
	_start(State.DEAD, &"Death")


func _start(next: State, clip: StringName) -> void:
	state = next
	arc.close()
	_duration = animator.play_action(clip)
	_time = 0.0
	_buffer = 0.0
	if state == State.ATTACK or state == State.DODGE:
		actor.visual_root.rotation.y = atan2(-_direction.x, -_direction.z)


func _spend(cost: float) -> void:
	stamina = maxf(stamina - cost, 0.0)
	_regen_delay = 0.75


func _find_target() -> ValeEnemy:
	var best: ValeEnemy
	var score: float = INF
	var forward: Vector3 = -actor.camera_rig.get_yaw_basis().z
	for node: Node in get_tree().get_nodes_in_group(&"vale_enemies"):
		var enemy: ValeEnemy = node as ValeEnemy
		if not enemy.active or enemy.is_queued_for_deletion():
			continue
		var offset: Vector3 = enemy.global_position - actor.global_position
		var alignment: float = forward.dot(offset.normalized())
		var rank: float = offset.length() + 6.0 * (1.0 - alignment)
		if offset.length() < 17.0 and alignment > 0.15 and rank < score and MeleeArc.clear_path(arc, enemy.hurtbox):
			best = enemy
			score = rank
	return best
