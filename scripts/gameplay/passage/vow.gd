extends Node3D

const Alley := preload("res://scripts/gameplay/passage/alley.gd")
const Baker := preload("res://scripts/gameplay/passage/baker.gd")
const Blaze := preload("res://scripts/gameplay/passage/blaze.gd")
const Lens := preload("res://scripts/gameplay/passage/lens.gd")
const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const Relics := preload("res://scripts/gameplay/passage/relics.gd")
const Tendrils := preload("res://scripts/gameplay/passage/tendrils.gd")

var arms := Tendrils.new()
var _fire := Blaze.new()
var _dawn := Node3D.new()
var _rays := Node3D.new()
var _rim := OmniLight3D.new()
var _fill := OmniLight3D.new()
var _loaves: Array[MeshInstance3D] = []
var _pages: Array[MeshInstance3D] = []
var _camera: Camera3D
var _alley: Alley


func _ready() -> void:
	_alley = get_parent()
	add_child(arms)
	_fire.position.z = -2.8
	_fire.light_scale = 0.79
	add_child(_fire)
	_rim.position = Vector3(0.8, 2.6, -0.58)
	_rim.omni_range = 6.3
	add_child(_rim)
	_fill.light_color = Color("#ffda9b")
	_fill.omni_range = 5.2
	_fill.position = Vector3(-0.69, 3.25, 3.29)
	add_child(_fill)
	_sun()
	for i in 8:
		_pages.append(Relics.page(self, i))
		_loaves.append(Relics.bread(self))
	hide()


func _sun() -> void:
	add_child(_dawn)
	_dawn.add_child(_rays)
	var sun := Kit.new()
	var rays := Kit.new()
	var pearl := Color("#ffffdc")
	for i in 64:
		var a := Vector3.RIGHT.rotated(Vector3.BACK, TAU * i / 64.0)
		var b := Vector3.RIGHT.rotated(Vector3.BACK, TAU * (i + 1) / 64.0)
		sun.triangle(Vector3.ZERO, a * 1.16, b * 1.16, pearl, Kit.GLOW)
		for r in [1.29, 1.48]:
			sun.quad(a * r, a * (r + 0.034), b * (r + 0.034), b * r, Color("#ffd887"), Kit.GLOW)
		var length := 4.5 if i % 4 == 0 else 2.17 + 0.59 * sin(i * 3.63)
		var base := a * 1.62
		var edge := a.cross(Vector3.BACK) * (0.05 if i % 2 else 0.031)
		rays.triangle(base - edge, base + edge, a * length, Color("#ffca6c"), Kit.GLOW)
	sun.build(_dawn).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rays.build(_rays).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func still(seconds: float) -> float:
	if seconds < 250.22:
		return 247.2
	if seconds < 256.69:
		return 253.7
	if seconds < 263.08:
		return 259.9
	if seconds < 269.06:
		return 265.6
	return 270.8 if seconds < 274.6 else 276.4


func clear() -> void:
	if visible:
		hide()
		_alley.light(0, 0, 0)


func frame(camera: Camera3D, lens: Lens, singer: Baker, t: float) -> void:
	_camera = camera
	show()
	var dark := smoothstep(244.01, 249.8, t) - smoothstep(256.69, 266.3, t)
	var heat := smoothstep(248, 253.8, t) - smoothstep(261.7, 267.2, t)
	var light := smoothstep(256.69, 265.5, t) - smoothstep(269.8, 274.6, t)
	var wings := smoothstep(251.1, 264.8, t) - smoothstep(269.1, 274.3, t)
	var unfurl := smoothstep(249.9, 253.9, t) - smoothstep(265.5, 269.06, t)
	var pulse := sin((t - 250.22) * 2.94) * 0.5 + 0.5
	_alley.light(dark, light, wings * (1.19 + 0.039 * pulse))
	_alley.sway((2.5 * wings + heat) * sin(t * 3.0))
	_fire.burn(t, heat * (0.81 + 0.18 * pulse))
	_rim.light_color = Color("#7697ff").lerp(Color("#ffb745"), light)
	_rim.light_energy = (1.9 + pulse * 0.6) * dark + light * 2.2
	_fill.light_energy = (1.5 + pulse * 0.38) * unfurl
	_dawn.visible = light > 0.001
	_dawn.position = Vector3(-6.66 + 3.3 * smoothstep(263.8, 267.2, t), 1.34 + light * 4.5, -7.34)
	_dawn.scale = Vector3.ONE * maxf(light * 1.37, 0.01)
	_rays.rotation.z = t * 0.18
	_choreography(t, singer, unfurl, wings)
	_crane(t)
	var source := _alley.bakery.to_global(Vector3(0.49, 2.45, 0))
	if light > 0.21:
		source = _dawn.position
	elif heat > 0.1:
		source = Vector3(-1.3 + pulse * 0.39, 0.8, -2.8)
	lens.expose(camera, t, 0.63 * dark + 0.33 * heat + 0.91 * light, source,
		0.56 * dark + 0.65 * heat + 0.92 * light)


