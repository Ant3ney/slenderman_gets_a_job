extends Node3D

const Direction := preload("res://scripts/gameplay/march/direction.gd")
const Timeline := preload("res://scripts/gameplay/march/timeline.gd")
const Creed := preload("res://scripts/gameplay/creed/town.gd")
const Props := preload("res://scripts/gameplay/march/properties.gd")
const Scenery := preload("res://scripts/gameplay/creed/scenery.gd")
const Encounters := preload("res://scripts/gameplay/march/encounters.gd")
const Neighbors := preload("res://scripts/gameplay/march/neighbors.gd")

var district := Creed.new()
var people := Neighbors.new()
var encounters := Encounters.new()
var _dawn := ShaderMaterial.new()
var _ash := MeshInstance3D.new()
var _portal := Node3D.new()
var _doorway: MeshInstance3D
var _bracket: MeshInstance3D
var _shelters: Array[float] = []
var _lamp_z := Timeline.floor_z(45)
var _sign: MeshInstance3D
var _fallen: MeshInstance3D
var _ledge: MeshInstance3D
var _wrecks: Array[MeshInstance3D] = []


func build() -> void:
	add_child(district)
	district._street.shader = preload("res://scripts/gameplay/creed/street.gdshader")
	district._street.set_shader_parameter(&"damage", 1.0)
	district._smoke.shader = preload("res://scripts/gameplay/creed/smoke.gdshader")
	district._shopfronts()
	district._lights()
	district._rays.hide()
	district._env.fog_depth_end = 86.0
	district._env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	_dawn.shader = preload("res://scripts/gameplay/march/daybreak.gdshader")
	district._env.sky.sky_material = _dawn
	var road := Scenery.new()
	road.quad(Vector3(-17, 0, -93), Vector3(-17, 0, 306), Vector3(17, 0, 306),
		Vector3(17, 0, -93), Color("#6c6371"), Scenery.STONE)
	district._fixed(road)
	var belfry := Scenery.new()
	belfry.skyline()
	district._skyline = district._fixed(belfry)
	district._skyline.position.x = 3.76
	var overturned := Scenery.new()
	overturned.hamper()
	district._hamper = district._fixed(overturned)
	district._hamper.rotation.y = -0.36
	# Use the same frontage widths as the preceding street. Broken faces
	# share the sill heights so rows can pass from one facade to another.
	for style in [1, 3]:
		var damaged := Props.new()
		damaged.frontage(style)
		var shell := district._fixed(damaged)
		district._fronts.append(shell.mesh)
		shell.free()
	for stop in [6, 19, 35]:
		_shelters.append(Timeline.floor_z(stop))
	_cinders()
	_debris()
	add_child(people)
	people.build()
	add_child(encounters)
	encounters.build()


func _cinders() -> void:
	var dust := SurfaceTool.new()
	dust.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 131:
		var side := 1 if i % 2 else -1
		var point := Vector3(side * (4.21 + 1.79 * sin(i * 31.91)), 0, -0.0761 * i)
		for uv: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1)]:
			dust.set_uv(uv)
			dust.add_vertex(point)
	_ash.mesh = dust.commit()
	_ash.custom_aabb = AABB(Vector3(-8, 0, -11), Vector3(16, 7, 11))
	_ash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var soot := ShaderMaterial.new()
	soot.shader = preload("res://scripts/gameplay/march/ash.gdshader")
	_ash.material_override = soot
	add_child(_ash)


