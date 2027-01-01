class_name PlayerCombat
extends Node

enum State { FREE, ATTACK, DODGE, STAGGER, DEAD }
enum Swing { CUT, RETURN_CUT, HEAVY }

# Normalized timings in AttackLight, AttackLight2 and AttackHeavy respectively.
const CONTACT: Array[Vector2] = [Vector2(0.36, 0.57), Vector2(0.28, 0.49), Vector2(0.44, 0.65)]
const STRIDE: Array[float] = [0.71, 0.52, 1.02]
const CLIPS: Array[StringName] = [&"AttackLight", &"AttackLight2", &"AttackHeavy"]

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
var swing: Swing = Swing.CUT
var _hit_pause: float = 0.0
var _stride: float = 0.0
var _direction: Vector3
var _exhausted: bool = false


func _ready() -> void:
	arc.landed.connect(_on_contact)


func _on_contact(_victim: Hurtbox) -> void:
	# Freeze the attacking pose locally, leaving input, camera and the rest of the world live.
	_hit_pause = 0.066 if swing == Swing.HEAVY else 0.033


func is_in_hit_pause() -> bool:
	return _hit_pause > 0.0


func phase() -> float:
	return clampf(_time / maxf(_duration, 0.01), 0.0, 1.0)


func swing_progress() -> float:
	var window: Vector2 = CONTACT[swing]
	return smoothstep(window.x, window.y, phase())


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
			if _buffer > 0.0 and _queued == &"dodge":
				return
			_queued = action
			_buffer = 0.4
			return


func tick(delta: float, direction: Vector3) -> void:
	heal_cooldown = maxf(0.0, heal_cooldown - delta)
	_regen_delay -= delta
	if _regen_delay <= 0.0 and state in [State.FREE, State.STAGGER]:
		stamina = minf(max_stamina, stamina + regen_rate * delta)
		if stamina >= 20.0:
			_exhausted = false
	if not is_instance_valid(target) or not target.active or actor.global_position.distance_to(target.global_position) > 21.0 or not MeleeArc.clear_path(arc, target.hurtbox):
		target = null
	actor.camera_rig.focus = target
	if state == State.DEAD:
		return
	_hit_pause = maxf(0.0, _hit_pause - delta)
	if is_in_hit_pause():
		return
	_time += delta
	_buffer -= delta
	var progress: float = phase()
	if state == State.DODGE:
		actor.hurtbox.invulnerable = progress >= 0.05 and progress < 0.61
	elif state == State.ATTACK:
		_update_swing(progress)
	var cancel: bool = state == State.ATTACK and progress >= (0.67 if _queued == &"dodge" else 0.77)
	if progress >= 1.0:
		state = State.FREE
		arc.close()
	if (state != State.FREE and not cancel) or _buffer <= 0.0 or not actor.is_on_floor():
		return
	if _queued == &"dodge" and stamina >= dodge_cost:
		_spend(dodge_cost)
		_direction = direction.normalized()
		if _direction.is_zero_approx():
			_direction = -facing() if is_instance_valid(target) else -actor.visual_root.global_basis.z
		_start(State.DODGE, &"Dodge")
	elif _queued != &"dodge" and actor.weapon_equipped:
		var heavy: bool = _queued == &"attack_heavy"
		var cost: float = weapon.stamina_cost_heavy if heavy else weapon.stamina_cost_light
		if stamina < cost:
			return
		_spend(cost)
		var follow_up: bool = cancel and swing == Swing.CUT
		swing = Swing.HEAVY if heavy else (Swing.RETURN_CUT if follow_up else Swing.CUT)
		_direction = facing()
		_stride = STRIDE[swing]
		if is_instance_valid(target):
			_stride = clampf(actor.global_position.distance_to(target.global_position) - 1.35, 0.0, _stride)
		_start(State.ATTACK, CLIPS[swing])


func _update_swing(progress: float) -> void:
	var window: Vector2 = CONTACT[swing]
	if progress < window.x:
		if is_instance_valid(target):
			_direction = facing()
		return
	if progress > window.y:
		return
	var strength: float = 1.15 if swing == Swing.RETURN_CUT else 1.0
	var yaw: float = lerpf(-0.64, 0.64, swing_progress())
	if swing == Swing.RETURN_CUT:
		yaw = -yaw
	elif swing == Swing.HEAVY:
		strength = weapon.heavy_damage_multiplier
		yaw = 0.0
	arc.strike(weapon.reach_meters + 0.85, weapon.base_damage * strength, weapon.poise_damage * strength, 0.84, yaw)


func facing() -> Vector3:
	if is_instance_valid(target):
		var offset: Vector3 = target.global_position - actor.global_position
		offset.y = 0.0
		if not offset.is_zero_approx():
			return offset.normalized()
	return -actor.camera_rig.get_yaw_basis().z


func local_dodge_direction() -> Vector3:
	return actor.visual_root.global_basis.inverse() * _direction


func action_facing() -> Vector3:
	if state == State.DODGE and is_instance_valid(target):
		return facing()
	return _direction if state in [State.DODGE, State.ATTACK] else Vector3.ZERO


func motion() -> Vector3:
	var progress: float = phase()
	if state == State.DODGE:
		return _direction * 8.4 * sin(PI * clampf(progress * 1.25, 0.0, 1.0))
	if state == State.ATTACK and not is_in_hit_pause():
		# Derivative of smoothstep. Plant the lead foot as the blade reaches full extension.
		var end: float = CONTACT[swing].y
		var t: float = clampf((progress - 0.10) / (end - 0.10), 0.0, 1.0)
		return _direction * _stride * 6.0 * t * (1.0 - t) / (_duration * (end - 0.10))
	return Vector3.ZERO


func use_sprint(delta: float) -> bool:
	if _exhausted or state != State.FREE:
		return false
	_spend(12.0 * delta)
	_exhausted = stamina <= 0.0
	return true


func react(staggered: bool) -> void:
	if staggered:
		_start(State.STAGGER, &"Stagger")
	elif state == State.FREE:
		# A glancing hit can interrupt the guard pose, but only broken poise roots the feet.
		animator.flinch()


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
	_hit_pause = 0.0
	actor.hurtbox.invulnerable = false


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
