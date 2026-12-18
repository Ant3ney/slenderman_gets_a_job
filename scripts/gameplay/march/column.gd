extends MultiMeshInstance3D

const Kit := preload("res://scripts/gameplay/tribunal/kit.gd")
const Direction := preload("res://scripts/gameplay/march/direction.gd")
const FILES := 13
const ROWS := 12
const WIDE := [13, 18, 24, 26, 27, 39, 48, 52]
const JOIN := [3, 8, 10, 11, 15, 18, 22, 23, 24, 25, 26, 27, 34, 38, 41, 45, 47]
const BRANCH := [11, 24, 34, 38, 45, 49]
var cloth := ShaderMaterial.new()
var _last_exchange := -1


func _init() -> void:
	# Alpha groups rigid parts. Each instance shares the two-beat walk
	# but has its own complexion, uniform, stature and small delay.
	var m := Kit.new()
	var olive := Color("#60633d")
	var leather := Color("#463026")
	var dark := Color("#291f23")
	var skin := Color("#db956a")
	m.lathe(Vector3.ZERO, [Vector3(0.716, 0.176, 0.144), Vector3(1.196, 0.255, 0.151),
		Vector3(1.339, 0.158, 0.135)], 6, olive, 0.0)
	m.box(Vector3(0, 0.865, 0), Vector3(0.418, 0.071, 0.296), leather, 0.0)
	m.box(Vector3(0, 0.865, 0.163), Vector3(0.085, 0.054, 0.012), Color("#c19752"), 0.0)
	m.box(Vector3(0, 1.072, -0.174), Vector3(0.386, 0.354, 0.136), olive, 0.0)
	m.lathe(Vector3.ZERO, [Vector3(1.307, 0.113, 0.109), Vector3(1.44, 0.161, 0.153),
		Vector3(1.635, 0.159, 0.158)], 8, skin, 0.1)
	m.lathe(Vector3.ZERO, [Vector3(1.562, 0.207, 0.209), Vector3(1.622, 0.201, 0.197),
		Vector3(1.751, 0.103, 0.107)], 8, olive, 0.0)
	m.box(Vector3(0, 1.594, 0.179), Vector3(0.31, 0.026, 0.062), leather, 0.0)
	m.box(Vector3(0, 1.426, 0.147), Vector3(0.084, 0.016, 0.011), dark, 0.2)
	m.box(Vector3(0, 1.484, 0.147), Vector3(0.051, 0.038, 0.039), skin.darkened(0.21), 0.1)
	for s: int in [-1, 1]:
		var leg := 0.4 + s * 0.1
		var sleeve := 0.7 + s * 0.1
		m.box(Vector3(s * 0.065, 1.514, 0.146), Vector3(0.022, 0.041, 0.009), dark, 0.0)
		m.box(Vector3(s * 0.068, 1.539, 0.151), Vector3(0.077, 0.014, 0.012),
			dark, 0.0, Vector3(0, 0, 0.209 * s))
		m.box(Vector3(s * 0.146, 1.107, 0.126), Vector3(0.06, 0.462, 0.05),
			leather, 0.0, Vector3(0, 0.37 * s, 0))
		m.rod(Vector3(s * 0.235, 1.215, 0), Vector3(s * 0.306, 0.796, 0.077),
			0.103, olive, 0.069, sleeve, 5)
		m.box(Vector3(s * 0.301, 0.744, 0.101), Vector3(0.116, 0.155, 0.113), leather, sleeve)
		m.box(Vector3(s * 0.113, 0.493, 0), Vector3(0.186, 0.633, 0.199), olive, leg)
		m.box(Vector3(s * 0.113, 0.149, 0), Vector3(0.165, 0.209, 0.167), dark, leg)
		m.box(Vector3(s * 0.113, 0.064, 0.051), Vector3(0.173, 0.126, 0.294), dark, leg)
	m.box(Vector3(0.318, 0.668, 0.109), Vector3(0.092, 0.981, 0.112),
		dark, 0.8, Vector3(-0.371, 0, 0.287))
	m.box(Vector3(0.353, 0.557, 0.173), Vector3(0.119, 0.269, 0.135),
		leather.lightened(0.074), 0.8, Vector3(-0.371, 0, 0.287))
	var group := MultiMesh.new()
	group.transform_format = MultiMesh.TRANSFORM_3D
	group.use_custom_data = true
	group.use_colors = true
	var sample := m.build(self)
	group.mesh = sample.mesh
	sample.free()
	group.instance_count = FILES * ROWS
	for index in group.instance_count:
		group.set_instance_color(index, Color.WHITE)
		group.set_instance_custom_data(index, Color(fposmod(index * 0.613, 1.0),
			fposmod(index * 0.741, 1.0), fposmod(index * 0.319, 1.0), 0))
	multimesh = group
	cloth.shader = preload("res://scripts/gameplay/march/column.gdshader")
	material_override = cloth
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3(-9, -0.3, -24), Vector3(18, 4, 24))


