extends Node3D

const Kit := preload("res://scripts/gameplay/tribunal/kit.gd")
const WOOD := Kit.WOOD
const WALNUT := Color("#774330")
const INSET := Color("#522e26")
const EDGE := Color("#ab6940")
const BRASS := Color("#d69c51")
const PLASTER := Color("#cfb499")
const STONE := Color("#726365")
const VELVET := Color("#80322e")
const PANEL := Color("#895038")
const PAPER := Color("#f6deb0")

var doors: Array[Node3D] = []
var dawn: Node3D
var hall: Node3D
var stand: Node3D


func build() -> void:
	var wood := Kit.new()
	_walls(wood)
	_furniture(wood)
	_hallway(wood)
	hall = wood.build(self)
	# Isolate the rail and platform to keep them in front of both moving memories.
	var rail := Kit.new()
	rail.box(Vector3(3.3, 0.16, -0.31), Vector3(3.2, 0.32, 2.0), WALNUT, WOOD)
	rail.box(Vector3(3.3, 0.25, -0.31), Vector3(3.23, 0.07, 2.02), EDGE, WOOD)
	rail.box(Vector3(1.45, 0.08, -0.15), Vector3(0.5, 0.16, 1.12), WALNUT, WOOD)
	_balusters(rail, 3.3, 0.61, 0.32, 3.08)
	stand = rail.build(self)


func _walls(k: Kit) -> void:
	k.box(Vector3(0, -0.17, 5), Vector3(14, 0.3, 18), INSET)
	for i in 46:
		k.box(Vector3(-6.75 + i * 0.3, -0.04, 5), Vector3(0.294, 0.08, 18),
			Color("#a26742").darkened(0.12 + 0.065 * cos(73.18 * i)), WOOD)
	k.box(Vector3(0, 0.009, 8), Vector3(2.42, 0.016, 12), VELVET, Kit.CLOTH)
	k.box(Vector3(0, 6.98, 5), Vector3(14, 0.19, 18), PLASTER, Kit.STONE)
	k.box(Vector3(0, 3.47, -3.69), Vector3(14, 7, 0.25), PLASTER, Kit.STONE)
	for i in 13:
		var x := (i - 6) * 1.06
		k.box(Vector3(x, 2.74, -3.48), Vector3(1.054, 5.48, 0.21), INSET, WOOD)
		k.box(Vector3(x, 2.74, -3.36), Vector3(0.89, 5.18, 0.07), PANEL, WOOD)
	k.box(Vector3(0, 5.46, -3.35), Vector3(13.8, 0.19, 0.44), WALNUT, WOOD)
	k.box(Vector3(0, 5.34, -3.27), Vector3(13.8, 0.045, 0.38), BRASS)
	k.box(Vector3(0, 5.63, 14.16), Vector3(14, 3.12, 0.27), PLASTER, Kit.STONE)
	k.box(Vector3(0, 4.18, 13.86), Vector3(4.32, 0.26, 0.5), WALNUT, WOOD)
	k.box(Vector3(0, 4.34, 13.8), Vector3(4.54, 0.09, 0.63), EDGE, WOOD)
	for s: int in [-1, 1]:
		k.box(Vector3(s * 1.12, 0.02, 8), Vector3(0.042, 0.007, 11.98), BRASS)
		k.box(Vector3(s * 1.04, 0.02, 8), Vector3(0.012, 0.007, 11.98), BRASS)
		k.box(Vector3(s * 4.36, 2.06, 14.16), Vector3(5.28, 4.13, 0.26), PLASTER, Kit.STONE)
		k.box(Vector3(s * 4.36, 0.82, 13.99), Vector3(5.28, 1.64, 0.24), INSET, WOOD)
		k.box(Vector3(s * 4.36, 1.67, 13.86), Vector3(5.28, 0.1, 0.24), EDGE, WOOD)
		for x in [1.91, 5.8]:
			_pillar(k, s * x, 13.83, 4.06)
		for x in [1.68, 5.91]:
			_pillar(k, x * s, -3.06, 5.29)
		k.box(Vector3(s * 6.92, 3.45, 5.12), Vector3(0.26, 7.0, 18.0), PLASTER, Kit.STONE)
		k.box(Vector3(s * 6.73, 0.83, 5.12), Vector3(0.21, 1.66, 18), INSET, WOOD)
		for i in 23:
			k.box(Vector3(s * 6.61, 0.82, -3.12 + 0.76 * i), Vector3(0.06, 1.35, 0.67), WALNUT, WOOD)
		k.box(Vector3(s * 6.59, 1.63, 5.2), Vector3(0.35, 0.16, 18), EDGE, WOOD)
		k.box(Vector3(s * 6.52, 6.14, 5.2), Vector3(0.55, 0.36, 18), WALNUT, WOOD)
		for i in 5:
			var z := -1.7 + 3.43 * i
			_window(k, s, z)
			_pillar(k, 6.39 * s, z + 1.73, 6.04)
			_lamp(k, 3.83 * s, z + 0.7, 4.31 + 0.14 * (i % 2))
			if s < 0:
				k.box(Vector3(0, 6.45, z + 1.73), Vector3(13.5, 0.48, 0.39), INSET, WOOD)
	# Relief of a rising sun above the chair.
	var center := Vector3(0, 3.93, -3.05)
	for i in 24:
		var a := TAU * i / 24
		k.box(center + Vector3(sin(a), cos(a), 0) * 0.81, Vector3(0.073, 0.23 + 0.24 * (i % 2), 0.04),
			BRASS, Kit.PLAIN, Vector3(0, 0, -a))
	k.rod(center, center + Vector3.BACK * 0.09, 0.71, BRASS, 0.68, Kit.PLAIN, 20)
	k.rod(center + Vector3.BACK * 0.09, center + Vector3.BACK * 0.12, 0.6, INSET, -1, WOOD, 20)
	k.oval(center + Vector3.BACK * 0.12, Vector3(0.49, 0.49, 0.126), BRASS, 12)


