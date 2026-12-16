class_name VerdantValeLevel
extends BaseLevel

signal boss_encounter_started
signal boss_encounter_cleared
signal region_transition_requested(target_region: StringName)

@export var terrain_root: Node3D
@export var gates_root: Node3D
@export var boss_arena_root: Node3D
@export var region_exit_trigger: Area3D
@export var target_exit_region: StringName = &"elarion_kingdom"
@export var safe_bridgehead_pos: Vector3 = Vector3(22.0, 0.6, 11.0)

var _boss_trigger_area: Area3D
var _boss_fog_gate: BossFogGate
var _river_hazard_area: Area3D
var _exit_braziers_root: Node3D
var _boss_started: bool = false
var _boss_defeated: bool = false


func _ready() -> void:
	if boss_arena_root and is_instance_valid(boss_arena_root):
		_boss_trigger_area = boss_arena_root.get_node_or_null("BossTriggerArea") as Area3D
		_boss_fog_gate = boss_arena_root.get_node_or_null("BossFogGate") as BossFogGate
	if terrain_root and is_instance_valid(terrain_root):
		_river_hazard_area = terrain_root.get_node_or_null("RiverHazardArea") as Area3D
	if gates_root and is_instance_valid(gates_root):
		_exit_braziers_root = gates_root.get_node_or_null("Zone07_ExitGate/ExitBraziers") as Node3D

	if _boss_trigger_area and is_instance_valid(_boss_trigger_area):
		_boss_trigger_area.body_entered.connect(_on_boss_trigger_body_entered)
	if region_exit_trigger and is_instance_valid(region_exit_trigger):
		region_exit_trigger.body_entered.connect(_on_region_exit_body_entered)
	if _river_hazard_area and is_instance_valid(_river_hazard_area):
		_river_hazard_area.body_entered.connect(_on_river_hazard_body_entered)
	_set_exit_braziers_active(false)


func complete_boss_encounter() -> void:
	if _boss_defeated:
		return
	_boss_defeated = true
	if _boss_fog_gate and is_instance_valid(_boss_fog_gate):
		_boss_fog_gate.set_sealed(false)
	_set_exit_braziers_active(true)
	boss_encounter_cleared.emit()


func is_boss_encounter_active() -> bool:
	return _boss_started and not _boss_defeated


func get_boss_fog_gate() -> BossFogGate:
	return _boss_fog_gate


func _on_boss_trigger_body_entered(body: Node3D) -> void:
	if _boss_started or _boss_defeated:
		return
	if body is PlayerController:
		_boss_started = true
		if _boss_fog_gate and is_instance_valid(_boss_fog_gate):
			_boss_fog_gate.set_sealed(true)
		boss_encounter_started.emit()


func _on_region_exit_body_entered(body: Node3D) -> void:
	if body is PlayerController:
		region_transition_requested.emit(target_exit_region)


func _on_river_hazard_body_entered(body: Node3D) -> void:
	if body is PlayerController:
		var player := body as PlayerController
		player.global_position = safe_bridgehead_pos
		player.velocity = Vector3.ZERO


func _set_exit_braziers_active(enabled: bool) -> void:
	if not _exit_braziers_root or not is_instance_valid(_exit_braziers_root):
		return
	for node: Node in _exit_braziers_root.find_children("TorchFire", "", true, false):
		if node is Node3D:
			(node as Node3D).visible = enabled
