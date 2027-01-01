extends SceneTree
## Rebuild the trail planting offline, with the authored collisions as exclusions.
const PATH := "res://scenes/maps/verdant_vale/vegetation/TrailGrove.scn"
const TREES: Array[PackedScene] = [
	preload("res://assets/environment/verdant_vale/AncientTreeA.tscn"),
	preload("res://assets/environment/verdant_vale/AncientTreeB.tscn"),
	preload("res://assets/environment/verdant_vale/SmallTreeC.tscn")
]
const COVER: Array[PackedScene] = [
	preload("res://assets/environment/verdant_vale/FernClumpA.tscn"),
	preload("res://assets/environment/verdant_vale/BushForestA.tscn"),
	preload("res://assets/environment/verdant_vale/GrassClumpB.tscn")
]
const GROVES: Array[Vector2] = [
	Vector2(-5,102), Vector2(-6,90), Vector2(8,85), Vector2(-9,73), Vector2(6,69),
	Vector2(-5,60), Vector2(10,56), Vector2(-6,45), Vector2(14,42), Vector2(-2,36),
	Vector2(21,31), Vector2(6,23), Vector2(28,17), Vector2(12,13),
	Vector2(29,-14), Vector2(11,-16), Vector2(20,-28), Vector2(-6,-27),
	Vector2(-11,-38), Vector2(17,-48), Vector2(-10,-55), Vector2(10,-63),
	Vector2(-9,-68), Vector2(-29,-34), Vector2(-43,-59), Vector2(-53,-30),
	Vector2(-62,-63), Vector2(-75,-38)
]
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var grove: Node3D = Node3D.new()
var space: PhysicsDirectSpaceState3D
var batches: Dictionary[String, Array] = {}
var count: int = 0


func _initialize() -> void:
	_bake.call_deferred()


func _ground(p: Vector2) -> Vector3:
	var origin: Vector3 = Vector3(p.x, 19, p.y)
	var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(origin, origin + Vector3.DOWN * 30.0, 1))
	if hit.is_empty() or not String((hit.collider as Node).name).begins_with("VV_Terrain_") or hit.normal.y < 0.68:
		return Vector3.INF
	return hit.position


func _bake() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Bake with a rendering device so Godot retains MultiMesh transforms.")
		quit(1)
		return
	rng.seed = 47212
	var world: Node3D = Node3D.new()
	root.add_child(world)
	for scene: String in ["terrain/VerdantTerrain", "architecture/PilgrimRoad", "architecture/AncientGate",
			"architecture/AncientRuins", "vegetation/ForestVegetation", "props/ForestProps"]:
		var layer: Node = (load("res://scenes/maps/verdant_vale/" + scene + ".tscn") as PackedScene).instantiate()
		var previous: Node = layer.get_node_or_null("TrailGrove")
		if previous:
			previous.free()
		world.add_child(layer)
	await physics_frame
	await physics_frame
	space = world.get_world_3d().direct_space_state
	grove.name = "TrailGrove"
	for i: int in GROVES.size():
		var p: Vector2 = GROVES[i]
		var ground: Vector3 = _ground(p)
		if ground.is_finite():
			var tree: Node3D = TREES[i % 3].instantiate() as Node3D
			tree.name = "WaysideOak%d" % i
			tree.position = ground - Vector3.UP * 0.18
			tree.rotation.y = rng.randf_range(0, TAU)
			tree.scale = Vector3.ONE * rng.randf_range(0.98, 1.34)
			grove.add_child(tree)
			tree.owner = grove
		for cluster: int in 8:
			_patch(p + Vector2.from_angle(rng.randf_range(0, TAU)) * rng.randf_range(1.2, 5.4))
	for z: int in range(105, -70, -2):
		if absi(z) < 11:
			continue
		for side: int in [-1, 1]:
			_patch(Vector2(_trail(z) + side * rng.randf_range(2.6, 5.0), z))
	for key: String in batches:
		_batch(key, batches[key])
	var packed: PackedScene = PackedScene.new()
	var result: Error = packed.pack(grove)
	if result == OK:
		result = ResourceSaver.save(packed, PATH, ResourceSaver.FLAG_COMPRESS)
	print("Trail grove ", grove.get_child_count() - batches.size(), " trees, ", count, " plants, ", batches.size(), " batches, ", error_string(result))
	grove.free()
	quit(result)


func _trail(z: float) -> float:
	if z < -10.0:
		return 22.0 * smoothstep(-33.0, -11.0, z)
	return 11.0 * (1.0 - smoothstep(13.0, 31.0, z)) + 11.0 * (1.0 - smoothstep(32.0, 68.0, z))


func _patch(center: Vector2) -> void:
	for i: int in 24:
		var p: Vector2 = center + Vector2.from_angle(rng.randf_range(0, TAU)) * rng.randf_range(0.1, 2.3)
		var kind: int = 1 if i < 2 else (0 if i < 7 else 2)
		var dist: float = absf(p.x - _trail(p.y))
		if dist < [2.15, 3.6, 1.62][kind] or absf(p.y) < 9.0:
			continue
		var ground: Vector3 = _ground(p)
		if not ground.is_finite():
			continue
		var size: float = rng.randf_range(0.42, 0.93) if kind != 2 else rng.randf_range(0.57, 1.14)
		var basis: Basis = Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3.ONE * size)
		var key: String = "%d_%d_%d" % [kind, floori((p.x + 14) / 30), floori(p.y / 23)]
		if not batches.has(key):
			batches[key] = []
		batches[key].append(Transform3D(basis, ground - Vector3.UP * 0.044))
		count += 1


func _batch(key: String, transforms: Array) -> void:
	var kind: int = int(key.left(1))
	var source: Node = COVER[kind].instantiate()
	var model: MeshInstance3D = source.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var group: MultiMeshInstance3D = MultiMeshInstance3D.new()
	group.name = "UndergrowthMM_" + key
	group.multimesh = MultiMesh.new()
	group.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	group.multimesh.mesh = model.mesh
	group.material_override = model.get_active_material(0)
	group.multimesh.instance_count = transforms.size()
	# Interleave clusters so lower density presets still cover the whole cell.
	for i: int in transforms.size():
		var j: int = rng.randi_range(i, transforms.size() - 1)
		group.multimesh.set_instance_transform(i, transforms[j])
		transforms[j] = transforms[i]
	group.visibility_range_end = 54.0 if kind == 1 else 36.0
	group.visibility_range_end_margin = 7.0
	group.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	if kind != 1:
		group.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	grove.add_child(group)
	group.owner = grove
	source.free()
