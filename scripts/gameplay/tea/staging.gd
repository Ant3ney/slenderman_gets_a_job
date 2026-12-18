extends Node2D

const Sheet := preload("res://scripts/gameplay/tea/cue_sheet.gd")
const Shop := preload("res://scripts/gameplay/bakery/bakery.gd")
const Properties := preload("res://scripts/gameplay/tea/properties.gd")
const Poses := preload("res://scripts/gameplay/tea/poses.gd")
const Scenes := preload("res://scripts/gameplay/tea/scenes.gd")
const ART := "res://assets/art/tea/%s.webp"

var shot := ""
var singers: Array[String] = []
var shop := Shop.new()
var _props := Properties.new()
var _poses := Poses.new(shop, _props)
var _scenes := Scenes.new(shop, _props)
var _screen: SubViewport
var _sun := OmniLight3D.new()


func _ready() -> void:
	_screen = shop.screen(self)
	shop.add_child(_props)
	_sun.light_color = Color("#ffcf87")
	_sun.position = Vector3(-1.85, 3.4, 2)
	_sun.omni_range = 6.0
	shop.add_child(_sun)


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
	if shop.actors.has("slender"):
		shop.actors["slender"].right.show()
	shop.dressing.hide()
	shop.sun.light_energy *= 0.80
	shop.fill.light_energy *= 0.85
	_props.clear()
	singers.clear()
	_sun.light_energy = 0.0
	_screen.render_target_update_mode = SubViewport.UPDATE_ONCE


func frame_dialogue(key: String, speaker: String, cue: int, time: float,
		fraction: float, speaking: bool) -> void:
	_start_frame()
	shot = key
	if key.begins_with("post"):
		_sun.light_energy = 0.62
	_scenes.frame(key, speaker, cue, time, fraction, speaking)


func frame_song(seconds: float, line: int, singing: bool) -> void:
	_start_frame()
	if seconds >= Sheet.LINES[-1][1]:
		shot = "toast"
		_sun.light_energy = 0.96
		_poses.toast(seconds - Sheet.LINES[-1][1])
		return
	if line < 0:
		shot = "pre06"
		_scenes.frame(shot, "", 5, seconds, 1.0, false)
		return
	@warning_ignore("integer_division")
	var stanza := 1 + line / 3
	shot = "m%02d" % stanza
	var vocalist: String = Sheet.LINES[line][2]
	if vocalist == "All men":
		singers.assign(["tomas", "slender", "ben"])
	else:
		singers.append("slender" if vocalist == "Slenderman" else vocalist.to_lower())
	if stanza >= 30:
		_sun.light_energy = 0.96 if stanza == 40 else 0.45
	var voice := 0.0
	if singing:
		for timing: Array in Sheet.WORDS[line]:
			if seconds >= timing[0] and seconds < timing[1]:
				var u := inverse_lerp(timing[0], timing[1], seconds)
				voice = 0.74 if GamePrefs.reduced_motion else sin(PI * pow(u, 0.69))
				break
	_poses.song(stanza, singers[0], seconds, line, voice)
