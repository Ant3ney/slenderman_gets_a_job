extends Node3D

const Scenery := preload("res://scripts/gameplay/creed/scenery.gd")
const Blaze := preload("res://scripts/gameplay/passage/blaze.gd")
const Timeline := preload("res://scripts/gameplay/creed/timeline.gd")
const BLOCKS := 9
const BLOCK_SIZE := 8.0
const ARCADES := [2, 6, 12]

var _fronts: Array[Mesh] = []
var _rows: Array[MeshInstance3D] = []
var _haze: Array[MeshInstance3D] = []
var _fires: Array[Blaze] = []
var _residents: Array[MeshInstance3D] = []
var _fragments: MeshInstance3D
var _skyline: MeshInstance3D
var _hamper: MeshInstance3D
var _street := ShaderMaterial.new()
var _smoke := ShaderMaterial.new()
var _sun := ShaderMaterial.new()
var _rays := MeshInstance3D.new()
var _env := Environment.new()
var _sky := ProceduralSkyMaterial.new()
var _rim := DirectionalLight3D.new()
var _fill := DirectionalLight3D.new()
var _key := SpotLight3D.new()
var _bounce := OmniLight3D.new()
var _back := OmniLight3D.new()


func build() -> void:
	_street.shader = preload("res://scripts/gameplay/creed/street.gdshader")
	_smoke.shader = preload("res://scripts/gameplay/creed/smoke.gdshader")
	_sun.shader = preload("res://scripts/gameplay/creed/radiance.gdshader")
	var road := Scenery.new()
	road.quad(Vector3(-17, 0, -54), Vector3(-17, 0, 125), Vector3(17, 0, 125),
		Vector3(17, 0, -54), Color("#756674"), Scenery.STONE)
	_fixed(road)
	var belfry := Scenery.new()
	belfry.skyline()
	_skyline = _fixed(belfry)
	var basket := Scenery.new()
	basket.hamper()
	_hamper = _fixed(basket)
	_hamper.position = Vector3(-2.76, 0, 95.7)
	_hamper.rotation.y = -0.36
	var fragments := Scenery.new()
	fragments.fragments()
	_fragments = _fixed(fragments)
	for i in 4:
		var figure := Scenery.new().resident(self, i % 2 == 1)
		figure.scale = Vector3.ONE * (1.09 - (i % 3) * 0.082)
		_residents.append(figure)
	for z in [-4, 32, 52]:
		var line := Scenery.new()
		line.flags(Scenery.wall_x(z))
		_fixed(line).position.z = z
	_shopfronts()
	_lights()


func _fixed(set_mesh: Scenery) -> MeshInstance3D:
	var instance := set_mesh.build(self)
	instance.material_override = _street
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return instance


func _smoke_mesh() -> ArrayMesh:
	var mist := SurfaceTool.new()
	mist.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 8:
		var p := Vector3(-3.32, 3.63, 1.74) if i == 0 else Vector3((i % 4 - 1.5) * 1.7, 1.93, 1.5)
		for uv: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1),
				Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			mist.set_uv(uv)
			mist.set_uv2(Vector2(-2.58 if i == 0 else 2.17, i * 0.27))
			mist.add_vertex(p)
	var vapor := mist.commit()
	vapor.custom_aabb = AABB(Vector3(-6, 0, -1), Vector3(12, 13, 6))
	return vapor


func _shopfronts() -> void:
	var vapor := _smoke_mesh()
	for i in 5:
		var face := Scenery.new()
		if i == 4:
			face.arcade()
		else:
			face.frontage(i)
		var shop := _fixed(face)
		_fronts.append(shop.mesh)
		_rows.append(shop)
	for i in BLOCKS * 2:
		if i >= _rows.size():
			var shop := MeshInstance3D.new()
			shop.material_override = _street
			shop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(shop)
			_rows.append(shop)
		var plume := MeshInstance3D.new()
		plume.mesh = vapor
		plume.material_override = _smoke
		plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_rows[i].add_child(plume)
		_haze.append(plume)
		var flame := Blaze.new()
		flame.light_scale = 0.0
		_fires.append(flame)
		_rows[i].add_child(flame)
		flame.scale = Vector3(0.72, 0.91, 0.68)


