extends Node3D
## Cache the original mono PCM cues once. Leave mixing and attenuation to Godot.
signal cue_requested(stream: AudioStream, source: Vector3)

const RATE: int = 22050
const BIRDS: Array[Vector3] = [
	Vector3(-6, 10, 93), Vector3(8, 11, 85), Vector3(-5, 9, 60),
	Vector3(14, 9, 42), Vector3(-2, 8, 36), Vector3(28, 9, 17),
	Vector3(11, 8, -16), Vector3(-6, 9, -27), Vector3(17, 10, -48),
	Vector3(-10, 9, -55), Vector3(-43, 9, -59), Vector3(-62, 9, -63)
]
static var _steps: Array[AudioStreamWAV] = []
static var _calls: Array[AudioStreamWAV] = []
static var _growl: AudioStreamWAV
var _hero: PlayerController
var _stride: float = 0.0
var _grounded: bool = true
var _next_call: float = 1.1
var _last_perch: int = -1
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	name = "ValeSoundscape"
	_rng.randomize()
	if _steps.is_empty():
		for i: int in 4:
			_steps.append(_synthesize(i))
		_growl = _synthesize(4)
		for i: int in range(5, 8):
			_calls.append(_synthesize(i))
	for node: Node in get_parent().find_children("*", "CharacterBody3D", true, false):
		var enemy: ValeEnemy = node as ValeEnemy
		if enemy:
			enemy.footfall.connect(_enemy_step.bind(enemy))
			enemy.alerted.connect(_alert.bind(enemy))
	if AudioServer.get_driver_name() == "Dummy":
		return
	var river: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	river.bus = &"Ambience"
	river.stream = preload("res://assets/audio/vale_cascade.wav")
	river.position = Vector3(20.5, -3.0, 1)
	river.volume_db = -10.0
	river.pitch_scale = 0.78
	river.unit_size = 9.0
	river.max_distance = 32.0
	add_child(river)
	river.play()


func _physics_process(delta: float) -> void:
	if not is_instance_valid(_hero):
		var camera: Camera3D = get_viewport().get_camera_3d()
		var ancestor: Node = camera
		while ancestor and not ancestor is PlayerController:
			ancestor = ancestor.get_parent()
		_hero = ancestor as PlayerController
		if not _hero:
			return
	_next_call -= delta
	if _next_call <= 0.0:
		_birdsong()
	var speed: float = _hero.get_horizontal_speed()
	var grounded: bool = _hero.is_on_floor()
	if grounded and not _grounded:
		_step(_hero.global_position, 0.8, -4.0)
		_stride = 0.0
	elif grounded and speed > 0.35 and _hero.combat.state == PlayerCombat.State.FREE:
		_stride += speed * delta / (0.48 + speed * 0.164)
		if _stride >= 1.0:
			_stride -= 1.0
			_step(_hero.global_position, 1.0, clampf(-10.0 + speed, -9.0, -4.0))
	else:
		_stride = 0.52
	_grounded = grounded


func _birdsong() -> void:
	_next_call = _rng.randf_range(3.2, 7.6)
	var nearby: Array[int] = []
	for i: int in BIRDS.size():
		if i != _last_perch and BIRDS[i].distance_to(_hero.global_position) < 33.0:
			nearby.append(i)
	if nearby.is_empty():
		_last_perch = -1
		return
	_last_perch = nearby[_rng.randi_range(0, nearby.size() - 1)]
	_play(BIRDS[_last_perch], _calls[_rng.randi_range(0, 2)], 1.0, -12.0, true)


func _enemy_step(enemy: ValeEnemy) -> void:
	if is_instance_valid(_hero) and enemy.global_position.distance_to(_hero.global_position) < 23.0:
		_step(enemy.global_position, 0.67 if enemy.stats.elite else 0.93, -5.0)