func _pillar(k: Kit, x: float, z: float, height: float) -> void:
	k.box(Vector3(x, height * 0.5, z), Vector3(0.34, height, 0.34), WALNUT, WOOD)
	for y: float in [0.3, height - 0.3]:
		k.box(Vector3(x, y, z), Vector3(0.49, 0.59, 0.49), INSET, WOOD)
		k.box(Vector3(x, y, z), Vector3(0.53, 0.09, 0.53), EDGE, WOOD)
		k.box(Vector3(x, y + 0.22, z), Vector3(0.5, 0.047, 0.5), BRASS)


func _window(k: Kit, s: int, z: float) -> void:
	k.box(Vector3(6.73 * s, 3.83, z), Vector3(0.22, 3.91, 2.45), INSET, WOOD)
	for i in 5:
		for j in 4:
			var pane := Vector3(6.59 * s, 2.39 + i * 0.72, z - 0.84 + 0.56 * j)
			var hue := Color("#ffdc90").lerp(Color("#b6cff8"), i * 0.22)
			k.box(pane, Vector3(0.12, 0.662, 0.51), hue.lightened(0.12), Kit.GLOW)
	for bar in [-1, 0, 1]:
		k.box(Vector3(s * 6.48, 3.82, z + 0.56 * bar), Vector3(0.091, 3.79, 0.061), WALNUT, WOOD)
	for y in [1.92, 4.89, 5.72]:
		k.box(Vector3(s * 6.56, y, z), Vector3(0.29, 0.11, 2.62), WALNUT, WOOD)