func _lights() -> void:
	var curtain := QuadMesh.new()
	curtain.size = Vector2(87, 42)
	_rays.mesh = curtain
	_rays.material_override = _sun
	_rays.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_rays)
	var background := WorldEnvironment.new()
	background.environment = _env
	_env.background_mode = Environment.BG_SKY
	_env.sky = Sky.new()
	_sky.sun_angle_max = 0.0
	_sky.sky_curve = 0.49
	_env.sky.sky_material = _sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color("#bcbdf9")
	_env.fog_enabled = true
	_env.fog_mode = Environment.FOG_MODE_DEPTH
	_env.fog_depth_begin = 7.0
	_env.fog_depth_end = 81.0
	_env.fog_sky_affect = 0.07
	add_child(background)
	_rim.rotation_degrees = Vector3(-19, 147, 0)
	_fill.rotation_degrees = Vector3(-31, -26, 0)
	_fill.light_color = Color("#92aeff")
	_key.light_color = Color("#ffbd75")
	_key.spot_range = 15.7
	_key.spot_attenuation = 0.89
	_key.shadow_enabled = true
	_key.shadow_bias = 0.027
	_bounce.omni_range = 5.78
	_back.omni_range = 10.4
	for lamp in [_rim, _fill, _key, _bounce, _back]:
		add_child(lamp)


func _move_blocks(z: float, t: float, heat: float, reprise: bool) -> void:
	# Cycle a row only behind the skyline or beyond the camera rail.
	var start := floori(z / BLOCK_SIZE) - 6
	for i in _rows.size():
		var row := _rows[i]
		var block := start + posmod((i >> 1) - start, BLOCKS)
		var side := 1 if i % 2 == 0 else -1
		var center := block * BLOCK_SIZE
		var style := posmod(block + (1 if reprise else 0) + (2 if side < 0 else 0), 4)
		var arch := block in ARCADES
		row.mesh = _fronts[4 if arch else style]
		_haze[i].visible = not arch
		row.rotation.y = -side * PI / 2
		row.position = Vector3(side * Scenery.wall_x(center), 0, center)
		var roof := style == 3 or style == 1
		var fire := _fires[i]
		fire.position = Vector3(-1.15, 0.64, 0.53) if not roof else Vector3(0, 3.32, 0.81)
		var intensity := 0.85 + 0.14 * sin(block * 2.3 + side)
		fire.burn(t + block * 0.293 + side, heat * intensity if center < z + 12 and not arch else 0.0)
	_skyline.position.z = z - 38.0


func play(verse: int, progress: float, time: float, z: float, reduced_motion: bool,
		reduced_effects: bool) -> void:
	var t := 0.0 if reduced_motion else time
	var reprise := (verse >= 17 and verse <= 32) or verse in [Timeline.OUTRO, Timeline.BOW]
	var cue := verse - 16 if reprise else verse
	if verse == Timeline.OVERTURE:
		cue = Timeline.INTRO
	var scene := cue + progress
	var heat := smoothstep(3.98, 4.085, scene)
	var square := smoothstep(9.45, 13.5, scene)
	var waltz := smoothstep(2.5, 3.37, scene) - smoothstep(3.94, 4.51, scene)
	var solo := smoothstep(5.91, 6.14, scene) - smoothstep(6.86, 7.03, scene)
	solo += smoothstep(11.84, 12.12, scene) - smoothstep(12.77, 13.0, scene)
	var flare := 0.17 * smoothstep(13.74, 14.63, scene) + 0.83 * smoothstep(14.67, 15.13, scene)
	flare -= 0.69 * smoothstep(15.87, 16.59, scene)
	if verse in [Timeline.OUTRO, Timeline.INTERLUDE, Timeline.BOW]:
		var tail := 1.0 if verse == Timeline.OUTRO else progress
		square = 1.0 - tail
		flare = 0.31 * (1.0 - smoothstep(0.0, 0.54, tail))
		heat = 1.0 - 0.49 * tail
	var quiet := verse == Timeline.OUTRO
	var damage := smoothstep(4.0, 4.11, scene)
	if reduced_effects:
		flare = 0.0
		heat *= 0.55
	_street.set_shader_parameter(&"seconds", t)
	_street.set_shader_parameter(&"heat", heat)
	_street.set_shader_parameter(&"rise", square + waltz * 0.73)
	_street.set_shader_parameter(&"damage", damage)
	_street.set_shader_parameter(&"flare", flare)
	_street.set_shader_parameter(&"mark", z)
	_smoke.set_shader_parameter(&"seconds", t)
	_smoke.set_shader_parameter(&"heat", heat)
	_sun.set_shader_parameter(&"seconds", t)
	_sun.set_shader_parameter(&"flare", flare)
	_rays.visible = flare > 0.001
	_rays.position = Vector3(0, 7.41, z - 7.5)
	_hamper.visible = quiet and progress >= 0.43
	_move_blocks(z, t, heat, reprise)
	_fragments.visible = damage > 0.2
	_exits(cue, progress, reduced_motion)
	_illuminate(t, z, heat, square, flare, quiet, solo)


