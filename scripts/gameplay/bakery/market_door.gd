extends Node3D

const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const Room := preload("res://scripts/gameplay/bakery/joinery.gd")
const THRESHOLD := Vector3(4.58, 0, -0.36)
const FIRST := THRESHOLD + Vector3(0.49, 0, -0.14)
const SPACING := Vector3(0.87, 0, 0.066)

var door: Node3D


func _init(room: Room) -> void:
	room.right_wall.hide()
	position = THRESHOLD
	var jamb := Kit.new()
	for side: float in [-1, 1]:
		jamb.box(Vector3(0, 2.59, side * 3.21), Vector3(0.21, 5.18, 4.14), Room.PLASTER, Kit.STONE)
		for edge in [1.19, 3.46]:
			jamb.box(Vector3(-0.06, 2.23, side * edge), Vector3(0.29, 4.46, 0.185), Room.BEAM, Kit.WOOD)
		for y in [0.17, 0.84, 3.67]:
			jamb.box(Vector3(-0.12, y, side * 3.16), Vector3(0.1, 0.14, 3.85), Room.WOOD, Kit.WOOD)
	jamb.box(Vector3(0, 4.04, 0), Vector3(0.23, 2.14, 2.34), Room.PLASTER, Kit.STONE)
	jamb.box(Vector3(0, 2.94, 0), Vector3(0.48, 0.21, 2.61), Room.BEAM, Kit.WOOD)
	jamb.box(Vector3(0, 0.02, 0), Vector3(0.46, 0.06, 2.36), Room.WOOD, Kit.WOOD)
	jamb.box(Vector3(-0.16, 0.056, 0), Vector3(0.07, 0.013, 2.33), Room.BRASS)
	jamb.lathe(Vector3(-0.19, 2.61, 0.81), [Vector3(0.0, 0.12, 0.12), Vector3(0.14, 0.07, 0.07),
		Vector3(0.24, 0.02, 0.02)], 9, Room.BRASS)
	jamb.oval(Vector3(-0.19, 2.58, 0.81), Vector3.ONE * 0.041, Room.BRASS)
	jamb.build(self)
	var panel := Kit.new()
	panel.box(Vector3(0, 0.48, 1.1), Vector3(0.11, 0.92, 2.2), Room.WOOD, Kit.WOOD)
	for z in [0.54, 1.65]:
		panel.box(Vector3(0, 0.46, z), Vector3(0.14, 0.57, 0.83), Room.BEAM, Kit.WOOD)
	for z in [0.08, 2.12]:
		panel.box(Vector3(0, 1.4, z), Vector3(0.16, 2.8, 0.16), Room.BEAM, Kit.WOOD)
	for z in [0.7, 1.87]:
		panel.box(Vector3(0, 1.83, z), Vector3(0.057, 1.84, 0.056), Room.WOOD, Kit.WOOD)
	for y in [0.95, 2.09, 2.74]:
		panel.box(Vector3(0, y, 1.1), Vector3(0.14, 0.1, 2.2), Room.WOOD, Kit.WOOD)
	panel.oval(Vector3(-0.123, 1.08, 2.087), Vector3.ONE * 0.082, Room.BRASS)
	door = panel.build(self, Vector3(0, 0, -1.1))
	_market()
	room.add_child(self)


func _market() -> void:
	var stalls := Kit.new()
	for x in 14:
		for z in 16:
			stalls.box(Vector3(0.48 + x * 0.71, -0.046, (z - 11) * 0.51),
				Vector3(0.705, 0.091, 0.502), Color("#d19274").darkened(0.044 * ((x * 7 + z) % 4)), Kit.STONE)
	for i in 5:
		var x := 1.45 + i * 2.65
		var at := Vector3(x, 0, -5.76)
		stalls.box(at + Vector3.UP * 2.7, Vector3(2.66, 5.4, 2), Color("#daa17a"), Kit.STONE)
		stalls.box(at + Vector3(0, 0.65, 1.48), Vector3(2.45, 1.3, 0.94), Room.WOOD, Kit.WOOD)
		for j in 8:
			var color := Color("#fff1be") if j % 2 else Color("#de5340")
			stalls.box(at + Vector3(-1.14 + 0.331 * j, 2.48, 1.76), Vector3(0.331, 0.084, 1.63),
				color, Kit.CLOTH, Vector3(0.34, 0, 0))
			stalls.box(at + Vector3(-1.14 + 0.331 * j, 2.1, 2.51), Vector3(0.331, 0.26, 0.048), color, Kit.CLOTH)
		for j in [-0.96, 0.0, 0.96]:
			stalls.box(at + Vector3(j, 3.74, 1.023), Vector3(0.58, 1.1, 0.03), Room.LIGHT, Kit.GLOW)
	for i in 16:
		var p := Vector3(0.4 + i * 0.52, 3.11 - 0.46 * sin(i * 0.34), -2.08)
		var dye: Color = [Color("#ffcd57"), Color("#d34b34"), Color("#218c8e")][i % 3]
		stalls.triangle(p, p + Vector3(0.24, -0.43, 0.07), p + Vector3(0.52, 0, 0), dye, Kit.GLOW)
	stalls.build(self)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(1.17, 2.64, 0.53)
	lamp.light_color = Color("#ffce83")
	lamp.light_energy = 3.06
	lamp.omni_range = 5.44
	add_child(lamp)