func play(c: Direction, strength: float, salute: float) -> void:
	cloth.set_shader_parameter(&"beat", c.beat)
	cloth.set_shader_parameter(&"pace", strength)
	cloth.set_shader_parameter(&"call", c.ranks)
	cloth.set_shader_parameter(&"salute", salute)
	if c.exchange == _last_exchange and c.exchange not in JOIN and c.exchange not in BRANCH and c.exchange not in WIDE:
		return
	_last_exchange = c.exchange
	var width := FILES if c.exchange in WIDE else 9
	var rows := 4 + mini(8, floori(c.exchange / 3.0))
	if c.exchange >= 40:
		rows -= 2
	if c.exchange == 53:
		rows = 2
	multimesh.visible_instance_count = rows * width
	var p := c.progress
	for line in rows:
		for j in width:
			# Extra files follow the central nine in the instance buffer so widening
			# the procession keeps the same faces in the middle of the screen.
			var file := j - ((width - 1) >> 1)
			var index := line * 9 + file + 4
			if absi(file) > 4:
				index = rows * 9 + line * 4 + (file + 6 if file < 0 else file - 3)
			var shift := 0.292 * (1 - 2 * (line % 2))
			var x := file * 1.009 + shift
			var z := -3.878 - line * 1.385 + sin(17.38 * index) * 0.087
			var flank := mini(j, width - j - 1)
			var join := 0.0
			if width == FILES and flank < 2 and c.exchange - 1 not in WIDE:
				join = 1.0 - smoothstep(0, 0.171 + 0.012 * line, p)
				z -= 4.13 * join
			if c.exchange in JOIN and flank < 2 and line in [1, 2, 3]:
				var lag := line * 0.106 + 0.057 * (j % 2)
				join = 1.0 - smoothstep(lag, 0.566 + lag, p)
				if c.exchange in [3, 8, 11, 22, 25, 34, 47] and j < 2:
					join = 0.0
			var peel := 0.0
			if width == FILES and flank < 2 and c.exchange + 1 not in WIDE and c.exchange % 13 != 0:
				peel = smoothstep(0.863, 1.0, p)
				z -= 4.13 * peel
			if c.exchange in BRANCH and line in [0, 4, 5] and flank == 0:
				peel = smoothstep(0.18 + 0.033 * line, 0.702 + 0.036 * line, p)
			var turn := signf(x) * (sin(PI * peel) - sin(PI * join))
			x += (1.72 if width == FILES else 3.736) * signf(x) * (join + peel)
			z += 0.409 * sin(PI * (join + peel))
			var scale_y := 1.0 + 0.068 * sin(1.6241 * index)
			var size := Vector3(1.0 + 0.121 * cos(index), scale_y, 1.0)
			var pose := Basis(Vector3.UP, turn * 1.195).scaled_local(size)
			multimesh.set_instance_transform(index, Transform3D(pose, Vector3(x, 0, z)))