func _debris() -> void:
	var chips := Scenery.new()
	chips.fragments()
	var rubble := district._fixed(chips)
	for i in 4:
		var heap := rubble if i == 0 else rubble.duplicate() as MeshInstance3D
		if i != 0:
			district.add_child(heap)
		heap.position.z = -96.0 + 113.0 * i
		_wrecks.append(heap)
	var clockwork := Props.new()
	clockwork.marquee()
	_sign = clockwork.build(self)
	_fallen = _sign.duplicate() as MeshInstance3D
	add_child(_fallen)
	_fallen.rotation = Vector3(-PI / 2, -0.16, 0)
	_fallen.scale = Vector3(0.61, 0.37, 0.36)
	var timber := Props.new()
	timber.ledge()
	_ledge = timber.build(self)
	var brace := Props.new()
	brace.rod(Vector3(-6.8, 1.19, 0), Vector3(0.51, 1.19, 0), 0.066, Props.IRON)
	brace.rod(Vector3(-6.8, -1.37, 0), Vector3(-1.22, 1.19, 0), 0.063, Props.IRON)
	brace.rod(Vector3(-0.46, 1.19, 0), Vector3(-0.46, 0.54, 0.51), 0.039, Props.IRON)
	_bracket = brace.build(self)
	var entry := Props.new()
	entry.box(Vector3(0, 1.33, 0), Vector3(1.53, 2.55, 0.04), Color("#e6a960"), Props.GLOW)
	entry.box(Vector3(0, 2.71, -0.29), Vector3(1.91, 0.17, 0.97), Props.BEAM, Props.WOOD)
	entry.box(Vector3(0, -0.034, -0.18), Vector3(2.07, 0.18, 1.26), Props.SLATE, Props.STONE)
	for side: int in [-1, 1]:
		entry.box(Vector3(0.84 * side, 1.33, -0.29), Vector3(0.18, 2.69, 0.97), Props.BEAM, Props.WOOD)
	_doorway = district._fixed(entry)
	_doorway.position = Vector3(-7.83, 0.28, 253.64)
	_doorway.rotation.y = PI * 0.5
	var door := Props.new()
	door.box(Vector3(0, 1.33, 0), Vector3(1.52, 2.56, 0.14), Props.WOODWORK, Props.WOOD)
	for y in [0.33, 1.37, 2.37]:
		door.box(Vector3(0, y, 0.09), Vector3(1.56, 0.13, 0.09), Props.BEAM, Props.WOOD)
	door.oval(Vector3(0.62, 1.32, 0.14), Vector3.ONE * 0.075, Props.BRASS, 6)
	door.build(_portal, Vector3(-0.76, 0, 0))
	add_child(_portal)


func play(cue: Direction) -> void:
	var q := cue.exchange
	var scene := q + cue.progress
	var anchor := Timeline.floor_z(q) if q > 0 and q < 53 else cue.z
	if cue.dialogue == 23:
		anchor -= 14 * cue.phase
	var z := anchor if q == 53 else cue.z
	var t := 0.0 if cue.reduced_motion else cue.time
	var fire := 0.54 + 0.38 * smoothstep(0.44, 2.4, scene) - 0.32 * smoothstep(20, 34, scene)
	fire *= 1.0 - smoothstep(37.48, 43.29, scene)
	if cue.reduced_effects:
		fire *= 0.6
	var blue := smoothstep(31.52, 40.0, scene)
	var dawn := smoothstep(40.0, 51.9, scene)
	_avenue(z, t, fire)
	_lighting(z, t, fire, blue, dawn)
	_scenery(cue, z, t)
	people.play(cue, anchor)
	encounters.play(cue, anchor)


func _avenue(z: float, t: float, fire: float) -> void:
	var soot := _ash.material_override as ShaderMaterial
	soot.set_shader_parameter(&"seconds", t)
	soot.set_shader_parameter(&"heat", fire)
	_ash.position.z = z
	var street := district._street
	street.set_shader_parameter(&"seconds", t)
	street.set_shader_parameter(&"heat", fire)
	street.set_shader_parameter(&"mark", z)
	district._smoke.set_shader_parameter(&"seconds", t)
	district._smoke.set_shader_parameter(&"heat", 0.15 + 0.64 * fire)
	district._skyline.position.z = z - 38.0
	for heap in _wrecks:
		heap.visible = heap.position.z < z + 24 and heap.position.z > z - 151
	var start := floori(z / Creed.BLOCK_SIZE) - 6
	for i in district._rows.size():
		var block := start + posmod((i >> 1) - start, Creed.BLOCKS)
		var side := 1 if i % 2 == 0 else -1
		var center := block * Creed.BLOCK_SIZE
		var width := lerpf(11.34, 8.61, smoothstep(4, 28, center))
		width += 1.81 * smoothstep(0.31, 0.89, cos(center * 0.069)) * smoothstep(33, 53, center)
		var row := district._rows[i]
		var style := posmod(block + 1 + (2 if side < 0 else 0), 4)
		var arch := posmod(block, 6) == 0
		var broken := center > 8 and (posmod(block + side, 3) == 0 or absf(center - _lamp_z) < 4)
		var front := (5 + int(side > 0)) if broken else style
		row.mesh = district._fronts[4 if arch else front]
		row.rotation.y = -side * PI / 2
		row.position = Vector3(side * width, 0, center)
		district._haze[i].visible = not arch and not broken
		var flame := district._fires[i]
		var roof := (style == 3 or style == 1) and not broken
		flame.position = Vector3(0, 3.32, 0.81) if roof else Vector3(-1.15, 0.64, 0.53)
		var level := fire * (0.84 + 0.15 * sin(block * 2.3 + side))
		if side > 0 and not roof:
			for stop in _shelters:
				if absf(center - stop) < 8.45:
					level = 0
		flame.burn(t + block * 0.293 + side, level if not arch and center < z + 10 else 0.0)