func _choreography(t: float, singer: Baker, unfurl: float, wings: float) -> void:
	arms.transform = singer.transform.scaled_local(Vector3(0.69 + 0.27 * wings, 1, 1))
	var serve := smoothstep(255.53, 257.54, t) - smoothstep(261.54, 263.3, t)
	var tips: Array[Vector3] = []
	# The same pair of arms that pinned the drawings now offer fresh loaves.
	for i in 8:
		var side := -1.0 if i % 2 == 0 else 1.0
		var phase := t * 1.98 + i * 2.49
		var turn := smoothstep(256.69 + 0.31 * i, 257.43 + 0.31 * i, t)
		var send := smoothstep(260.42 + 0.78 * i, 263.9 + 0.78 * i, t)
		var rise := smoothstep(247.1 + i * 0.35, 251 + i * 0.46, t)
		var width := 1.31 + 0.71 * wings + 0.51 * cos(phase)
		var p := Vector3(side * width, 1.91 + 1.28 * sin(phase), 0.31 + 1.15 * cos(phase * 0.76))
		if i < 2:
			var tip := Vector3(side * (1.47 + 0.58 * cos(phase)), 1.7 + 0.41 * sin(phase), 1.04)
			tip = tip.lerp(Vector3(side * 1.31, 1.98 + sin(phase) * 0.14, 0.71), serve)
			tips.append(tip)
			p = p.lerp(arms.transform * tip + Vector3.UP * 0.12, unfurl)
		p.y -= (1.0 - rise) * 3.68
		p += Vector3(side * 1.84, 5.3, -2.15) * send
		var sheet := _pages[i]
		var loaf := _loaves[i]
		sheet.visible = turn < 0.5 and rise > 0.01
		sheet.position = p
		sheet.rotation = Vector3(0.31 * sin(phase), 0.5 * cos(phase) + PI * turn, phase * 0.87)
		loaf.visible = turn >= 0.5 and send < 1
		loaf.position = p
		loaf.rotation = Vector3(0.86 + sin(phase) * 0.22, cos(phase * 0.7), send * side * TAU)
		var size := 1.18 * (1 - smoothstep(0.55, 1, send))
		loaf.scale = Vector3.ONE * maxf(0.01, size * smoothstep(0.5, 0.81, turn))
		sheet.scale = Vector3.ONE * maxf(0.01, 1.24 * (1.0 - smoothstep(0.21, 0.5, turn)))
	arms.reach(t, unfurl, tips, true)


func _crane(t: float) -> void:
	if t < 250.22:
		var rise := smoothstep(244.01, 248.1, t)
		Lens.aim(_camera, Vector3(0.19, 1.73, 4.81).lerp(Vector3(0.98, 0.49, 3.62), rise),
			Vector3(-1.03, 1.45, 0.28).lerp(Vector3(-0.21, 1.76, 0.65), rise), 44, -0.07 * rise)
	elif t < 256.69:
		var swing := smoothstep(250.22, 256.69, t)
		Lens.aim(_camera, Vector3(1.73 - 3.09 * swing, 1.92 + 1.35 * sin(PI * swing), 3.6 + 1.4 * swing),
			Vector3(-0.12, 1.99, 0.79), 52, 0.14 * sin(TAU * swing))
	elif t < 263.08:
		var lift := smoothstep(256.69, 263.08, t)
		Lens.aim(_camera, Vector3(-0.84 + 2.65 * lift, 1.49 - 1.14 * lift, 3.92 + lift * 1.34),
			Vector3(-0.1, 2.09, 0.78), 54, -0.15 + 0.25 * lift)
	elif t < 269.06:
		var pull := smoothstep(263.08, 269.06, t)
		Lens.aim(_camera, Vector3(1.81 - 3.43 * pull, 0.35 + pull * 1.13, 5.26 + 1.95 * sin(pull * PI)),
			Vector3(-0.1, 2.09 - 0.22 * pull, 0.78), 54 - 15 * pull, 0.1 - 0.16 * pull)
	else:
		var home := smoothstep(269.06, 274.6, t)
		Lens.aim(_camera, Vector3(-1.62, 1.48, 5.26).lerp(Vector3(1.68, 1.52, 5.85), home),
			Vector3(-0.1, 1.87, 0.78).lerp(Vector3(-0.72, 1.33, 0.55), home),
			39 + home, -0.06 * (1 - home))
