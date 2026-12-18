extends Node3D

const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const Worker := preload("res://scripts/gameplay/bakery/worker.gd")
const Sheet := preload("res://scripts/gameplay/confrontation/cue_sheet.gd")

# Each pair sweeps behind the shoulders. The lower hooks never pass through
# the counter plane or reach across to the Accuser.
const CURVES := [
	[Vector3(0.32, 0.20, -0.31), Vector3(0.64, 0.49, -0.38),
		Vector3(0.73, 0.93, -0.44), Vector3(1.08, 1.36, -0.51),
		Vector3(1.55, 1.35, -0.53), Vector3(1.84, 1.10, -0.54)],
	[Vector3(0.35, 0.05, -0.32), Vector3(0.75, 0.04, -0.55),
		Vector3(1.33, 0.40, -0.67), Vector3(1.92, 0.51, -0.92),
		Vector3(2.40, 0.85, -1.02), Vector3(2.54, 1.31, -1.02)],
	[Vector3(0.31, -0.13, -0.33), Vector3(0.74, -0.48, -0.73),
		Vector3(1.14, -0.58, -0.94), Vector3(1.60, -0.38, -1.19),
		Vector3(1.78, -0.02, -1.39), Vector3(1.72, 0.27, -1.55)],
]

var _links: Array[MeshInstance3D] = []


func _init() -> void:
	for i in 6:
		var tube := Kit.new()
		var r := 0.119 - 0.017 * i
		tube.lathe(Vector3.ZERO, [Vector3(-0.09, r * 0.88, r * 0.88), Vector3(0.1, r, r),
			Vector3(1.04, r - 0.017, r - 0.017)], 7, Color("#161321"), Kit.PLAIN,
			Vector3(PI / 2, 0, 0))
		var link := tube.build(self)
		_links.append(link)
	for i in 30:
		var link := MeshInstance3D.new()
		link.mesh = _links[i % 6].mesh
		add_child(link)
		_links.append(link)


func frame(host: Worker, q: int, p: float, t: float) -> void:
	visible = q >= 20 and q <= 26
	if not visible:
		return
	var fold := smoothstep(26.08, 26.87, q + p)
	var yaw := Basis(Vector3.UP, 0.58)
	for arm in 6:
		var side := -1.0 if arm % 2 == 0 else 1.0
		var row := arm >> 1
		var start: float = Sheet.STARTS[20 if row == 0 else 22] + (arm % 4) * 0.26
		if row == 2:
			start = Sheet.SECOND[22] + (arm % 2) * 0.26
		var length := smoothstep(start, start + 1.08, t) * (1.0 - fold)
		if row == 0:
			length *= 0.75 + 0.25 * smoothstep(22, 22.4, q + p)
		var root := host.chest.to_global(Vector3(0.095 * side, 0.76 - row * 0.16, -0.09))
		var previous := root
		for k in 6:
			var link := _links[arm * 6 + k]
			link.visible = length > 0.012
			if not link.visible:
				continue
			var u := (k + 1.0) / 6.0
			var wave := t * (1.42 + 0.12 * arm) - 3.5 * u + 2.74 * arm
			var offset: Vector3 = CURVES[row][k]
			offset += u * Vector3(0.20 * cos(wave), 0.25 * sin(wave), 0.19 * cos(0.88 * wave))
			offset.x *= side
			offset = yaw * offset
			offset.z = minf(-0.67 * u, offset.z)
			var point := root + offset * length
			var d := point - previous
			link.position = previous
			link.basis = Basis.looking_at(-d, Vector3.BACK).scaled_local(
				Vector3(sqrt(length), sqrt(length), d.length()))
			previous = point
