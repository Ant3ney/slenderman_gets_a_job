extends Node2D

const Sheet := preload("res://scripts/gameplay/tea/cue_sheet.gd")
const Shop := preload("res://scripts/gameplay/bakery/bakery.gd")
const Properties := preload("res://scripts/gameplay/tea/properties.gd")
const Poses := preload("res://scripts/gameplay/tea/poses.gd")
const Scenes := preload("res://scripts/gameplay/tea/scenes.gd")
const Camera := preload("res://scripts/gameplay/tea/camera.gd")
const ART := "res://assets/art/tea/%s.webp"

var shot := ""
var singers: Array[String] = []
var shop := Shop.new()
var _props := Properties.new()
var _poses := Poses.new(shop, _props)
var _scenes := Scenes.new(shop, _props)
var _camera := Camera.new(shop)
var _dialogue_cue := -1
var _screen: SubViewport
var _sun := OmniLight3D.new()
var _rim := DirectionalLight3D.new()


func _ready() -> void:
	_screen = shop.screen(self)
	shop.add_child(_props)
	_sun.light_color = Color("#ffcf87")
	_sun.position = Vector3(-1.85, 3.4, 2)
	_sun.omni_range = 6.0
	shop.add_child(_sun)
	_rim.rotation_degrees = Vector3(-23, 132, 0)
	shop.add_child(_rim)


static func order_at(line: int) -> String:
	@warning_ignore("integer_division")
	var stanza := 1 + line / 3
	if stanza < 16:
		return "Morning order · 3 trays"
	if stanza < 28:
		return "Morning order · 1 tray filled"
	if stanza < 30:
		return "Ben takes the last 2 trays"
	if stanza == 30:
		return "Morning order · 3 trays baked"
	if stanza < 36:
		return ["New order · 6 trays", "6 trays in the oven", "First trays cooling",
			"4 trays left to send", "2 trays left to send"][stanza - 31]
	if stanza == 36:
		return ["2 trays to check", "First tray checked", "Both trays checked"][line % 3]
	if stanza == 37 and line % 3 == 0:
		return "Last 2 trays to the rack"
	return "6 trays sent · Bench clean" if stanza >= 38 else "6 trays sent · Clean up"


func _start_frame() -> void:
	shop.reset()
	_poses.reset()
	shop.dressing.hide()
	shop.sun.light_color = Color("#ffcc88")
	shop.sun.light_energy = 0.76
	shop.fill.light_color = Color("#ffe0ca")
	shop.fill.light_energy = 0.27
	shop.camera.environment.ambient_light_energy = 0.30
	_props.clear()
	singers.clear()
	_sun.light_energy = 0.0
	_rim.light_energy = 0.64
	_rim.light_color = Color("#ffb85f")
	_screen.render_target_update_mode = SubViewport.UPDATE_ONCE


func frame_dialogue(key: String, speaker: String, cue: int, time: float,
		fraction: float, speaking: bool) -> void:
	if key != shot or cue != _dialogue_cue:
		var at_table := shot.begins_with("post") and key.begins_with("post")
		_camera.begin_line(at_table or (key == shot and cue > 0), time)
		_dialogue_cue = cue
	_start_frame()
	shot = key
	if key.begins_with("post"):
		_sun.light_energy = 0.62
	_scenes.frame(key, speaker, cue, time, fraction, speaking)
	_camera.dialogue(key, cue, time, fraction)


# The actors, lights, props and lens all sample the same instant. Captions and
# the highway continue to follow the recording between these cuts.
func _held_frame(seconds: float, line: int) -> float:
	if line < 0:
		if seconds < 3.22:
			return 2.32
		if seconds < 8.415:
			return 4.65
		return 9.6 if seconds < 14.0 else 16.6
	if seconds >= Sheet.LINES[-1][1]:
		return 392.18
	var row: Array = Sheet.LINES[line]
	match line:
		1: return 21.75 # Pinch of salt
		7: return 40.4 # Salute
		10: return 48.02 if seconds < 48.95 else 49.72
		34: return 121.5 # The lights go out
		46: return 156.65 if seconds < Sheet.PHONE_STATIC_AT else 157.85
		119: return 388.72 # Outstretched arms on the long note
	return lerpf(row[0], row[1], 0.53)


func frame_song(seconds: float, line: int, singing: bool) -> void:
	_start_frame()
	if GamePrefs.reduced_motion:
		seconds = _held_frame(seconds, line)
	if seconds >= Sheet.LINES[-1][1]:
		shot = "toast"
		_sun.light_energy = 0.82
		_rim.light_energy = 1.82
		_poses.toast(seconds - Sheet.LINES[-1][1])
		_camera.toast(seconds)
		return
	if line < 0:
		shot = "pre06"
		_scenes.frame(shot, "", 5, seconds, 1.0, false)
		_poses.pickup(seconds)
		_camera.intro(seconds)
		return
	@warning_ignore("integer_division")
	var stanza := 1 + line / 3
	shot = "m%02d" % stanza
	var vocalist: String = Sheet.LINES[line][2]
	if vocalist == "All men":
		singers.assign(["tomas", "slender", "ben"])
	else:
		singers.append("slender" if vocalist == "Slenderman" else vocalist.to_lower())
	if stanza == 12:
		var dark := smoothstep(119.6, 120.9, seconds) - smoothstep(123.1, 125.15, seconds)
		_rim.light_color = Color("#849aff")
		shop.fill.light_color = Color("#ffe0ca").lerp(Color("#8885ed"), dark)
		shop.camera.environment.ambient_light_energy -= dark * 0.14
	elif stanza >= 28:
		var daylight := smoothstep(262.26, 385.86, seconds)
		_sun.light_energy = 0.82 * daylight
		_rim.light_energy += 1.18 * daylight
	var voice := 0.0
	if GamePrefs.reduced_motion:
		voice = 0.88 if singing else 0.0
	elif singing:
		for timing: Array in Sheet.WORDS[line]:
			if seconds >= timing[0] and seconds < timing[1]:
				var u := inverse_lerp(timing[0], timing[1], seconds)
				voice = sin(PI * pow(u, 0.69))
				break
	_poses.song(stanza, singers[0], seconds, line, voice)
	_camera.song(stanza, seconds, line - line % 3)
