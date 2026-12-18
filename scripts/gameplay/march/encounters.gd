extends Node3D

const Direction := preload("res://scripts/gameplay/march/direction.gd")
const Lurker := preload("res://scripts/gameplay/night/lurker.gd")
const Properties := preload("res://scripts/gameplay/march/properties.gd")

var _beasts: Array[Lurker] = []
var _clouds: Array[MeshInstance3D] = []
var _flashes: Array[OmniLight3D] = []
var _cart: MeshInstance3D
var _wall: MeshInstance3D
var _clock: float
var _phase: float
var _quiet: bool


func build() -> void:
	var silhouette := ShaderMaterial.new()
	silhouette.shader = preload("res://scripts/gameplay/creed/wings.gdshader")
	silhouette.set_shader_parameter(&"warm", 0.57)
	for role in ["brute", "thorn", "grunt"]:
		var beast := Lurker.new(role)
		add_child(beast)
		_beasts.append(beast)
		for part: MeshInstance3D in beast.find_children("*", "MeshInstance3D", true, false):
			part.material_override = silhouette
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cart := Properties.new()
	cart.handcart()
	_cart = cart.build(self)
	var wall := Properties.new()
	wall.masonry()
	_wall = wall.build(self)
	for i in 2:
		var cloud := MeshInstance3D.new()
		var card := QuadMesh.new()
		card.size = Vector2(3.6, 3.6)
		cloud.mesh = card
		cloud.extra_cull_margin = 2.0
		cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var shader := ShaderMaterial.new()
		shader.shader = preload("res://scripts/gameplay/march/dust.gdshader")
		cloud.material_override = shader
		add_child(cloud)
		_clouds.append(cloud)
		var light := OmniLight3D.new()
		light.light_color = Color("#ffad51")
		light.omni_range = 4.37
		add_child(light)
		_flashes.append(light)


func play(cue: Direction, anchor: float) -> void:
	for beast in _beasts:
		beast.hide()
	for cloud in _clouds:
		cloud.hide()
	for flash in _flashes:
		flash.hide()
	_cart.hide()
	_wall.hide()
	_phase = cue.progress
	_quiet = cue.reduced_effects or cue.reduced_motion
	_clock = 0.0 if cue.reduced_motion else cue.time
	position.z = anchor
	match cue.exchange:
		0:
			if cue.dialogue == 0:
				var lift := 0.46 + 0.54 * smoothstep(0.18, 0.62, cue.phase)
				for i in 2:
					_smoke(i, Vector3(1.62 * (1 - 2 * i), 0.47, -9.7 - anchor), lift, 0.0, 3.46)
		1:
			_smoke(0, Vector3(-2.79, 0.81, -1.38), _phase, 0.0)
			_smoke(1, Vector3(2.67, 1.06, -1.92), _phase * 0.86, 0.0)
		2:
			_drop(0, Vector3(-3.56, 0, -4.75), 0.5, 1.46)
		4:
			_retreat(1, Vector3(3.87, 0, -7.1), 1.46)
		5:
			for i in 2:
				var age := fposmod(cue.beat, 2.0)
				var x := 0.43 if i else -0.43
				_smoke(i, Vector3(x, -0.36, cue.z - anchor - 0.34), age - i, 0.0)
		7:
			_cart.show()
			_cart.position = Vector3(-4.21, 0, -2.62)
			_cart.rotation.y = 0.64
			_drop(1, Vector3(-4.27, 0, -3.61), 0.28, 1.62)
		10:
			_fallen(0, Vector3(4.84, 0.39, -6.92))
		14:
			_retreat(2, Vector3(-4.94, 0.48, -5.5), 1.58)
		15, 22:
			_wall.show()
			_wall.position = Vector3(4.36, 0, -3.21)
			_wall.rotation.y = -0.49
			_drop(2 if cue.exchange == 15 else 0, Vector3(4.64, 0, -4.19), 0.49, 1.36)
		16:
			var p := smoothstep(0.01, 0.42, _phase) - smoothstep(0.55, 0.79, _phase)
			_move(1, Vector3(-5.52, 0, -9.66), 84, 2.48, 0.0, 1 - p)
			_beasts[1].scale.z = 0.11
			_beasts[1].scale.y *= maxf(p, 0.01)
			_smoke(0, Vector3(-5.5, 2.8, -9.27), (_phase - 0.48) * 2.01, 0.0)
		17:
			_drop(0, Vector3(4.53, 0, -4.24), 0.26, 1.57)
			_drop(1, Vector3(-4.86, 0.36, -5.63), 0.61, 1.29, 1)
		20:
			_drop(2, Vector3(4.31, 0, -6.49), 0.5, 1.39)
		25:
			_smoke(0, Vector3(-5.32, 1.81, -3.13), _phase * 0.88, 0.0)
		26:
			_retreat(1, Vector3(-6.09, 0, -8.12), 1.31)
			_retreat(0, Vector3(6.19, 0, -11.22), 1.45)
		28:
			_retreat(2, Vector3(5.09, 3.08, -9.86), 0.89)
		31:
			_retreat(1, Vector3(-4.35, 0.36, -5.11), 1.75)
			_smoke(0, Vector3(-4.94, 1.93, -4.92), (_phase - 0.39) * 1.67, 0.0)
		34:
			_wall.show()
			_wall.position = Vector3(-5.5, 0, -2.97)
			_wall.rotation.y = 0.49
			_fallen(2, Vector3(-5.39, 0.52, -4.1))
			_retreat(0, Vector3(5.6, 0, -8.6), 1.33)
		38:
			_retreat(1, Vector3(5.53, 0, -7.47), 1.46)


