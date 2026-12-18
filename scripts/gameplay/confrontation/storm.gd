extends Node3D

const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const Room := preload("res://scripts/gameplay/bakery/joinery.gd")
const Sheet := preload("res://scripts/gameplay/confrontation/cue_sheet.gd")
const VELOCITY := [0.0, 35.0, 110.0, 190.0, 130.0, 12.0]
const OAK := Room.WOOD
const BRICK := Room.STONE

var _panels: Array[Node3D] = []
var _marks: Array[Vector3] = []
var _chips: Array[Node3D] = []
var _absence: Node3D


# Integrate each linear ramp over its actual duration, including the partial
# ramp at the playhead. A practice seek needs no previous frame.
static func sweep(time: float) -> float:
	var angle := 0.0
	var start: float = Sheet.SECOND[22]
	for i in VELOCITY.size() - 1:
		var end: float = Sheet.STARTS[23 + i]
		var elapsed := clampf(time - start, 0.0, end - start)
		var velocity := lerpf(VELOCITY[i], VELOCITY[i + 1], elapsed / (end - start))
		angle += elapsed * (VELOCITY[i] + velocity) * 0.5
		start = end
	return deg_to_rad(angle)


func _init() -> void:
	hide()
	_window()
	_shelves()
	_oven()
	_timber()
	var lamp := Kit.new()
	lamp.lathe(Vector3.ZERO, [Vector3(0, 0.39, 0.39), Vector3(0.206, 0.127, 0.127)],
		12, Room.METAL, Kit.STONE)
	lamp.box(Vector3.UP * 0.69, Vector3(0.034, 1.31, 0.034), Room.METAL)
	lamp.oval(Vector3.ZERO, Vector3(0.37, 0.07, 0.37), Color("#c88047"), 10)
	_piece(lamp, Vector3(-2.04, 2.99, -1.169))
	var door := Kit.new()
	for side in [-1.0, 1.0]:
		door.box(Vector3(side * 0.58, 0, 0), Vector3(0.17, 2.64, 0.2), OAK, Kit.WOOD)
	door.box(Vector3.UP * 1.34, Vector3(1.4, 0.15, 0.22), OAK, Kit.WOOD)
	_piece(door, Vector3(4.57, 1.43, -0.86))
	var home := Kit.new()
	home.quad(Vector3(-0.54, -1.26, 0), Vector3(0.54, -1.26, 0), Vector3(0.54, 1.23, 0),
		Vector3(-0.54, 1.23, 0), Color("#3d4c69"), Kit.GLOW)
	for side in [-1, 1]:
		home.box(Vector3(0.59 * side, 0, 0), Vector3(0.11, 2.6, 0.09), Room.BEAM, Kit.WOOD)
		home.box(Vector3(0.82 * side, -0.96, 0.42), Vector3(0.09, 0.82, 0.09), Room.BEAM, Kit.WOOD)
	home.box(Vector3.UP * 1.26, Vector3(1.31, 0.093, 0.1), Room.BEAM, Kit.WOOD)
	home.box(Vector3(0, -0.53, 0.46), Vector3(2.09, 0.115, 0.65), OAK, Kit.WOOD)
	_absence = home.build(self)
	for i in 32:
		var debris := Kit.new()
		var length := 0.13 + 0.067 * (i % 6)
		var tint: Color = [Room.BRASS, Room.PLASTER, Room.BEAM, BRICK][i % 4]
		debris.box(Vector3.ZERO, Vector3(length, length * 0.49, length * 0.37), tint, Kit.STONE)
		_chips.append(debris.build(self))


func _piece(piece: Kit, at: Vector3) -> void:
	_panels.append(piece.build(self))
	_marks.append(at)


func _window() -> void:
	var grid := Kit.new()
	for i in 6:
		grid.box(Vector3((i - 2.5) * 0.64, 0, 0), Vector3(0.096, 2.7, 0.13), Room.BEAM, Kit.WOOD)
	for i in 5:
		grid.box(Vector3(0, (i - 2) * 0.675, 0), Vector3(3.3, 0.107, 0.123), Room.BEAM, Kit.WOOD)
	for i in 5:
		for j in 4:
			if (i * 3 + j) % 5:
				var shade := Color("#c18062").lerp(Color("#766f95"), j / 3.0)
				grid.box(Vector3((i - 2) * 0.64, (j - 1.5) * 0.675, -0.076),
					Vector3(0.61, 0.65, 0.041), shade, Kit.GLOW)
	_piece(grid, Vector3(-3.835, 2.22, -3.5))


func _shelves() -> void:
	var shelf := Kit.new()
	for side in [-1, 1]:
		shelf.box(Vector3(1.434 * side, 0, 0), Vector3(0.133, 2.928, 0.421), Room.BEAM, Kit.WOOD)
	for j in 5:
		var y := -1.292 + j * 0.546
		shelf.box(Vector3(0, y, 0), Vector3(2.892, 0.089, 0.604), OAK, Kit.WOOD)
		if j >= 3:
			for i in 5:
				shelf.oval(Vector3((i - 2) * 0.54, y + 0.17, 0.06), Vector3(0.225, 0.161, 0.222),
					Color("#d48841"), 6)
	_piece(shelf, Vector3(-0.337, 1.464, -3.479))