func _lamp(k: Kit, x: float, z: float, h: float) -> void:
	var p := Vector3(x, h, z)
	k.rod(p, Vector3(x, 6.9, z), 0.021, INSET)
	k.lathe(p, [Vector3(-0.42, 0.2, 0.2), Vector3(-0.35, 0.34, 0.34), Vector3(0, 0.35, 0.35)],
		8, Color("#ffe3a0"), Kit.GLOW)
	k.lathe(p, [Vector3(-0.04, 0.42, 0.42), Vector3(0.13, 0.13, 0.13), Vector3(0.31, 0.048, 0.048)], 8, BRASS)
	k.rod(p + Vector3.DOWN * 0.49, p + Vector3.DOWN * 0.42, 0.2, WALNUT, 0.32)


func _hallway(k: Kit) -> void:
	k.box(Vector3(0, -0.1, 17), Vector3(8, 0.2, 8), STONE, Kit.STONE)
	k.box(Vector3(0, 3, 19.21), Vector3(18, 6, 0.1), Color("#ab9a87"), Kit.STONE)
	var light := Kit.new()
	light.box(Vector3(0, 3, 15.2), Vector3(7, 8, 0.15), Color("#fff8cd"), Kit.GLOW)
	dawn = light.build(self)
	for s: int in [-1, 1]:
		k.box(Vector3(s * 3.8, 3, 17), Vector3(0.2, 6, 7), STONE, Kit.STONE)
		var d := Kit.new()
		d.box(Vector3(-0.862 * s, 2.05, 0), Vector3(1.72, 4.1, 0.185), INSET, WOOD)
		for i in 3:
			var at := Vector3(-0.86 * s, 0.73 + i * 1.3, -0.095)
			d.box(at, Vector3(1.46, 1.14, 0.057), EDGE, WOOD)
			d.box(at + Vector3.FORWARD * 0.03, Vector3(1.39, 1.06, 0.061), WALNUT, WOOD)
			d.box(at + Vector3.FORWARD * 0.055, Vector3(1.17, 0.87, 0.051), PANEL, WOOD)
		d.box(Vector3(-1.49 * s, 1.39, -0.2), Vector3(0.19, 0.71, 0.052), BRASS)
		d.oval(Vector3(-1.49 * s, 1.39, -0.289), Vector3.ONE * 0.105, BRASS)
		doors.append(d.build(self, Vector3(1.72 * s, 0, 14)))