func _move(id: int, at: Vector3, yaw: float, size: float, speed: float, low: float) -> void:
	var beast := _beasts[id]
	beast.show()
	beast.transform = Transform3D.IDENTITY
	beast.creep(_clock, at, yaw, _phase * 8.0, speed, low, id, Vector3(0, 1.9, 0))
	beast.scale = Vector3.ONE * size


func _drop(id: int, at: Vector3, hit: float, size: float, lamp := 0) -> void:
	var side := signf(at.x)
	var lunge := 1.0 - smoothstep(hit - 0.32, hit, _phase)
	var fall := smoothstep(hit, hit + 0.256, _phase)
	if fall < 1.0:
		var point := at + Vector3(side * 1.94 * lunge, -1.05 * fall, -0.57 * lunge)
		_move(id, point, -37 * side, size, lunge, fall)
		_beasts[id].rotate_object_local(Vector3.FORWARD, side * fall * 1.39)
	var flash := at + Vector3(-side * 0.86, 1.86, 0.46)
	_smoke(lamp, flash, (_phase - hit + 0.036) * 3.14, 1.0)


func _retreat(id: int, at: Vector3, size: float) -> void:
	var run := smoothstep(0.14, 0.94, _phase)
	if run < 1.0:
		var side := signf(at.x)
		at += Vector3(side * 3.4, -1.36, -3.25) * run
		_move(id, at, side * (-19 + run * 147), size * (1.0 - 0.4 * run), run, run)


func _fallen(id: int, at: Vector3) -> void:
	_move(id, at, 42, 1.06, 0.0, 1.0)
	_beasts[id].rotate_object_local(Vector3.RIGHT, -1.53)


func _smoke(i: int, at: Vector3, age: float, brightness: float, size := 1.0) -> void:
	if age <= 0 or age >= 1:
		return
	var cloud := _clouds[i]
	var material := cloud.material_override as ShaderMaterial
	cloud.position = at
	cloud.show()
	material.set_shader_parameter(&"age", age)
	material.set_shader_parameter(&"spread", size)
	material.set_shader_parameter(&"brightness", 0.0 if _quiet else brightness)
	if _quiet or brightness == 0:
		return
	var flash := _flashes[i]
	flash.position = at
	flash.light_energy = 3.21 * (smoothstep(0, 0.12, age) - smoothstep(0.12, 0.49, age))
	flash.visible = flash.light_energy > 0.001
