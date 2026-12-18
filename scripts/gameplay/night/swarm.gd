extends Node3D

const Lurker := preload("res://scripts/gameplay/night/lurker.gd")
const Sheet := preload("res://scripts/gameplay/night/cue_sheet.gd")

# Each mark holds the recording time, ground x/z and crouch. The first scouts
# break cover, bolt, then cross their old stopping points on the next approach.
const TRAILS := [
	["alien", 0.65, [
		[57.39, 3.8, -9.2, 1], [62.28, 0.4, -8.5, 0.68], [67.61, -0.46, -6.87, 0.92],
		[70.7, -0.48, -6.76, 0.41], [71.92, 0.37, -8.9, 1], [73.28, 3.6, -9.2, 0.97],
		[80.0, 3.6, -9.2, 1], [83.55, 0.18, -8.4, 1], [90.27, -1.35, -5.38, 0.55],
		[99.46, -1.78, -3.53, 0.85], [105.28, -1.69, -3.31, 0.24],
		[106.82, -1.38, -6.55, 0.96], [115.5, -1.61, -4.1, 0.87],
		[125.67, -1.73, -2.39, 0.53], [134.35, -1.73, -2.35, 0.86],
		[146.73, -1.33, -1.66, 0.81], [155.53, -1.29, -1.64, 0.36],
		[166.8, -1.29, -1.35, 0.63], [178.68, -1.24, -1.15, 0.78],
	]],
	["grunt", 0.64, [
		[80.4, 1.96, -2.7, 1], [84.51, 0.55, -2.69, 0.91], [88, 0.28, -2.56, 0.34],
		[89.1, 1.94, -2.64, 1], [97, 1.94, -2.64, 1], [102.22, 0.23, -2.44, 0.72],
		[116.1, -0.2, -2.05, 0.43], [118.3, 0.35, -2.5, 0.98], [119.15, 1.95, -2.64, 1],
		[130.0, 1.95, -2.64, 1], [135.12, 0.28, -2.5, 0.85],
		[142, -0.22, -1.82, 0.46], [152.74, -0.34, -1.75, 0.91],
		[166.3, -0.21, -1.45, 0.72], [175.4, -0.19, -1.1, 1], [178.8, -0.16, -1.02, 0.85],
	]],
	["fox", 0.76, [
		[84.51, -3.95, -9.32, 0.92], [89.08, 0, -8.4, 0.66], [94.0, 0.51, -5.7, 0.32],
		[101.18, 0.5, -5.55, 0.84], [111.44, -0.12, -3.87, 0.39],
		[117.84, -0.44, -3.46, 0.12], [129, -0.55, -3.32, 0.76],
		[138.2, -0.74, -2.98, 0.36], [161.9, -0.65, -2.73, 0.13], [176.18, -0.75, -2.33, 0.04],
	]],
	["flesher", 0.72, [
		[94.14, 3.9, -9.05, 0.77], [98.4, 0.23, -8.5, 0.4], [105.28, -0.42, -6.29, 0.45],
		[112.9, -0.74, -5.68, 0.96], [120.04, -0.74, -4.66, 0.46],
		[132.1, -1.57, -3.75, 0.83], [141.4, -1.68, -3.23, 0.13],
		[163, -1.63, -3.02, 0.52], [177.65, -1.74, -2.44, 0.16],
	]],
	["bunker", 0.71, [
		[101.48, 2.03, -3.95, 1], [108.2, 0.99, -3.81, 0.6],
		[113.78, 1.09, -3.79, 0.81], [122.96, 0.69, -3.35, 0.58],
		[134.35, 0.59, -3.43, 0.24], [139.58, 0.45, -3.17, 0.9],
		[146.94, 0.35, -2.44, 0.38], [157.7, 0.25, -2.19, 0.92],
		[167.5, 0.31, -1.86, 0.36], [178.8, 0.38, -1.5, 0.14],
	]],
	["clown", 0.83, [
		[107.1, -3.95, -9.28, 1], [111.16, -0.46, -8.4, 0.94],
		[117.37, 0.33, -6.16, 0.28], [125.89, 0.28, -4.99, 0.02],
		[129.1, 0.1, -4.86, 0.68], [139.85, -0.13, -4.13, 0.12],
		[149.85, -0.12, -4.02, 0.4], [161.52, -0.18, -3.71, 0.05],
		[167, -0.17, -3.72, 0.53], [176.64, -0.2, -3.41, 0.0],
	]],
	["growth", 0.71, [
		[113.5, 3.96, -9.23, 1], [117.22, 0.18, -8.45, 0.56], [121.55, -1.27, -6.57, 0.23],
		[122.91, -0.05, -8.76, 1], [124.12, -3.9, -9.12, 0.85], [131, -3.9, -9.12, 0.85],
		[136, -0.4, -8.44, 0.97], [143.66, -1.73, -6.66, 0.66],
		[158.1, -1.82, -5.66, 0.43], [174.61, -1.68, -4.83, 0.08],
	]],
	["rabbit", 0.8, [
		[120.1, 2.02, -4.99, 0.98], [127.31, 1.24, -4.87, 0.76],
		[131.82, 1.19, -4.86, 0.08], [144.25, 1.14, -4.31, 0.68],
		[154.3, 1.13, -4.18, 0.04], [167, 0.94, -3.93, 0.59], [178.2, 0.92, -3.61, 0.0],
	]],
	["diver", 0.89, [
		[121.8, 3.95, -9.3, 0.83], [127, -0.41, -8.38, 0.47], [133.1, -1.31, -5.88, 0.09],
		[147.1, -1.02, -4.76, 0.39], [164, -1.1, -4.36, 0.16], [177.2, -1.18, -3.71, 0.01],
	]],
	["brute", 0.96, [
		[127.33, -4.15, -9.3, 1], [131.3, -0.4, -8.64, 0.38], [138.07, 0.23, -6.38, 0.23],
		[145.12, 0.56, -5.48, 0.35], [160.19, 0.6, -5.1, 0.09], [178.18, 0.39, -4.75, 0],
	]],
	["chick", 0.77, [
		[140.05, 2.02, -3.05, 0.84], [143.79, 1.53, -3.12, 0.26],
		[145.4, 2.0, -3.05, 0.99], [156, 2.0, -3.05, 0.92], [161.3, 1.43, -2.91, 0.88], [169, 0.61, -2.71, 0.37],
		[177.2, 0.43, -2.51, 0.0],
	]],
	# On the bakery wall, local x runs down from the eaves.
	["thorn", 0.69, [
		[128.94, -4.64, -6.78, 1], [132.04, -2.33, -6.54, 0.34],
		[138.45, -1.94, -4.36, 0.78], [142.39, -2.09, -3.53, 0.22],
		[144.51, -1.94, -3.42, 0.25], [145.84, -3.86, -5.56, 0.9],
		[147.85, -3.62, -5.46, 0.96], [156.46, -2.16, -3.78, 0.28],
		[165.18, -2.07, -2.47, 0.71], [169.2, -2.08, -2.39, 0.42],
		[174.67, -1.94, -1.59, 0.76], [178.76, -2.03, -1.26, 0.23],
	]],
	["conductor", 0.98, [
		[152.8, -3.94, -9.16, 0.8], [157.52, -0.06, -8.64, 0.9],
		[165.74, 0.65, -6.61, 0.6], [170.24, 0.87, -6.26, 0.41], [178.8, 0.25, -5.98, 0.0],
	]],
]

