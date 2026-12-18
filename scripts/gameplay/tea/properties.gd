extends Node3D

const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const Goods := preload("res://scripts/gameplay/bakery/goods.gd")
const BRASS := Color("#d89e45")
const IRON := Color("#443941")
const ENAMEL := Color("#ffe4bf")
const COPPER := Color("#b15a31")
const INK := Color("#472b2d")
const OAK := Color("#a45931")
const CRUST := Color("#da7d2a")
const FLOUR := Color("#ffe2b1")

var _stock: Dictionary[String, Node3D] = {}
var _steam := ShaderMaterial.new()


func _init() -> void:
	_steam.shader = preload("res://scripts/gameplay/tea/steam.gdshader")


func tea(key: String, at: Vector3, yaw: float, time: float) -> void:
	put(key, at, yaw)
	var steam := "steam_" + key
	if not _stock.has(steam):
		var plume := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(0.26, 0.36)
		plume.mesh = quad
		plume.material_override = _steam
		plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(plume)
		_stock[steam] = plume
	_stock[steam].position = at + Vector3.UP * 0.34
	_stock[steam].show()
	_steam.set_shader_parameter(&"elapsed", 0.0 if GamePrefs.reduced_motion else time)


func clear() -> void:
	for item: Node3D in _stock.values():
		item.hide()


func goods(key: String, kind: String, at: Vector3, angles := Vector3.ZERO, size := 1.0) -> Node3D:
	if not _stock.has(key):
		_stock[key] = Goods.make(self, kind)
	var item := _stock[key]
	item.transform = Transform3D(Basis.from_euler(angles * PI / 180.0).scaled(Vector3.ONE * size), at)
	item.show()
	return item


func put(key: String, at: Vector3, yaw := 0.0) -> Node3D:
	if not _stock.has(key):
		var mesh := Kit.new()
		match key.get_slice("_", 0):
			"station":
				mesh.box(Vector3(0, 0.857, 0), Vector3(0.82, 0.091, 0.61), OAK, Kit.WOOD)
				for x in [-0.35, 0.35]:
					mesh.box(Vector3(x, 0.422, 0), Vector3(0.094, 0.84, 0.51), OAK, Kit.WOOD)
			"sifter":
				_ring(mesh, -0.083, 0.083, 0.069, Color("#908d97"))
				_ring(mesh, -0.094, -0.079, 0.074, ENAMEL)
			"brush":
				mesh.box(Vector3.ZERO, Vector3(0.031, 0.198, 0.031), OAK)
				mesh.box(Vector3(0, -0.123, 0), Vector3(0.089, 0.068, 0.037), BRASS)
			"spoon":
				mesh.box(Vector3.ZERO, Vector3(0.36, 0.029, 0.031), OAK)
				mesh.oval(Vector3(0.18, 0, 0), Vector3(0.059, 0.061, 0.025), BRASS)
			"grain": mesh.box(Vector3.ZERO, Vector3.ONE * 0.009, ENAMEL, Kit.GLOW)
			"count":
				mesh.oval(Vector3.ZERO, Vector3(0.083, 0.084, 0.039), Color.WHITE)
				for i in range(-1, 2):
					mesh.box(Vector3(i * 0.069, 0.128, 0), Vector3(0.035, 0.189, 0.036),
						Color.WHITE, Kit.PLAIN, Vector3(0, 0, -i * 0.234))
				mesh.box(Vector3(-0.024, 0.028, 0.044), Vector3(0.135, 0.032, 0.035),
					Color.WHITE, Kit.PLAIN, Vector3(0, 0, -0.31))
			"scale": _scale(mesh)
			"shelf": mesh.box(Vector3(0, -0.029, 0), Vector3(1.38, 0.058, 0.406), OAK, Kit.WOOD)
			"cup": _cup(mesh)
			"stream": mesh.box(Vector3.ZERO, Vector3(0.013, 1, 0.013), Color("#e67d24"))
			"table": _table(mesh)
			"stool": _stool(mesh)
			"plate":
				_ring(mesh, 0, 0.035, 0.24, ENAMEL)
				for x in [-0.12, 0, 0.12]:
					_roll(mesh, Vector3(x, 0.08, 0), true)
			"clock": _clock(mesh)
			"hand": mesh.box(Vector3(0, 0.085, 0), Vector3(0.012, 0.20, 0.012), COPPER)
			"phone": _phone(mesh)
			"snow": _snow(mesh)
			"salt", "yeast": _jar(mesh, key == "salt")
			"milk": _milk(mesh)
			"tag":
				mesh.box(Vector3.ZERO, Vector3(0.16, 0.09, 0.01), ENAMEL)
				mesh.box(Vector3(-0.06, 0, 0.005), Vector3(0.017, 0.017, 0.01), INK)
			"paper":
				for n in range(-4, 4):
					var angle := n * 0.22
					mesh.box(Vector3(-0.105 * sin(angle), 0.105 * cos(angle), n * 0.009),
						Vector3(0.138, 0.24, 0.007), ENAMEL.darkened(absf(n) * 0.032),
						Kit.PLAIN, Vector3(0, 0, angle))
			"check":
				mesh.box(Vector3(-0.023, 0, 0), Vector3(0.013, 0.045, 0.01),
					Color("#297140"), Kit.PLAIN, Vector3(0, 0, 0.7))
				mesh.box(Vector3(0.009, 0.011, 0), Vector3(0.013, 0.075, 0.01),
					Color("#297140"), Kit.PLAIN, Vector3(0, 0, -0.65))
			"rail":
				mesh.box(Vector3.ZERO, Vector3(0.67, 0.029, 0.037), BRASS)
				for side in [-1, 1]:
					mesh.box(Vector3(side * 0.325, -0.27, 0), Vector3(0.025, 0.54, 0.03), INK)
				for i in range(-1, 2):
					mesh.box(Vector3(i * 0.19, -0.11, 0), Vector3(0.155, 0.22, 0.013), ENAMEL)
					mesh.box(Vector3(i * 0.19, 0, 0.018), Vector3(0.047, 0.08, 0.029), INK)
			"roll": _roll(mesh, Vector3(0, 0.062, 0), true)
			"loaf": _roll(mesh, Vector3(0, 0.06, 0), false)
			"loaded", "empty", "baked": _tray(mesh, key.get_slice("_", 0))
			_: push_error("Missing tea prop " + key)
		_stock[key] = mesh.build(self)
	var item := _stock[key]
	item.visible = true
	item.transform = Transform3D(Basis(Vector3.UP, yaw), at)
	return item


