extends Control

const Sheet := preload("res://scripts/gameplay/tribunal/cue_sheet.gd")
const LipSync := preload("res://scripts/gameplay/tribunal/lip_sync.gd")
const Cast := preload("res://scripts/gameplay/tribunal/company.gd")
const Camera := preload("res://scripts/gameplay/tribunal/camera.gd")
const Baker := preload("res://scripts/gameplay/passage/baker.gd")
const Woodland := preload("res://scripts/gameplay/passage/woodland.gd")
const Prelude := preload("res://scripts/gameplay/tribunal/prelude.gd")
const PRELUDE := ["r15", "window", "street", "pizza", "dining", "monitors", "s15", "s22"]

# Keep the storyboard names as the shot list. Lines without a cut continue the move.
const SHOTS := {
	"F01.0": "r15",
	"F02.0": "window",
	"F03.0": "street",
	"F04.0": "pizza",
	"F05.0": "dining",
	"F06.0": "monitors",
	"F07.0": "asleep",
	"F08.0": "asleep",
	"F09.1": "solo",
	"F09.3": "dining",
	"F09.4": "pride",
	"F10.1": "respect",
	"F10.3": "s06",
	"F11.1": "s15",
	"F11.4": "bow",
	"F11.6": "reproach",
	"F12.1": "respect",
	"F12.4": "reproach",
	"F13.1": "creed",
	"F14.1": "doubt",
	"F14.4": "r15",
	"F14.5": "s22",
	"F14.6": "turn",
	"F15.1": "summon",
	"F15.2": "descent",
	"F15.3": "ascent",
	"F16.4": "threshold",
	"F16.5": "amnesia",
	"F16.6": "landing",
	"F17.1": "duet",
	"F17.4": "grin",
	"F18.1": "teeth",
	"F18.3": "clown",
	"F19.4": "counter",
	"F20.1": "soma",
	"F20.2": "alien",
	"F20.3": "challenge",
	"F20.4": "exchange",
	"F20.6": "await",
	"F21.1": "answer",
	"F21.4": "skeptics",
	"F22.1": "demand",
	"F22.3": "address",
	"F22.4": "soma",
	"F22.5": "amnesia",
	"F22.6": "address",
	"F23.1": "band",
	"F23.2": "united",
	"F23.5": "teeth",
	"F23.6": "united",
	"F24.1": "judgment",
	"F24.3": "s22",
	"F24.4": "judgment",
	"F25.1": "chorus",
	"F26.4": "formation",
	"F27.1": "refuse",
	"F28.4": "diagonal",
	"F29.1": "oath",
	"F30.4": "crimson",
	"F30.6": "crimson",
	"F31.0": "crimson",
}

var shot := ""
var cast := Cast.new()
var band := cast.band
var company := cast.company
var camera := Camera.new()
var _screen := SubViewport.new()
var _lens := ShaderMaterial.new()
var _forest := Woodland.new()
var _past := Baker.new(true, false)
var _prelude := Prelude.new()
var _sheet: Sheet
var _starts := PackedFloat64Array()
var _cuts := PackedStringArray()
var _turns := PackedFloat64Array()
var _end: float
var _singers := 0
var _mouth_opening := 0.0


func setup(sheet: Sheet) -> void:
	_sheet = sheet
	for cue in sheet.cues:
		if cue.cue_id in SHOTS:
			_starts.append(cue.verified_start_seconds)
			_cuts.append(SHOTS[cue.cue_id])
		if cue.shot_id == 8:
			_starts.append(Sheet.LEAD_WAKES_SECONDS)
			_cuts.append("first_light")
	_end = sheet.cues.back().shot_end
	_turns.resize(_cuts.size() + 1)
	for i in range(1, _cuts.size()):
		if _cuts[i - 1] in PRELUDE or _cuts[i - 1] == "s06":
			continue
		var next := _starts[i + 1] if i + 1 < _starts.size() else _end
		var limit := 0.45 * minf(_starts[i] - _starts[i - 1], next - _starts[i])
		_turns[i] = minf(Camera.LEAD.get(_cuts[i], 0.0), limit)
	_screen.size = Vector2i(BakeryUI.STAGE.size)
	_screen.own_world_3d = true
	_screen.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_screen)
	_screen.add_child(camera)
	_screen.add_child(cast)
	_screen.add_child(_forest)
	_forest.add_child(_past)
	_screen.add_child(_prelude)
	camera.current = true
	var image := TextureRect.new()
	image.texture = _screen.get_texture()
	_lens.shader = preload("res://scripts/gameplay/tribunal/projection.gdshader")
	image.material = _lens
	image.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(image)


func present(seconds: float, reduced: bool) -> void:
	var index := maxi(_starts.bsearch(seconds, false) - 1, 0)
	var end := _starts[index + 1] if index + 1 < _starts.size() else _end
	shot = _cuts[index]
	var t := lerpf(_starts[index], end, 0.64) if reduced else seconds
	var u := smoothstep(_starts[index], end, t)
	var cue := _sheet.at(t)
	_singers = LipSync.singers_for(cue.speaker)
	_mouth_opening = LipSync.opening_for(cue.cue_id, t)
	cast.visible = shot not in PRELUDE and shot != "s06"
	camera.focus_plane.visible = cast.visible
	_forest.visible = shot == "s06"
	_prelude.visible = shot in PRELUDE
	var fade := smoothstep(Sheet.FINAL_CHORD, _end, t)
	if _prelude.visible:
		_prelude.frame(camera, shot, t, u)
	elif _forest.visible:
		camera.environment = _forest.atmosphere
		_past.pose(Vector3(0, 0, 0), 13, 0, 2, -9, 14 * u, Vector3.ZERO, 0, Vector2.ZERO, t)
		camera._aim(Vector3(-1.961 + u * 2.541, 1.684 - u * 0.723, 5.83 - u * 2.212),
			Vector3(0.631, 1.265 + u * 0.651, 0.339), 38)
	else:
		camera.environment = cast.house.atmosphere
		cast.frame(t, cue, _singers, _mouth_opening, fade)
		var weight := 1.0
		var elapsed := t - _starts[index]
		if not reduced and _turns[index] > elapsed and index > 0:
			camera.sample_neighbor(cast, _cuts[index - 1], _starts[index] - 0.001, 1.0)
			weight = smoothstep(-_turns[index], _turns[index], elapsed)
		elif not reduced and _turns[index + 1] > end - t and t < end:
			camera.sample_neighbor(cast, _cuts[index + 1], end, 0.0)
			weight = smoothstep(-_turns[index + 1], _turns[index + 1], end - t)
		camera.frame(cast, shot, t, u, cue, reduced, weight)
	var strength := 0.0
	if cast.visible:
		var lamps := cast.house._globs
		for i in lamps.size():
			var p := lamps[i].global_position
			var uv := Vector2(-1, -1)
			if lamps[i].visible and not camera.is_position_behind(p):
				uv = camera.unproject_position(p) / Vector2(_screen.size)
			_lens.set_shader_parameter([&"centre", &"house_left", &"house_right"][i], Vector3(uv.x, uv.y, 1.0 - fade))
		strength = 0.32 + 0.32 * smoothstep(15.8, 17.47, t) + 0.36 * smoothstep(121, 186, t)
	_lens.set_shader_parameter(&"exposure", strength)
	_screen.render_target_update_mode = SubViewport.UPDATE_ONCE