var pack: Array[Lurker] = []
var _paths: Array[Array] = []
var _shade := ShaderMaterial.new()
var _target: Vector3
var _end := 0.0


func _ready() -> void:
	_shade.shader = preload("res://scripts/gameplay/night/undercover.gdshader")
	for i in TRAILS.size():
		var trail: Array = TRAILS[i]
		var monster := Lurker.new(trail[0])
		monster.scale = Vector3.ONE * trail[1]
		pack.append(monster)
		if monster.role == "thorn":
			var wall := Node3D.new()
			wall.position.x = -2.26
			wall.rotation.z = -PI * 0.5
			add_child(wall)
			wall.add_child(monster)
		else:
			add_child(monster)
		var marks: Array = trail[2].duplicate()
		_depart(marks, i)
		_paths.append(marks)
		_end = maxf(_end, marks[-1][0])
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh.material_override = _shade


func _depart(marks: Array, i: int) -> void:
	# Scatter from the back first. Clear the corner before Freddy rounds it.
	var last: Array = marks[-1]
	var start := Sheet.VOCAL_END + (TRAILS.size() - i - 1) * 0.11
	marks.append([start, last[1], last[2], last[3]])
	var role: String = TRAILS[i][0]
	if role == "thorn":
		marks.append([start + 1.52, -5.96, -3.08, 0.85])
	elif role in ["grunt", "bunker", "chick"]:
		if role == "grunt":
			marks.append([start + 0.87, 0.3, -2.7, 1])
		marks.append([start + 1.68, 1.94, -3.22 - i * 0.15, 1])
		marks.append([start + 4.46, 1.69, -7.09, 0.88])
	else:
		var side := -1 if last[1] < 0 else 1
		var sprint := (8.5 + float(last[2])) * 0.45
		marks.append([start + sprint * 0.66, side * 1.16, lerpf(last[2], -8.61, 0.66), 0.78])
		marks.append([start + sprint, side * 0.37, -8.65, 0.63])
		marks.append([start + sprint + 1.52, side * 4.25, -9.22, 0.68])