func _alert(enemy: ValeEnemy) -> void:
	_play(enemy.global_position + Vector3.UP, _growl, 0.69 if enemy.stats.elite else 1.03, -6.0)


func _step(at: Vector3, pitch: float, volume: float) -> void:
	var stone: bool = absf(at.z) < 10.0 or at.z < -72.0 or (at.z < -31.0 and absf(at.x) < 12.0)
	var index: int = (2 if stone else 0) + _rng.randi_range(0, 1)
	_play(at, _steps[index], pitch, volume, false)


func _play(at: Vector3, stream: AudioStream, pitch: float, volume: float, ambient: bool = false) -> void:
	cue_requested.emit(stream, at)
	if AudioServer.get_driver_name() == "Dummy":
		return
	var voice: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
	voice.bus = &"Ambience" if ambient else &"SFX"
	voice.stream = stream
	voice.pitch_scale = pitch * _rng.randf_range(0.91, 1.09)
	voice.volume_db = volume
	voice.max_distance = 45.0 if ambient else 25.0
	voice.unit_size = 12.0 if ambient else 5.0
	voice.finished.connect(voice.queue_free)
	add_child(voice)
	voice.global_position = at
	voice.play()


func _synthesize(kind: int) -> AudioStreamWAV:
	var length: int = int(RATE * (0.32 if kind < 4 else 1.26))
	var data: PackedByteArray = PackedByteArray()
	data.resize(length * 2)
	var phase: float = 0.0
	var low: float = 0.0
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 3621 + kind
	for i: int in length:
		var t: float = float(i) / RATE
		var noise: float = rng.randf_range(-1.0, 1.0)
		low = lerpf(low, noise, 0.15)
		var sample: float
		if kind < 4:
			var hard: bool = kind >= 2
			var heel: float = exp(-t * (35.0 if hard else 24.0))
			var toe: float = maxf(t - 0.064, 0.0)
			var grit: float = smoothstep(0.0, 0.014, toe) * exp(-toe * 23.0)
			phase += TAU * (77.0 + 110.0 * exp(-t * 36.0)) / RATE
			sample = (0.38 * sin(phase) + low * 0.66) * heel
			sample += (0.43 * low + 0.14 * noise) * grit
			if hard:
				sample += (0.24 * sin(t * 16700.0) + noise * 0.29) * exp(-t * 65.0)
			else:
				sample += noise * pow(absf(sin(t * 149.0 + 0.4 * noise)), 8.0) * 0.24 * (heel + grit)
		elif kind == 4:
			var f: float = 85.0 + 52.0 * sin(t * 4.6) + 6.0 * sin(t * 71.0)
			phase += TAU * (f + low * 85.0) / RATE
			var throat: float = sin(phase) + 0.64 * sin(phase * 2.03) + 0.32 * sin(phase * 4.0)
			sample = (0.25 * throat + low * 0.45) * smoothstep(0.0, 0.11, t) * (1.0 - smoothstep(0.26, 0.94, t))
		else:
			var period: float = [0.28, 0.19, 0.38][kind - 5]
			var note: int = int(t / period)
			var u: float = fmod(t, period) / period
			var base: float = [1860.0, 2650.0, 1340.0][kind - 5]
			var contour: float = sin(u * 4.5 + 1.3 * note) * 0.17 + sin(28.0 * u) * 0.021
			phase += TAU * base * (1.0 + contour - 0.035 * note) / RATE
			var envelope: float = smoothstep(0.0, 0.12, u) * (1.0 - smoothstep(0.23, 0.69, u))
			sample = (0.31 * sin(phase) + 0.036 * sin(2.0 * phase)) * envelope * (1.0 - smoothstep(0.4, 1.18, t))
		sample *= smoothstep(0.0, 0.003, t) * smoothstep(0.0, 100.0, length - i)
		data.encode_s16(i * 2, int(clampf(sample, -0.98, 0.98) * 32767.0))
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = data
	return stream
