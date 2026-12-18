extends Node3D

const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const Company := preload("res://scripts/gameplay/confrontation/company.gd")
const Camera := preload("res://scripts/gameplay/confrontation/camera.gd")
const Storm := preload("res://scripts/gameplay/confrontation/storm.gd")
const Shadows := preload("res://scripts/gameplay/confrontation/shadows.gd")
const Sheet := preload("res://scripts/gameplay/confrontation/cue_sheet.gd")
const PRESSURE := [
	0.0, 0.01, 0.02, 0.03, 0.05, 0.06, 0.08, 0.09, 0.11, 0.12,
	0.15, 0.18, 0.20, 0.23, 0.26, 0.29, 0.32, 0.35, 0.41, 0.48,
	0.58, 0.67, 0.75, 0.92, 1.0, 1.0, 0.92, 0.0, 0.0, 0.0
]

var company := Company.new()
var storm := Storm.new()
var shadows := Shadows.new()
var _lens: Camera
var _bounce := OmniLight3D.new()
var _rim := DirectionalLight3D.new()
var _pools: Array[SpotLight3D] = []


func build() -> void:
	add_child(company)
	company.build()
	company.bakery.camera.current = true
	_lens = Camera.new(company)
	add_child(storm)
	add_child(shadows)
	_bounce.position = Vector3(-0.12, 2.09, 1.33)
	_bounce.omni_range = 3.36
	add_child(_bounce)
	_rim.rotation_degrees = Vector3(-23, 135, 0)
	add_child(_rim)
	for actor in [company.slender, company.accuser]:
		var pool := SpotLight3D.new()
		add_child(pool)
		pool.position = actor.position + Vector3(0.32, 4.8, 0.78)
		pool.look_at(actor.position + Vector3.UP * 0.8)
		pool.spot_range = 6.4
		pool.spot_angle = 14
		pool.spot_attenuation = 0.44
		pool.light_color = Color("#dbe5ff")
		_pools.append(pool)
		var island := Kit.new()
		island.lathe(Vector3.ZERO, [Vector3(-0.16, 0.46, 0.49), Vector3(0, 0.79, 0.76)],
			10, Color("#575262"), Kit.STONE)
		island.build(storm, actor.position - Vector3.UP * 0.006)


func _lighting(q: int, p: float, strength: float, rupture: float) -> void:
	var stage := company.bakery
	var muted := q >= 27
	var cold := maxf(0.26 if muted else 0.0, strength)
	var blue := smoothstep(20.38, 20.66, q + p) if not muted else 0.12
	_bounce.light_color = Color("#ffdfbb").lerp(Color("#c1d6ff"), cold)
	_bounce.light_energy = (0.17 + 0.21 * cold) * (1.0 - rupture)
	stage.sun.light_color = Color("#ffd69c").lerp(Color("#b9c8e1"), cold)
	stage.sun.light_energy = lerpf(0.78, 0.49, cold)
	stage.fill.light_color = Color("#ffdfc7").lerp(Color("#abb7e0"), cold)
	stage.fill.light_energy = lerpf(0.39, 0.19, cold)
	var room := stage.camera.environment
	room.ambient_light_color = Color("#c8bfed").lerp(Color("#a3b6dc"), cold)
	room.ambient_light_energy = 0.34 - 0.16 * cold
	room.background_color = Color("#efa97f").lerp(Color("#141226"), smoothstep(0.39, 0.74, cold))
	_rim.light_color = Color("#ffbe76").lerp(Color("#b8daff"), blue)
	_rim.light_energy = 0.45 + 0.91 * strength
	for pool in _pools:
		pool.light_energy = 0.97 * strength + 1.24 * rupture


func show_cue(q: int, p: float, time: float, reduced_motion: bool, reduced_effects: bool) -> void:
	var pose := p
	var clock := time
	if reduced_motion and q >= 0 and q <= 28:
		pose = 0.3 if p < 0.5 else 0.74
		var start: float = Sheet.STARTS[q]
		var middle: float = Sheet.SECOND[q]
		var end: float = Sheet.STARTS[q + 1] if q < 28 else Sheet.VOCAL_END
		clock = lerpf(start, middle, 0.6) if p < 0.5 else lerpf(middle, end, 0.48)
	company.act(q, pose, clock)
	var phase := q + p
	var strength := 0.0
	if q >= 0 and q <= 28:
		strength = lerpf(PRESSURE[q], PRESSURE[q + 1], p)
	var rupture := smoothstep(22.5, 22.82, phase) - smoothstep(26.54, 26.87, phase)
	var angle := 0.0
	if rupture > 0:
		angle = 0.22 * rupture if reduced_motion else Storm.sweep(time)
	company.ordinary(rupture <= 0)
	_lighting(q, p, strength, rupture)
	shadows.frame(company.slender, q, pose, clock)
	_lens.frame(q, p, time, angle, strength, rupture, reduced_motion, reduced_effects)
	storm.frame(company.bakery.camera, q, p, angle, rupture)
