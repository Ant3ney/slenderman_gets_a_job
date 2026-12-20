extends Control

const Score := preload("res://scripts/gameplay/ruth/ruth_score.gd")
const Audio := preload("res://scripts/gameplay/ruth/ruth_audio.gd")
const Theatre := preload("res://scripts/gameplay/ruth/theatre.gd")
const Company := preload("res://scripts/gameplay/ruth/company.gd")
const Audience := preload("res://scripts/gameplay/ruth/audience.gd")
const Shots := preload("res://scripts/gameplay/ruth/camera.gd")
const PRE := [-5.0, -4.0, -3.0, -2.0, -1.5, -1.0, 0.0]
const OUT := [37.0, 38.0, 38.32, 38.64, 39.0, 40.0]

var shop := Theatre.new()
var company := Company.new()
var audience := Audience.new()
var _view: SubViewport
var _marks := PackedFloat64Array([0.0])
var q := -5.0
var _opening_length := 0.0
var _footprint: MeshInstance3D


func build() -> void:
	_view = shop.screen(self)
	if OS.has_feature("web"):
		_view.size = Vector2i(960, 540)
		shop.sun.shadow_enabled = false
	shop.build()
	company.build(shop)
	shop.add_child(audience)
	if not shop.sun.shadow_enabled:
		_contact_shadows()
	for duration: float in Audio.PRE_TIMES:
		_opening_length += duration
	for line: Array in Score.LINES:
		_marks.append(line[0])
	for start: float in Score.CODA:
		_marks.append(start)
	_marks.append(Score.DURATION)


func dialogue(out: bool, i: int, elapsed: float) -> float:
	var times := Audio.OUT_TIMES if out else Audio.PRE_TIMES
	var lines := Audio.OUT if out else Audio.PRE
	var cues := OUT if out else PRE
	var time := elapsed
	for j in i:
		time += times[j]
	q = lerpf(cues[i], cues[i + 1], clampf(elapsed / times[i], 0, 1))
	var mouth := _level(lines[i][4], elapsed) if lines.has(i) else 0.0
	var t := Score.DURATION + time if out else time - _opening_length
	_frame(t, t, mouth)
	return time


# On Web, drawing the whole company into a second directional shadow pass
# costs more than the finale itself. Share one soft footprint across the cast.
func _contact_shadows() -> void:
	var texture := GradientTexture2D.new()
	texture.gradient = Gradient.new()
	texture.gradient.colors = PackedColorArray([Color(0.07, 0.03, 0.05, 0.65), Color(0.07, 0.03, 0.05, 0)])
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(0.5, 1)
	var shade := StandardMaterial3D.new()
	shade.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shade.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shade.albedo_texture = texture
	var plane := PlaneMesh.new()
	plane.size = Vector2(1.18, 0.91)
	plane.material = shade
	for actor: Theatre.Worker in shop.actors.values() + audience.residents:
		var contact := MeshInstance3D.new()
		contact.mesh = plane
		contact.position.y = 0.009
		actor.add_child(contact)
		if actor.tall:
			_footprint = contact


static func _level(envelope: String, seconds: float) -> float:
	var sample := floori(seconds * 20.0)
	if sample < 0 or sample >= envelope.length():
		return 0.0
	return (envelope.unicode_at(sample) - 48) / 9.0


func perform(seconds: float) -> int:
	var t := clampf(seconds, 0, Score.DURATION)
	# One continuous coordinate across the pickup, 30 lines and six orchestral cues.
	var i := clampi(_marks.bsearch(t, false) - 1, 0, _marks.size() - 2)
	q = i + inverse_lerp(_marks[i], _marks[i + 1], t)
	var line := i - 1
	if line >= Score.LINES.size() or (line >= 0 and t >= Score.LINES[line][1]):
		line = -1
	var b := clampi(Score.BEATS.bsearch(t, false) - 1, 0, Score.BEATS.size() - 2)
	var beat := b + inverse_lerp(Score.BEATS[b], Score.BEATS[b + 1], t)
	_frame(t, beat, _level(Score.VOICE, t) if line >= 0 else 0.0)
	return line


func _frame(t: float, beat: float, mouth: float) -> void:
	shop.reset()
	company.play(q, t, beat, mouth)
	audience.play(shop, q, t, beat, mouth)
	if _footprint:
		_footprint.visible = audience.lift < 0.01
	company.bench()
	Shots.frame(shop, q, audience, t, beat)
	shop.light(q, t, beat)
	_view.render_target_update_mode = SubViewport.UPDATE_ONCE
