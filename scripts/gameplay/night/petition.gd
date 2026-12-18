extends "res://scripts/gameplay/tribunal/performer.gd"

const Blocking := preload("res://scripts/gameplay/night/blocking.gd")
const RECESS := Vector3(2.085, 0, -2.91)
const CORNER := Vector3(0.28, 0, -2.76)
const SHADOW := Vector3(0.25, 0, -1.93)
const LISTEN := Vector3(1.07, 0, -0.35)
const WALL := Vector3(1.19, 0, 0.76)
const STATESMAN := Vector3(0.94, 0, 0.38)
const EXIT := Vector3(1.67, 0, -3.16)

var _index: Node3D
var _thumb: Node3D


func _init() -> void:
	super("bear")
	arms[0].end.free()
	arms[1].end.free()
	arms[0].end = Costume.hand("bear", Costume.PALETTE.bear, 1).build(self)
	arms[1].end = _speaking_hand()
	arms[0].end.scale.x = -1
	# Stage irises are emissive in the tribunal. Here the lantern lights them.
	var mesh := eyes.get_child(0) as MeshInstance3D
	var surfaces := mesh.mesh.surface_get_arrays(0)
	var colors: PackedColorArray = surfaces[Mesh.ARRAY_COLOR]
	for i in colors.size():
		colors[i].a = 1.0
	surfaces[Mesh.ARRAY_COLOR] = colors
	var lit := ArrayMesh.new()
	lit.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surfaces)
	lit.surface_set_material(0, mesh.mesh.surface_get_material(0))
	mesh.mesh = lit


func _route(c: Blocking) -> Blocking.Walk:
	var path := Blocking.Walk.new(RECESS)
	path.travel(CORNER, c.after(-3, 0.02, 0.99), 4, 0.09)
	path.travel(SHADOW, c.after(-12, 0.04, 0.96), 2, 0.083)
	path.travel(SHADOW + Vector3.FORWARD * 0.15, c.after(1, 1.4, 2.14), 2, 0.042)
	path.travel(Vector3(0.25, 0, -0.96), c.after(3, 1.91, 2.91), 3, 0.106)
	path.travel(LISTEN, c.after(3, 2.91, 4.45), 3, 0.1)
	path.travel(WALL, c.after(5, 2.02, 2.97), 3, 0.11)
	path.travel(STATESMAN, c.after(7, 2.01, 2.9), 2, 0.08)
	path.travel(Vector3(1.19, 0, -0.21), c.after(9, 3.02, 4.34), 2, 0.082)
	path.travel(STATESMAN, c.after(11, 2.09, 2.84), 2, 0.079)
	path.travel(Vector3(1.17, 0, -0.18), c.after(13, 2.05, 2.89), 2, 0.076)
	path.travel(Vector3(0.24, 0, -1.02), c.after(14, 0.01, 0.2), 3, 0.092)
	path.travel(Vector3(0.24, 0, -2.73), c.after(14, 0.2, 0.41), 4, 0.096)
	path.travel(EXIT, c.after(14, 0.41, 0.59), 3, 0.093)
	return path


func _feet(path: Blocking.Walk) -> void:
	for i in 2:
		var s := i * 2 - 1
		var hip := chest.position + Vector3(s * 0.191, 0, 0)
		var shoe := legs[i].end.position + basis.inverse() * path.feet[i]
		legs[i].bend(hip, shoe, Vector3(s * 0.264, 0, 1))
		legs[i].end.rotation.x = -0.18 * maxf(0, s * path.swing)


# Two free joints on the near paw let index and thumb meet on "One word".
func _speaking_hand() -> Node3D:
	var paw := Kit.new()
	var brown: Color = Costume.PALETTE.bear
	paw.oval(Vector3.ZERO, Vector3(0.137, 0.122, 0.101), brown)
	for i in range(1, 4):
		var x := (i - 1.5) * 0.064
		var knuckle := Vector3(x * 1.35, -0.159 + 0.027 * absf(i - 2), 0.048)
		paw.rod(Vector3(x, -0.058, 0.032), knuckle, 0.046, brown)
		paw.rod(knuckle, Vector3(x * 1.52, -0.304 + 0.037 * absf(i - 2), 0.101), 0.046, brown, 0.037)
	var palm := paw.build(self)
	var finger := Kit.new()
	finger.rod(Vector3.ZERO, Vector3(-0.032, -0.083, 0.016), 0.046, brown)
	finger.rod(Vector3(-0.032, -0.083, 0.016), Vector3(-0.05, -0.192, 0.069), 0.046, brown, 0.037)
	_index = finger.build(palm, Vector3(-0.096, -0.058, 0.032))
	var thumb := Kit.new()
	thumb.rod(Vector3.ZERO, Vector3(-0.094, -0.094, 0.086), 0.058, brown)
	_thumb = thumb.build(palm, Vector3(-0.094, -0.014, 0.028))
	return palm


