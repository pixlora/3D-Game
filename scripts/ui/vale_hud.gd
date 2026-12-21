class_name ValeHUD
extends Control

const IVORY: Color = Color("fff2d4")
const INK: Color = Color("081412e5")
const GOLD: Color = Color("e7c382")
var _player: PlayerController
var _vale: VerdantValeLevel
var _last_enemy: ValeEnemy
var _hit_time: float
var _hint_time: float
var _combat_tip: bool
var _wound: float
var _last_sig: Array = []


func bind_world(player: PlayerController, vale: VerdantValeLevel) -> void:
	_player = player
	_vale = vale
	_last_enemy = null
	_hint_time = 7.0
	_combat_tip = false
	_wound = 0.0
	_last_sig = []
	if not player.combat.arc.landed.is_connected(_landed):
		player.combat.arc.landed.connect(_landed)
		player.hurtbox.damaged.connect(_wounded)


func _landed(victim: Hurtbox) -> void:
	_last_enemy = victim.get_parent() as ValeEnemy
	_hit_time = 3.0


func _wounded(_staggered: bool) -> void:
	_wound = 0.32


func _process(delta: float) -> void:
	_hit_time = maxf(_hit_time - delta, 0.0)
	_hint_time = maxf(_hint_time - delta, 0.0)
	if not _combat_tip and is_instance_valid(_player) and _player.global_position.z < 66.0:
		_combat_tip = true
		_hint_time = 8.0
	_wound = maxf(_wound - delta, 0.0)
	var sig: Array = _build_signature()
	if sig != _last_sig:
		_last_sig = sig
		queue_redraw()


func _build_signature() -> Array:
	if not is_instance_valid(_player):
		return []
	var combat: PlayerCombat = _player.combat
	var enemy: ValeEnemy = combat.target if is_instance_valid(combat.target) else (_last_enemy if _hit_time > 0.0 else null)
	var enemy_key: int = enemy.get_instance_id() if is_instance_valid(enemy) and enemy.active else 0
	var enemy_hp: int = roundi(enemy.hurtbox.health) if enemy_key != 0 else 0
	var enemy_pos: Vector2i = Vector2i.ZERO
	if enemy_key != 0 and _player.camera_rig and _player.camera_rig.camera:
		var pt: Vector3 = enemy.global_position + Vector3.UP * (1.65 if enemy.stats.elite else 1.2)
		if not _player.camera_rig.camera.is_position_behind(pt):
			var sp: Vector2 = _player.camera_rig.camera.unproject_position(pt)
			enemy_pos = Vector2i(roundi(sp.x), roundi(sp.y))
	var boss_active: bool = is_instance_valid(_vale) and _vale.is_boss_encounter_active()
	var boss_hp: int = roundi(_vale.guardian.hurtbox.health) if (is_instance_valid(_vale) and is_instance_valid(_vale.guardian)) else 0
	var yaw_q: int = roundi(_player.camera_rig._yaw * 100.0) if _player.camera_rig else 0
	return [
		roundi(_player.hurtbox.health),
		roundi(combat.stamina),
		combat.flask_charges,
		roundi(combat.heal_cooldown * 10.0),
		_hint_time > 0.0,
		_combat_tip,
		roundi(_wound * 100.0),
		enemy_key,
		enemy_hp,
		enemy_pos,
		boss_active,
		boss_hp,
		roundi(_player.global_position.x * 2.0),
		roundi(_player.global_position.z * 2.0),
		yaw_q,
		roundi(size.x),
		roundi(size.y),
	]


func _bar(origin: Vector2, width: float, height: float, ratio: float, tint: Color) -> void:
	var rect: Rect2 = Rect2(origin, Vector2(width, height))
	draw_rect(rect.grow(4), INK)
	draw_rect(rect.grow(3), Color(GOLD, 0.72), false, 1.3)
	rect.size.x *= clampf(ratio, 0.0, 1.0)
	draw_rect(rect, tint)
	rect.size.y *= 0.32
	draw_rect(rect, Color(1, 0.89, 0.73, 0.23))


func _caption(pos: Vector2, line: String, points: int = 22, tint: Color = IVORY) -> void:
	var font: Font = ThemeDB.fallback_font
	var left: Vector2 = pos - Vector2(font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, points).x * 0.5, 0)
	draw_string_outline(font, left, line, HORIZONTAL_ALIGNMENT_LEFT, -1, points, 7, INK)
	draw_string(font, left, line, HORIZONTAL_ALIGNMENT_LEFT, -1, points, tint)


