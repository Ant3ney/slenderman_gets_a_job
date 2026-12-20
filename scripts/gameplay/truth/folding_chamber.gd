extends "res://scripts/gameplay/courtroom/chamber.gd"

# Let the Trial's carpenters place each pane, pillar and floorboard as before.
# Only the seams between bays and the movable pivots are new.
class Sections extends "res://scripts/gameplay/tribunal/kit.gd":
	const REAR := [-7.0, -4.77, -1.59, 1.59, 4.77, 7.0]
	const SIDES := [-3.88, 0.015, 3.445, 6.875, 10.305, 14.2]
	var floorboards: Kit
	var ceiling := Kit.new()
	var entry := Kit.new()
	var back: Array[Kit] = []
	var sides: Array[Kit] = []
	var furnishings := false

	func _init(floor_kit: Kit) -> void:
		super()
		floorboards = floor_kit
		for i in 5:
			back.append(null if i == 2 else Kit.new())
			sides.append(Kit.new())
			sides.append(Kit.new())

	func box(at: Vector3, size: Vector3, color: Color, finish := PLAIN, tilt := Vector3.ZERO) -> void:
		# The private door behind the judge is built with his desk. It must
		# travel with the adjacent wainscot, leaving his dais intact.
		if at.y < 0.05 or (furnishings and at.z > -2.8):
			floorboards.box(at, size, color, finish, tilt)
		elif at.y > 6.3 and size.x > 10:
			ceiling.box(at, size, color, finish, tilt)
		elif absf(at.x) > 6.25:
			var side := int(at.x > 0)
			if size.z > 10:
				for i in 5:
					var a := maxf(SIDES[i], at.z - size.z * 0.5)
					var b := minf(SIDES[i + 1], at.z + size.z * 0.5)
					var center := Vector3(at.x, at.y, (a + b) * 0.5)
					sides[2 * i + side].box(center, Vector3(size.x, size.y, b - a), color, finish)
			else:
				var bay := clampi(SIDES.bsearch(at.z) - 1, 0, 4)
				sides[2 * bay + side].box(at, size, color, finish, tilt)
		elif at.z > 12:
			entry.box(at, size, color, finish, tilt)
		elif size.x > 10:
			for i in 5:
				var a := maxf(REAR[i], at.x - size.x * 0.5)
				var b := minf(REAR[i + 1], at.x + size.x * 0.5)
				box(Vector3((a + b) * 0.5, at.y, at.z), Vector3(b - a, size.y, size.z), color, finish)
		else:
			var bay := clampi(REAR.bsearch(at.x) - 1, 0, 4)
			if bay == 2:
				super.box(at, size, color, finish, tilt)
			else:
				back[bay].box(at, size, color, finish, tilt)

	func lathe(at: Vector3, profile: Array, count: int, color: Color,
			finish := PLAIN, tilt := Vector3.ZERO) -> void:
		if not furnishings:
			super.lathe(at, profile, count, color, finish, tilt)
		elif at.z < -2.8:
			back[1].lathe(at, profile, count, color, finish, tilt)
		else:
			floorboards.lathe(at, profile, count, color, finish, tilt)


var _kit: Sections
var _roof: Node3D
var _entrance: Node3D
var _bays: Array[Node3D] = []
var _centers: Array[Vector3] = []
var _restored := true
var lamps: Array[Node3D] = []


func _walls(floorboards: Kit) -> void:
	_kit = Sections.new(floorboards)
	super._walls(_kit)


func _lamp(_wood: Kit, x: float, z: float, h: float) -> void:
	var anchor := Vector3(x, 6.9, z)
	var pivot := Node3D.new()
	pivot.position = anchor
	var metal := Kit.new()
	super._lamp(metal, x, z, h)
	metal.build(pivot, -anchor)
	lamps.append(pivot)


func _furniture(_wood: Kit) -> void:
	_kit.furnishings = true
	super._furniture(_kit)


func _hallway(_wood: Kit) -> void:
	super._hallway(_kit.entry)


