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

var guardian: ValeEnemy
var _north_seal: BossFogGate
var _boss_trigger_area: Area3D
var _boss_fog_gate: BossFogGate
var _river_hazard_area: Area3D
var _exit_braziers_root: Node3D
var _boss_started: bool = false
var _boss_defeated: bool = false


func _ready() -> void:
	if AudioServer.get_driver_name() != "Dummy":
		add_child(preload("res://scripts/levels/vale_soundscape.gd").new())
		($Canopy as AudioStreamPlayer).play()
		($Cascade as AudioStreamPlayer3D).play()
	if boss_arena_root and is_instance_valid(boss_arena_root):
		guardian = boss_arena_root.get_node("BossStandIn_BrambleWarden") as ValeEnemy
		_north_seal = boss_arena_root.get_node("NorthSeal") as BossFogGate
		_north_seal.set_sealed(true)
		guardian.hurtbox.died.connect(complete_boss_encounter)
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
	if _north_seal:
		_north_seal.set_sealed(false)
	_set_exit_braziers_active(true)
	boss_encounter_cleared.emit()


func is_boss_encounter_active() -> bool:
	return _boss_started and not _boss_defeated


func next_landmark(player_position: Vector3) -> Vector3:
	if _boss_defeated:
		return region_exit_trigger.global_position
	# Keep the bearing on the near bank until the player is aligned with the bridge.
	if player_position.z > 77.0:
		return (gates_root.get_node("Zone01_EntranceGate/EntranceGateArch") as Node3D).global_position
	if player_position.z > 10.0 or (player_position.z > 0.0 and absf(player_position.x - safe_bridgehead_pos.x) > 2.0):
		return safe_bridgehead_pos
	if player_position.z > -10.0:
		return Vector3(safe_bridgehead_pos.x, 0.0, -12.0)
	if player_position.z > -25.0:
		return Vector3(7.0, 1.0, -28.0)
	return _boss_trigger_area.global_position


func get_boss_fog_gate() -> BossFogGate:
	return _boss_fog_gate


func _on_boss_trigger_body_entered(body: Node3D) -> void:
	if _boss_started or _boss_defeated:
		return
	if body is PlayerController:
		_boss_started = true
		if _boss_fog_gate and is_instance_valid(_boss_fog_gate):
			_boss_fog_gate.set_sealed(true)
		guardian.engage(body as PlayerController)
		boss_encounter_started.emit()


func _on_region_exit_body_entered(body: Node3D) -> void:
	if body is PlayerController and _boss_defeated:
		region_transition_requested.emit(target_exit_region)


func _on_river_hazard_body_entered(body: Node3D) -> void:
	if body is PlayerController:
		var player: PlayerController = body as PlayerController
		player.align_to_spawn_transform(Transform3D(Basis.IDENTITY, safe_bridgehead_pos))


func _set_exit_braziers_active(enabled: bool) -> void:
	if not _exit_braziers_root or not is_instance_valid(_exit_braziers_root):
		return
	for node: Node in _exit_braziers_root.find_children("TorchFire", "", true, false):
		if node is Node3D:
			(node as Node3D).visible = enabled