func _scenery(cue: Direction, z: float, t: float) -> void:
	var q := cue.exchange
	_ash.visible = not cue.reduced_effects
	district._hamper.visible = q == 0 or cue.dialogue == 23
	district._hamper.position = Vector3(-4.93, 0, z + 0.57) if cue.dialogue == 23 else Vector3(-2.76, 0, -0.3)
	_ledge.visible = q in [21, 25]
	_ledge.position.z = z - 2.6
	_fallen.position = Vector3(0.05, 0.038, Timeline.floor_z(15) + 0.39)
	_fallen.visible = absf(z - _fallen.position.z) < 14.0
	_sign.visible = q == 0 or q in [35, 36, 37]
	var fall := smoothstep(36.17, 36.69, q + cue.progress)
	var swing := 0.074 * sin(t * 2.18)
	_bracket.visible = _sign.visible
	_bracket.position = Vector3(-4.73, 3.16, -4.47 if q == 0 else Timeline.floor_z(36) - 7.52)
	_sign.position = _bracket.position - Vector3.UP * 2.96 * fall
	_sign.rotation = Vector3(1.52 * fall, 0.81, -0.28 + swing - 0.59 * fall)
	_doorway.visible = z >= 234
	_portal.visible = _doorway.visible
	_portal.position = _doorway.position + Vector3(0.111, 0, -0.76)
	_portal.rotation.y = PI / 2 + 1.16 * smoothstep(13.2, 14.03, cue.dialogue + cue.phase)


func _lighting(z: float, t: float, fire: float, blue: float, dawn: float) -> void:
	_dawn.set_shader_parameter(&"blue", blue)
	_dawn.set_shader_parameter(&"sunrise", dawn)
	var pulse := 0.094 * sin(3.71 * t) + 0.069 * sin(5.92 * t)
	var glow := fire * (1.0 + pulse)
	var gold := Color("#ffce7d")
	district._env.fog_light_color = Color("#572f56").lerp(Color("#707798"), blue).lerp(Color("#edb18c"), dawn)
	district._env.ambient_light_energy = 0.134 + 0.127 * blue + 0.108 * dawn
	district._fill.light_color = Color("#a8bdff").lerp(Color("#ffddd1"), dawn)
	district._fill.light_energy = 0.349 + 0.096 * blue + 0.094 * dawn
	district._rim.light_color = Color("#a5aeff").lerp(Color("#ff9d55"), fire * 0.78).lerp(gold, dawn)
	district._rim.light_energy = 0.76 + 0.71 * glow + 0.417 * dawn
	district._rim.rotation_degrees = Vector3(-24 - 11 * dawn, 147, 0)
	var light_mark := maxf(-2.77, z)
	district._key.position = Vector3(-3.95, 4.15 + dawn * 1.23, light_mark + 3.91)
	district._key.look_at(Vector3(0, 1.33, light_mark - 0.18))
	district._key.spot_angle = 46.0
	district._key.light_color = Color("#ffb671").lerp(Color("#ffe1c2"), blue)
	district._key.light_energy = 2.56 + 0.73 * glow - 0.82 * dawn
	district._bounce.position = Vector3(2.54, 1.41, light_mark + 2.46)
	district._bounce.light_color = Color("#ffa365").lerp(Color("#acceff"), blue)
	district._bounce.light_energy = 0.53 + 0.48 * glow - 0.32 * dawn
	district._back.position = Vector3(2.76, 3.52, light_mark - 4.67)
	district._back.light_color = Color("#ff772c").lerp(Color("#ffce92"), blue)
	district._back.light_energy = 0.52 + 1.52 * glow + 0.63 * dawn