func build() -> void:
	super.build()
	_roof = _kit.ceiling.build(hall)
	for lamp in lamps:
		_roof.add_child(lamp)
	_entrance = _kit.entry.build(hall)
	for door in doors:
		door.reparent(_entrance, false)
	for i in 5:
		var x: float = (Sections.REAR[i] + Sections.REAR[i + 1]) * 0.5
		var z: float = (Sections.SIDES[i] + Sections.SIDES[i + 1]) * 0.5
		_centers.append(Vector3(x, 3.45, -3.49))
		var panel := _kit if i == 2 else _kit.back[i]
		_bays.append(panel.build(hall))
		for side in 2:
			_centers.append(Vector3((2 * side - 1) * 6.72, 3.45, z))
			_bays.append(_kit.sides[i * 2 + side].build(hall))
	_kit = null


func fold(amount: float, angle: float, camera: Camera3D, second: float) -> void:
	if amount <= 0 and _restored:
		return
	_restored = amount <= 0
	_roof.position.y = smoothstep(0.04, 0.52, amount) * 19.0
	_roof.visible = amount < 0.52
	var drop := smoothstep(0.1, 0.61, amount)
	_entrance.transform = _hinge(Vector3(0, 0, 14.0), Vector3.BACK, drop)
	var turn := smoothstep(0.39, 0.69, amount)
	# Confrontation keeps its wheel behind the current camera's subject.
	# Work in units of vertical half-frame so the eye stays clear in close-up.
	var distance := 21.0
	var h := distance * tan(deg_to_rad(camera.fov * 0.5))
	var hub := camera.position - camera.basis.z * distance
	for i in _bays.size():
		var center := _centers[i]
		var side := i % 3 != 0
		var outward := Vector3.RIGHT * signf(center.x) if side else Vector3.FORWARD
		var delay := (0.07 + 0.011 * center.z if side else 0.02 * absf(center.x - 3))
		var spread := smoothstep(delay, 0.48 + delay * 0.45, amount)
		var pivot := Vector3(center.x, 0, center.z)
		var opening := _hinge(pivot, outward, spread)
		if turn <= 0:
			_bays[i].transform = opening
			continue
		# Lift alternating panels from below the stage into two broad banks.
		# The second storm draws them into a tighter, counter-rotating funnel.
		var inner := i % 2 == 1
		var sweep := angle * (-0.69 if inner and second > 0.5 else 0.49)
		var arc := float(i >> 1) * TAU / (7.0 if inner else 8.0) - sweep
		var radius := (1.37 if inner else 1.87) + 0.09 * sin(2.1 * arc + i)
		radius += 1.41 * (1 - amount) - second * (0.22 if inner else 0.13)
		var mark := Vector3(cos(arc) * radius, sin(arc) * radius, 0.21 * sin(i + arc))
		var target := hub + camera.basis * mark * h
		var tilt := Vector3(0.62 * sin(i + arc), 0.64 + 0.31 * cos(arc - i), arc + 0.32)
		if side:
			tilt.y += signf(center.x) * PI * 0.5
		var basis_to := camera.basis * Basis.from_euler(tilt, EULER_ORDER_ZXY)
		var pose := opening.basis.slerp(basis_to, smoothstep(0, 0.48, turn))
		var size := lerpf(1.0, h * (0.179 if inner else 0.238), turn)
		var path := (opening * center).lerp(target, turn)
		path.y -= 14.0 * sin(turn * PI)
		pose = pose.scaled(Vector3.ONE * size)
		_bays[i].transform = Transform3D(pose, path - pose * center)


func _hinge(pivot: Vector3, outward: Vector3, spread: float) -> Transform3D:
	var spin := Basis(Vector3.UP.cross(outward), 1.79 * spread)
	var travel := outward * (1.23 * spread) + Vector3.DOWN * smoothstep(0.68, 1, spread)
	return Transform3D(spin, pivot + travel - spin * pivot)