func play(t: float, target: Vector3) -> void:
	visible = t >= _paths[0][0][0] and t < _end
	if not visible:
		return
	_target = target
	var heat := smoothstep(78, 145, t) + 0.59 * smoothstep(160, 178, t)
	heat *= 1.0 - smoothstep(Sheet.VOCAL_END, Sheet.VOCAL_END + 4.25, t)
	_shade.set_shader_parameter(&"heat", heat)
	_shade.set_shader_parameter(&"seconds", 0.0 if GamePrefs.reduced_effects or GamePrefs.reduced_motion else t)
	for i in pack.size():
		var marks := _paths[i]
		var actor := pack[i]
		actor.visible = t >= marks[0][0] and t < marks[-1][0]
		if actor.visible:
			_stalk(actor, marks, i, t)


func _stalk(actor: Lurker, marks: Array, index: int, t: float) -> void:
	var gait := 0.0
	for i in range(1, marks.size()):
		var a: Array = marks[i - 1]
		var b: Array = marks[i]
		var start := Vector3(a[1], 0, a[2])
		var travel := Vector3(b[1], 0, b[2]) - start
		var seconds: float = b[0] - a[0]
		var pace := travel.length() / seconds
		var run := smoothstep(0.55, 1.8, pace)
		var stride := actor.scale.x * (0.57 + 0.25 * run)
		if t >= b[0]:
			gait += travel.length() / stride
			continue
		var u := (t - float(a[0])) / seconds
		var weight := smoothstep(0, 1, u)
		var pos := start + travel * weight
		var watch := atan2(-pos.x, 0.22 - pos.z)
		if actor.role == "thorn":
			watch = atan2(-pos.x - 1.65, 0.1 - pos.z)
		var moving := smoothstep(0, 0.24, u) - smoothstep(0.77, 1, u)
		var heading := atan2(travel.x, travel.z)
		var yaw := lerp_angle(watch, heading, moving * (0.32 + run * 0.68))
		if a[0] >= Sheet.VOCAL_END:
			var from := watch
			if marks[i - 2][0] >= Sheet.VOCAL_END:
				var last: Array = marks[i - 2]
				from = atan2(a[1] - last[1], a[2] - last[2])
			yaw = lerp_angle(from, heading, smoothstep(0, 0.29, u))
		gait += travel.length() * weight / stride
		var speed := clampf(pace * moving * 0.64, 0, 1)
		var low := lerpf(a[3], b[3], weight)
		actor.creep(t, pos, rad_to_deg(yaw), gait, speed, low, index, _target)
		return