func play(c: Blocking, voice: float) -> void:
	visible = c.q not in [-1, -2] and c.after(14, 0.59, 0.61) < 1.0
	var path := _route(c)
	var humble := 1.0 - c.after(3, 1.9, 4.26)
	var authority := c.after(7, 0, 1.1)
	var arch := 0.37 * (1 - authority) + 0.46 * humble + 0.17 * (1 - c.after(5, 0, 0.91))
	var bow := c.accent(-4, 0.02, 0.35, 0.93) + c.accent(-9, 0, 0.52, 1.0)
	bow += 0.55 * c.accent(0, 0.75, 0.9, 1) + c.accent(1, 0, 0.39, 1.12)
	bow += c.accent(3, 0, 0.51, 1.2) + c.accent(13, 0, 0.46, 0.98)
	var window := c.after(-10, 0.01, 0.54) - c.after(-11, 0.11, 0.71)
	window += c.hold(1, 2.98, 3.55, 4, 4.58) + c.hold(3, 2.98, 3.64, 4, 4.79)
	window += c.hold(9, 2.83, 3.64, 4.33, 4.98)
	var aside := c.hold(9, 0, 0.85, 2.7, 3.34)
	var street := c.hold(13, 0.97, 1.62, 2, 2.54) + c.after(13, 3.13, 4.08)
	var depart := c.after(13, 5.02, 5.54)
	var yaw := -22.0 - 38.0 * (1.0 - humble) - 5.0 * authority
	yaw -= 41.0 * (1.0 - c.after(-3, 0.24, 0.96))
	yaw += 18 * window + 14 * aside + 36 * c.hold(5, 1.91, 2.26, 2.59, 3.47)
	yaw -= 23 * street + 19 * depart + 72 * c.after(14, 0.02, 0.24) + 73 * c.after(14, 0.34, 0.51)
	var toward := Blocking.LANTERN - path.center
	var light := Blocking.WARM - path.center
	var look := lerpf(rad_to_deg(atan2(toward.x, toward.z)), rad_to_deg(atan2(light.x, light.z)), window)
	look = lerpf(look, -131, street * (1.0 - depart * 0.23))
	var turn := clampf(look - yaw, -38, 38) * (1.0 - c.after(14, 0.01, 0.12))
	turn += 11.0 * (c.after(6, 5.68, 6) - c.after(7, 2.79, 3.19))
	turn += 11.0 * (c.after(10, 5.71, 6) - c.after(11, 3.85, 4.43))
	var tilt := -8.0 * c.hold(1, 4.91, 5.38, 5.77, 6) - 4 * c.accent(-5, 0, 0.65, 1)
	tilt += 6.0 * c.hold(3, 1.01, 1.67, 2.45, 2.99) - 6 * c.hold(5, 1, 1.39, 1.77, 2.09)
	tilt += 4.0 * aside - 4 * street
	var nod := 20.0 - 6 * (1 - humble) * (1 - authority)
	nod += bow * 10 + 7.0 * c.accent(6, 4.56, 5.48, 6) + 5.2 * aside
	nod += 3.5 * c.accent(7, 3.96, 4.31, 4.82) + 4.3 * c.accent(11, 3.86, 4.17, 4.56)
	nod -= 12 * window + 11.0 * street + 4.0 * depart
	var lean := 21 * arch + 4.0 * bow + 2.0 * absf(path.swing)
	var bend := 0.226 * arch + 0.024 * bow - 0.035 * absf(path.swing)
	var open := c.after(-7, 0.04, 0.37) - c.after(-12, 0.52, 0.93)
	open += c.hold(1, 0.02, 0.67, 1.38, 2.28)
	open += c.after(3, 3.76, 4.65) - c.after(4, 0.04, 1.76)
	open += c.after(7, 0.2, 0.97) - c.after(7, 5.03, 5.88)
	open += c.hold(9, 0, 0.82, 4.38, 5.32)
	open += c.hold(11, 0, 0.78, 4.8, 5.51) + c.hold(13, 0.87, 1.38, 1.95, 2.81)
	var comfort := c.hold(3, 0.81, 1.41, 1.86, 2.45) + c.hold(9, 1.81, 2.19, 2.73, 3.13)
	var emphasis := c.hold(11, 2.85, 3.24, 3.97, 4.52)
	var behind := c.after(5, 1.34, 2.73)
	var clasp := 1 - behind
	var left := Vector3(-0.09, 1.071, 0.509).lerp(Vector3(-0.11, 1.12, -0.45), behind)
	left.x -= 0.53 * sin(behind * PI)
	left.x -= 0.23 * maxf(open, comfort) * clasp
	var free := maxf(open, comfort)
	var right := Vector3(0.115, 1.119, 0.52).lerp(Vector3(0.082, 1.193, -0.458), behind)
	right.x += 0.53 * sin(behind * PI)
	var offer := Vector3(0.451, 1.36 - 0.13 * humble, 0.613)
	offer += Vector3(0.075, 0.08, 0.041) * c.accent(7, 3.91, 4.21, 4.98)
	offer += Vector3(0.12, 0.154, 0.042) * emphasis
	offer.x += window * 0.092 - street * 0.138
	offer += Vector3(0, 0.265, 0.143) * c.hold(13, 0.92, 1.39, 1.94, 2.55)
	right = right.lerp(offer, free)
	right.x += behind * 0.397 * sin(free * PI)
	right = right.lerp(Vector3(0.168, 1.522, 0.513), comfort)
	left.y -= 0.435 * bend
	right.y -= 0.435 * bend
	pose(path.center, yaw, lean, turn, nod, tilt, voice * 0.85, left, right, 0, Vector2.ZERO, bend)
	_feet(path)
	arms[0].end.rotation = Vector3(-0.33, 0.93 * behind, 0.81)
	var hand := Vector3(-0.32, -0.91 * behind, -0.87)
	hand = hand.lerp(Vector3(-1.44, 0.05 - 0.55 * street, 0.094), open)
	hand = hand.lerp(Vector3(-0.6, -0.52, -1.67), comfort)
	hand += Vector3(-0.39, -0.18, 0.51) * emphasis
	arms[1].end.rotation = hand
	_index.rotation.x = -0.81 * emphasis
	_thumb.rotation = Vector3(-0.17, 0.46, 0) * emphasis
