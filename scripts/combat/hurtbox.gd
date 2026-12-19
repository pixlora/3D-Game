class_name Hurtbox
extends Area3D

signal damaged(staggered: bool)
signal died

@export var max_health: float = 180.0
@export var max_poise: float = 50.0
var health: float
var invulnerable: bool = false
var _poise: float
var _reset_time: float = 0.0


func _ready() -> void:
	health = max_health
	_poise = max_poise


func reset_poise() -> void:
	_poise = max_poise
	_reset_time = 0.0


func _physics_process(delta: float) -> void:
	if _reset_time > 0.0:
		_reset_time -= delta
		if _reset_time <= 0.0:
			_poise = max_poise


func receive_hit(damage: float, impact: float) -> bool:
	if invulnerable or health <= 0.0:
		return false
	health = maxf(0.0, health - damage)
	_poise -= impact
	_reset_time = 2.0
	if health <= 0.0:
		died.emit()
	else:
		damaged.emit(_poise <= 0.0)
		if _poise <= 0.0:
			_poise = max_poise
	return true
