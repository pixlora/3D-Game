class_name WeaponData
extends Resource

enum WeaponCategory {
	GREATSWORD,
	LONGSWORD,
	DUAL_BLADES,
	STAFF,
}

@export var weapon_id: StringName = &""
@export var display_name: String = ""
@export var category: WeaponCategory = WeaponCategory.LONGSWORD
@export_range(1.0, 500.0, 1.0) var base_damage: float = 25.0
@export_range(1.0, 4.0, 0.05) var heavy_damage_multiplier: float = 1.65
@export_range(1.0, 200.0, 1.0) var poise_damage: float = 22.0
@export_range(1.0, 80.0, 1.0) var stamina_cost_light: float = 14.0
@export_range(1.0, 120.0, 1.0) var stamina_cost_heavy: float = 28.0
@export_range(0.5, 4.0, 0.05) var reach_meters: float = 1.2
@export var weapon_scene: PackedScene