func _oven() -> void:
	for side in [-1, 1]:
		var arch := Kit.new()
		for i in 8:
			var a := (i + 0.5) * PI / 16
			arch.box(Vector3(side * (1.09 * cos(a) - 0.58), 1.09 * sin(a) - 0.62, 0),
				Vector3(0.37, 0.22, 0.51), BRICK.lightened(0.04 * (i % 4)), Kit.STONE,
				Vector3(0, 0, side * a))
		_piece(arch, Vector3(3.024 + 0.58 * side, 1.71, -2.45))
	var chimney := Kit.new()
	chimney.lathe(Vector3.ZERO, [Vector3(-1.12, 0.34, 0.32), Vector3(1.12, 0.34, 0.32)],
		12, Room.METAL, Kit.STONE)
	_piece(chimney, Vector3(3.024, 3.48, -3.114))


func _timber() -> void:
	for side in [-1, 1]:
		var ceiling := Kit.new()
		ceiling.box(Vector3.ZERO, Vector3(5.52, 0.23, 0.22), Room.BEAM, Kit.WOOD)
		ceiling.box(Vector3(1.38 * side, -0.55, 0), Vector3(0.165, 1.55, 0.211), Room.BEAM,
			Kit.WOOD, Vector3(0, 0, side * 0.784))
		_piece(ceiling, Vector3(side * 2.76, 4.376, -1.51))
		var bricks := Kit.new()
		for i in 4:
			for j in 4 - (i >> 1):
				bricks.box(Vector3((i - 1.5) * 0.58, (j - 1.5) * 0.33, 0),
					Vector3(0.561, 0.31, 0.32), BRICK.lightened(0.076 * (i % 3)), Kit.STONE)
		_piece(bricks, Vector3(side * 4.38, 0.68, -3.28))
		var counter := Kit.new()
		for i in 3:
			counter.box(Vector3(0, 0, (i - 1) * 0.23), Vector3(2.724, 0.123, 0.226),
				OAK.lightened(i * 0.07), Kit.WOOD)
		counter.box(Vector3(0, -0.11, 0.25), Vector3(2.68, 0.18, 0.15), Room.BEAM, Kit.WOOD)
		_piece(counter, Vector3(side * 1.36, 0.847, 0.78))


func frame(camera: Camera3D, q: int, p: float, angle: float, rupture: float) -> void:
	visible = rupture > 0.0
	if not visible:
		return
	# In a close shot keep the wheel in a plane behind the face. Its phase
	# continues through the cut even though the camera stops circling.
	var turn := smoothstep(22.5, 22.82, q + p)
	var close := (q == 23 and p >= 0.5) or q in [24, 25] or (q == 26 and p >= 0.5)
	var hub := camera.position - camera.basis.z * (6.6 if close else 11.8)
	var size := 1.0 if close else 2.22
	var fade := 1.0 - smoothstep(26.54, 26.87, q + p)
	for i in _panels.size():
		var panel := _panels[i]
		var a := i * 2.4 - angle * (0.79 + 0.07 * (i % 6))
		var radius := size * (3.56 + 0.74 * sin(i * 3.2 + angle * 0.31))
		var to := Vector3(cos(a) * radius, sin(a) * radius, sin(a * 1.57 + i) * 1.32)
		var tilt := Vector3(0.4 * sin(a + i), 0.57 * cos(i + a), a - i * 2.4)
		var start := _marks[i]
		start.y -= 4.1 * turn if start.z > 0 else 0.0
		panel.position = start.lerp(hub + camera.basis * to, turn)
		var rolling := camera.basis * Basis.from_euler(tilt)
		panel.basis = Basis.IDENTITY.slerp(rolling, turn) if turn < 1 else rolling
		panel.scale = Vector3.ONE * (1.0 + turn * (size * 0.79 - 1.0)) * fade
	for i in _chips.size():
		var chip := _chips[i]
		var a := i * 2.28 - angle * (1.06 + 0.07 * (i % 6))
		var radius := size * (1.6 + (i % 8) * 0.45)
		chip.position = hub + camera.basis * Vector3(radius * cos(a), radius * sin(a), sin(a) * 1.7)
		chip.basis = camera.basis * Basis.from_euler(Vector3(i, a, a + PI * 0.5))
		chip.scale = Vector3.ONE * size * rupture
	_absence.visible = q == 25
	if _absence.visible:
		_absence.position = hub + camera.basis.x * 2.56
		_absence.basis = camera.basis
		_absence.scale = Vector3.ONE * (smoothstep(0, 0.28, p) - smoothstep(0.76, 1, p))