func _ring(mesh: Kit, low: float, high: float, radius: float, color: Color) -> void:
	mesh.lathe(Vector3.ZERO, [Vector3(low, radius, radius), Vector3(high, radius, radius)], 12, color)


func _cup(mesh: Kit) -> void:
	mesh.lathe(Vector3.ZERO, [Vector3(0, 0.069, 0.069), Vector3(0.16, 0.089, 0.089)],
		12, ENAMEL)
	_ring(mesh, 0.144, 0.155, 0.091, COPPER)
	_ring(mesh, 0.159, 0.161, 0.079, Color("#74331e"))
	for y in [0.036, 0.137]:
		mesh.box(Vector3(0.108, y, 0), Vector3(0.09, 0.021, 0.023), ENAMEL)
	mesh.box(Vector3(0.144, 0.086, 0), Vector3(0.022, 0.097, 0.024), ENAMEL)


func _table(mesh: Kit) -> void:
	_ring(mesh, 0, 0.08, 0.45, OAK)
	_ring(mesh, 0.08, 0.68, 0.15, OAK.darkened(0.3))
	_ring(mesh, 0.68, 0.78, 1.04, OAK)
	_ring(mesh, 0.75, 0.77, 1.045, BRASS)


func _stool(mesh: Kit) -> void:
	_ring(mesh, 0.406, 0.482, 0.305, OAK)
	for x in [-0.155, 0.155]:
		for z in [-0.155, 0.155]:
			mesh.box(Vector3(x, 0.203, z), Vector3(0.09, 0.406, 0.09), OAK, Kit.WOOD)


func _clock(mesh: Kit) -> void:
	for piece in [[0.287, 0.0, INK], [0.254, 0.016, BRASS], [0.228, 0.023, ENAMEL]]:
		var r: float = piece[0]
		mesh.lathe(Vector3(0, 0, piece[1]), [Vector3(-0.04, r, r), Vector3(0.04, r, r)],
			16, piece[2], Kit.PLAIN, Vector3(PI / 2, 0, 0))
	for i in 12:
		var angle := i * TAU / 12.0
		mesh.box(Vector3(0.198 * sin(angle), 0.198 * cos(angle), 0.065),
			Vector3(0.017, 0.045 if i % 3 == 0 else 0.024, 0.01), INK,
			Kit.PLAIN, Vector3(0, 0, -angle))
	mesh.box(Vector3(-0.044, -0.043, 0.072), Vector3(0.021, 0.125, 0.013), INK,
		Kit.PLAIN, Vector3(0, 0, -0.79))


func _phone(mesh: Kit) -> void:
	mesh.box(Vector3.ZERO, Vector3(0.124, 0.236, 0.051), IRON)
	mesh.box(Vector3(0, 0.034, 0.028), Vector3(0.102, 0.117, 0.01), Color("#231721"))
	for i in range(-1, 2):
		for y in [-0.054, -0.084]:
			mesh.box(Vector3(i * 0.031, y, 0.028), Vector3(0.021, 0.017, 0.012), ENAMEL)


func _snow(mesh: Kit) -> void:
	var noise := RandomNumberGenerator.new()
	noise.seed = 16
	for x in 8:
		for y in 10:
			var shade := noise.randf_range(0.36, 1.0)
			mesh.box(Vector3((x - 3.5) * 0.012, (y - 4.5) * 0.011, 0),
				Vector3(0.012, 0.011, 0.002), Color(shade, shade, shade), Kit.GLOW)