func _exits(cue: int, p: float, reduced_motion: bool) -> void:
	for i in _residents.size():
		var person := _residents[i]
		var step := (p - 0.09 * i) * 1.8
		person.visible = cue in [4, 10] and step >= 0.0 and step < 1.0
		if not person.visible:
			continue
		var side := 1 if i % 2 == 0 else -1
		var distance := 0.4 if reduced_motion else step
		var stride := sin(distance * 26.0 + i * 0.71)
		var center := 16.0 if cue == 4 else 48.0
		var z := center + 2.13 - i * 0.74 - distance * 1.66
		person.position = Vector3(side * lerpf(5.11, Scenery.wall_x(center) + 2.34, distance),
			0.05 * absf(stride), z)
		person.rotation.y = side * 1.83
		for j in 2:
			var leg := person.get_child(j) as Node3D
			leg.rotation.x = (1 - 2 * j) * stride * 0.79 - 0.19


func _illuminate(t: float, z: float, heat: float, square: float, flare: float,
		quiet: bool, solo: float) -> void:
	var flicker := 0.12 * sin(3.4 * t) + 0.069 * sin(5.92 * t)
	var glow := heat * (1.0 + flicker)
	var gold := Color("#ffbc55")
	_sky.sky_top_color = Color("#0b0b2f").lerp(Color("#281643"), heat)
	_sky.sky_horizon_color = Color("#48448c").lerp(Color("#9a3346"), heat).lerp(gold, square)
	_sky.ground_horizon_color = _sky.sky_horizon_color
	_env.ambient_light_energy = 0.14 + 0.026 * heat
	_env.fog_light_color = Color("#313277").lerp(Color("#75364e"), heat).lerp(gold, square * 0.54)
	_fill.light_energy = 0.29 + 0.14 * heat - 0.13 * solo
	_rim.light_color = Color("#8aaeff").lerp(Color("#b2a8ff"), heat).lerp(gold, square)
	_rim.light_energy = 0.75 + 0.76 * glow + 0.72 * square
	_key.position = Vector3(-3.81, 4.64 - 1.46 * heat, z + 4.55)
	_key.look_at(Vector3(0, 1.31, z - 0.72))
	_key.spot_angle = 28 + 13 * heat + 6 * square - 23 * solo
	_key.light_energy = 2.67 + 0.73 * glow + 0.53 * solo if not quiet else 1.72
	_bounce.position = Vector3(2.13, 0.67, z + 1.4)
	_bounce.light_color = Color("#9caaff").lerp(Color("#ffa664"), heat)
	_bounce.light_energy = 0.84 + glow * 0.28 - 0.42 * solo
	_back.position = Vector3(1.89 * sin(t * 0.6), 3.13, z - 5.64)
	_back.light_color = Color("#859aff").lerp(Color("#ff5521"), heat).lerp(gold, square)
	_back.light_energy = 0.74 + 1.59 * glow + 1.44 * flare