func _furniture(k: Kit) -> void:
	# Judge's dais and adjacent steps.
	k.box(Vector3(-0.71, 0.36, -2.1), Vector3(4.6, 0.72, 2.8), WALNUT, WOOD)
	k.box(Vector3(-2.28, 2.05, -3.22), Vector3(1.42, 2.66, 0.21), INSET, WOOD)
	k.box(Vector3(-2.28, 2, -3.07), Vector3(1.24, 2.51, 0.18), PANEL, WOOD)
	k.oval(Vector3(-2.67, 1.82, -2.92), Vector3.ONE * 0.076, BRASS)
	for i in 4:
		k.box(Vector3(-2.26, 0.09 * (4 - i), -0.53 + 0.36 * i),
			Vector3(1.47, 0.18 * (4 - i), 0.369), EDGE, WOOD)
		k.box(Vector3(-2.26, 0.18 * (4 - i) - 0.024, -0.5 + 0.36 * i),
			Vector3(1.52, 0.05, 0.44), INSET, WOOD)
	_table(k, Vector3(0, 1.69, -1.02), 3.0, true)
	k.box(Vector3(0, 1.702, -1.08), Vector3(0.44, 0.023, 0.31), PAPER)
	k.rod(Vector3(-0.48, 1.69, -1.13), Vector3(-0.48, 1.73, -1.13), 0.16, INSET, -1, WOOD, 10)
	k.box(Vector3(0, 1.98, -2.03), Vector3(0.92, 1.64, 0.21), INSET, WOOD)
	k.box(Vector3(0, 1.98, -1.92), Vector3(0.76, 1.46, 0.09), VELVET, Kit.CLOTH)
	k.box(Vector3(0, 1.16, -1.68), Vector3(0.83, 0.12, 0.56), INSET, WOOD)
	_table(k, Vector3(-4.12, 0.85, 0.49), 1.91, true)
	k.box(Vector3(-4.12, 0.875, 0.43), Vector3(0.54, 0.038, 0.37), PAPER)
	k.box(Vector3(2.01, 0.76, -0.76), Vector3(0.61, 0.1, 0.61), WALNUT, WOOD)
	k.box(Vector3(2.01, 1.14, -1.02), Vector3(0.61, 0.83, 0.09), WALNUT, WOOD)
	for s: int in [-1, 1]:
		_table(k, Vector3(3.3 * s, 0.84, 3.65), 3.41, false)
		k.box(Vector3(s * 3.67, 0.87, 3.66), Vector3(0.59, 0.051, 0.43), PAPER)
		k.box(Vector3(s * 3.08, 0.89, 3.67), Vector3(0.33, 0.072, 0.42), Color("#444851"), WOOD)
		for x in [2.44, 4.19]:
			k.box(Vector3(x * s, 0.23, 4.38), Vector3(0.63, 0.46, 0.55), INSET, WOOD)
			k.box(Vector3(x * s, 0.79, 4.68), Vector3(0.67, 0.85, 0.1), WALNUT, WOOD)
		_balusters(k, 3.93 * s, 5.73, 0, 4.77)
		for i in 4:
			var z := 6.7 + 1.48 * i
			k.box(Vector3(3.78 * s, 0.42, z), Vector3(4.55, 0.117, 0.59), PANEL, WOOD)
			k.box(Vector3(3.78 * s, 0.75, z + 0.31), Vector3(4.54, 0.89, 0.12), WALNUT, WOOD)
			k.box(Vector3(3.78 * s, 1.18, z + 0.31), Vector3(4.68, 0.08, 0.17), EDGE, WOOD)
			for x in [1.61, 5.99]:
				k.box(Vector3(x * s, 0.34, z), Vector3(0.17, 0.68, 0.67), INSET, WOOD)


func _table(k: Kit, top: Vector3, width: float, front: bool) -> void:
	var h := top.y
	var s := 1 if front else -1
	k.box(top + Vector3.DOWN * h * 0.5, Vector3(width, h, 0.56), INSET, WOOD)
	k.box(top + Vector3.DOWN * 0.065, Vector3(width + 0.14, 0.13, 0.69), EDGE, WOOD)
	k.box(top + Vector3.DOWN * 0.115, Vector3(width + 0.155, 0.02, 0.71), BRASS)
	for i in 3:
		k.box(top + Vector3((i - 1) * width / 3, -0.57 * h, 0.287 * s),
			Vector3(width / 3 - 0.089, h - 0.39, 0.077), PANEL, WOOD)


func _balusters(k: Kit, x: float, z: float, y: float, width: float) -> void:
	k.box(Vector3(x, y + 0.93, z), Vector3(width + 0.19, 0.121, 0.175), EDGE, WOOD)
	k.box(Vector3(x, y + 0.84, z), Vector3(width + 0.08, 0.07, 0.147), WALNUT, WOOD)
	k.box(Vector3(x, y + 0.33, z), Vector3(width, 0.66, 0.091), INSET, WOOD)
	var count := roundi(width / 0.3)
	for i in count + 1:
		var p := Vector3(x - width * 0.5 + i * width / count, y, z)
		k.rod(p, p + Vector3.UP * 0.87, 0.061, PANEL, 0.051, WOOD)
		k.rod(p + Vector3.UP * 0.61, p + Vector3.UP * 0.71, 0.077, EDGE, 0.077, WOOD)
		if i == 0 or i == count:
			k.box(p + Vector3.UP * 0.5, Vector3(0.15, 1, 0.15), WALNUT, WOOD)
			k.oval(p + Vector3.UP, Vector3.ONE * 0.102, BRASS)