func _jar(mesh: Kit, salt: bool) -> void:
	var color := ENAMEL if salt else Color("#d8954c")
	mesh.lathe(Vector3.ZERO, [Vector3(0, 0.09, 0.09), Vector3(0.146, 0.097, 0.097),
		Vector3(0.193, 0.068, 0.068)], 10, color)
	_ring(mesh, 0.181, 0.209, 0.08, COPPER)
	mesh.oval(Vector3(0, 0.211, 0), Vector3(0.072, 0.029, 0.072), color)


func _milk(mesh: Kit) -> void:
	mesh.lathe(Vector3.ZERO, [Vector3(0, 0.067, 0.067), Vector3(0.172, 0.068, 0.068),
		Vector3(0.215, 0.043, 0.043), Vector3(0.261, 0.042, 0.042)], 9, ENAMEL)
	_ring(mesh, 0.245, 0.273, 0.049, Color("#83939c"))
	_ring(mesh, 0.073, 0.124, 0.074, Color("#79939e"))


func _roll(mesh: Kit, at: Vector3, small: bool) -> void:
	var width := 0.065 if small else 0.147
	mesh.oval(at, Vector3(width, 0.076, 0.102), CRUST)
	for i in range(-1, 2):
		mesh.box(at + Vector3(i * width * 0.405, 0.073 - 0.012 * absf(i), 0),
			Vector3(0.014, 0.011, 0.121), FLOUR, Kit.PLAIN, Vector3(0, 0.34, 0))


func _tray(mesh: Kit, kind: String) -> void:
	mesh.box(Vector3(0, 0.011, 0), Vector3(0.652, 0.022, 0.46), IRON)
	for s in [-1, 1]:
		mesh.box(Vector3(s * 0.321, 0.042, 0), Vector3(0.018, 0.061, 0.46), COPPER)
		mesh.box(Vector3(0, 0.042, s * 0.221), Vector3(0.652, 0.061, 0.018), COPPER)
	if kind != "empty":
		for x in [-0.224, -0.074, 0.074, 0.224]:
			for z in [-0.098, 0.098]:
				var at := Vector3(x, 0.073, z)
				if kind == "baked":
					_roll(mesh, at, true)
				else:
					mesh.oval(at, Vector3(0.067, 0.07, 0.092), FLOUR)


func _scale(mesh: Kit) -> void:
	mesh.lathe(Vector3.ZERO, [Vector3(0, 0.196, 0.168), Vector3(0.071, 0.151, 0.138),
		Vector3(0.328, 0.067, 0.062)], 8, IRON)
	mesh.lathe(Vector3.ZERO, [Vector3(0.328, 0.087, 0.083), Vector3(0.39, 0.223, 0.223),
		Vector3(0.41, 0.225, 0.225)], 10, BRASS)
	mesh.lathe(Vector3(0, 0.178, 0.123), [Vector3(-0.064, 0.125, 0.125),
		Vector3(0.0, 0.125, 0.125)], 12, BRASS, Kit.PLAIN, Vector3(PI / 2, 0, 0))
	mesh.lathe(Vector3(0, 0.178, 0.127), [Vector3(-0.004, 0.102, 0.102),
		Vector3(0, 0.102, 0.102)], 12, ENAMEL, Kit.PLAIN, Vector3(PI / 2, 0, 0))
	mesh.box(Vector3(0.009, 0.208, 0.136), Vector3(0.012, 0.087, 0.009),
		INK, Kit.PLAIN, Vector3(0, 0, -0.29))


func clock(at: Vector3, time: float) -> void:
	put("clock", at)
	put("hand", at + Vector3(0, 0, 0.083)).rotation.z = -floorf(time) * TAU / 60.0


func stand(at: Vector3) -> void:
	put("shelf", at)
	for i in [-1, 1]:
		var leg := put("shelf_%d" % i, Vector3(at.x + i * 0.61, at.y * 0.5, at.z))
		leg.scale = Vector3(0.06, at.y / 0.058, 0.74)
		leg.position.y = at.y


func cap_off(actor, fraction: float) -> void:
	if fraction <= 0.0:
		return
	actor.cap.hide()
	if not _stock.has("cap"):
		_stock["cap"] = actor.cap.duplicate()
		add_child(_stock["cap"])
	var cap := _stock["cap"]
	cap.show()
	var center := Vector3(0, 0.386, 0)
	var at: Vector3 = actor.to_local(actor.cap.to_global(center))
	var destination := Vector3(0.1, 0.87 if actor.seated > 0.5 else 1.28, 0.43)
	var path := at.lerp(destination, fraction)
	path.z += 0.31 * sin(PI * fraction)
	path.y += 0.23 * sin(PI * minf(1, fraction * 2))
	var tilt := Basis(Vector3.RIGHT, -0.47 * fraction)
	cap.transform = actor.transform * Transform3D(tilt, path - tilt * center)
	actor.hands(Vector3(-0.21, 0, 0) + path, Vector3(0.21, 0, 0) + path)