func _draw() -> void:
	if not is_instance_valid(_player):
		return
	if _wound > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.65, 0, 0, _wound * 0.48))
	var hp: Hurtbox = _player.hurtbox
	var combat: PlayerCombat = _player.combat
	var center: float = size.x * 0.5
	draw_circle(Vector2(86, 86), 35, INK)
	draw_arc(Vector2(86, 86), 33, 0, TAU, 48, GOLD, 2, true)
	MenuArt.diamond(self, Vector2(86, 86), 22)
	_bar(Vector2(128, 66), 354, 18, hp.health / hp.max_health, Color("ad3930"))
	_bar(Vector2(128, 97), 292, 10, combat.stamina / combat.max_stamina, Color("68ac80"))
	_caption(Vector2(535, 84), "%d / %d" % [hp.health, hp.max_health], 18)
	var flask: String = "R   Ramuan  × %d" % combat.flask_charges
	if combat.heal_cooldown > 0.0:
		flask += "   %.1f s" % combat.heal_cooldown
	_caption(Vector2(203, 151), flask, 19, GOLD)
	if _hint_time > 0.0 and _combat_tip:
		_caption(Vector2(center, size.y - 64), "Klik kiri   Kombo        /        Klik kanan   Serangan berat        /        Klik tengah   Kunci target")
	elif _hint_time > 0.0:
		_caption(Vector2(center, size.y - 64), "W A S D   Bergerak      ·      Shift   Lari      ·      Q   Hindar      ·      Esc   Jeda")
	var enemy: ValeEnemy = combat.target if is_instance_valid(combat.target) else (_last_enemy if _hit_time > 0 else null)
	if is_instance_valid(enemy) and enemy.active:
		var cam: Camera3D = _player.camera_rig.camera
		var point: Vector3 = enemy.global_position + Vector3.UP * (1.65 if enemy.stats.elite else 1.2)
		if not cam.is_position_behind(point):
			var spot: Vector2 = cam.unproject_position(point)
			if enemy == combat.target:
				draw_circle(spot, 11, INK)
				MenuArt.diamond(self, spot, 13)
			if not enemy.stats.boss:
				var head: Vector2 = cam.unproject_position(point + Vector3.UP * 1.07)
				_bar(head - Vector2(76, 0), 152, 9, enemy.hurtbox.health / enemy.stats.health, Color("d34c35"))
	if not is_instance_valid(_vale):
		return
	if _vale.is_boss_encounter_active():
		var boss: ValeEnemy = _vale.guardian
		_caption(Vector2(center, 91), boss.stats.title, 29)
		_bar(Vector2(center - 344, 110), 688, 16, boss.hurtbox.health / boss.stats.health, Color("b73b28"))
	else:
		var goal: String = "Kalahkan Bramble Warden"
		if _vale.guardian.hurtbox.health <= 0.0:
			goal = "Lewati gerbang utara"
		elif _player.global_position.z > -10.0:
			goal = "Seberangi jembatan batu"
		_caption(Vector2(size.x - 234, 77), "V E R D A N T   V A L E", 18, GOLD)
		_caption(Vector2(size.x - 234, 111), goal, 23)
		_bearing(_vale.next_landmark(_player.global_position))


func _bearing(landmark: Vector3) -> void:
	var offset: Vector3 = _player.camera_rig.get_yaw_basis().inverse() * (landmark - _player.global_position)
	var heading: float = atan2(offset.x, -offset.z)
	var center: Vector2 = Vector2(size.x * 0.5, 76)
	var marker: Vector2 = center + Vector2(clampf(heading / 1.25, -1.0, 1.0) * 188.0, 0)
	draw_line(center - Vector2(190, 0), center + Vector2(190, 0), INK, 4)
	draw_line(center - Vector2(190, 0), center + Vector2(190, 0), GOLD, 1)
	draw_line(center - Vector2(0, 13), center + Vector2(0, 6), IVORY, 2)
	draw_circle(marker, 15, INK)
	MenuArt.diamond(self, marker, 11)
	_caption(marker + Vector2(0, 40), "%d m" % roundi(Vector2(offset.x, offset.z).length()), 18)
