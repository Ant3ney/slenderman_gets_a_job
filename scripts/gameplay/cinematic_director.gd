class_name CinematicDirector
extends Control

signal cue_reached(cue: CinematicCue)
signal timeline_reset

const SLOW_MOTION := preload("res://assets/art/screenplay/slow_motion.gdshader")

@export var cues: Array[CinematicCue] = []

var song_time := 0.0
var _next := 0
var _ordered: Array[CinematicCue] = []
var _artwork: TextureRect
var _eli_flow: EliFlowShot
var _slow_motion: ShaderMaterial
var _slow_start := 0.0
var _slow_end := 0.0


func stage(artwork: Texture2D, additional_cues: Array[CinematicCue] = [], eli_flow_enabled := false) -> void:
	BakeryUI.tint(self, BakeryUI.NIGHT)
	_artwork = BakeryUI.art(self, artwork)
	if eli_flow_enabled:
		_eli_flow = EliFlowShot.new()
		BakeryUI.place(self, _eli_flow, BakeryUI.STAGE)
	GamePrefs.accessibility_changed.connect(_update_slow_motion)
	_ordered.assign(cues.filter(_is_valid_cue))
	_ordered.append_array(additional_cues.filter(_is_valid_cue))
	_ordered.sort_custom(_is_earlier)


func show_artwork(artwork: Texture2D) -> void:
	if _eli_flow:
		_eli_flow.hide()
	_stop_slow_motion()
	_artwork.texture = artwork


func show_slow_motion(cue: CinematicCue) -> void:
	if not _slow_motion:
		_slow_motion = ShaderMaterial.new()
		_slow_motion.shader = SLOW_MOTION
	_slow_start = cue.seconds
	_slow_end = cue.payload["slow_until"]
	_slow_motion.set_shader_parameter("camera", cue.payload["camera"])
	_slow_motion.set_shader_parameter("effort_a", cue.payload["effort_a"])
	_slow_motion.set_shader_parameter("effort_b", cue.payload["effort_b"])


func show_eli_flow(start_time: float, end_time: float) -> void:
	if _eli_flow:
		_stop_slow_motion()
		_eli_flow.begin(start_time, end_time)


func reset() -> void:
	_next = 0
	song_time = 0.0
	_stop_slow_motion()
	if _eli_flow:
		_eli_flow.hide()
	timeline_reset.emit()


func sync(seconds: float) -> void:
	song_time = seconds
	while _next < _ordered.size() and _ordered[_next].seconds <= song_time:
		var cue := _ordered[_next]
		_next += 1
		cue_reached.emit(cue)
	if _eli_flow and _eli_flow.visible:
		_eli_flow.sync(song_time)
	_update_slow_motion()


func _update_slow_motion() -> void:
	if _slow_end <= _slow_start:
		return
	var artwork_material: ShaderMaterial = null if GamePrefs.reduced_motion else _slow_motion
	if _artwork.material != artwork_material:
		_artwork.material = artwork_material
	if not artwork_material:
		return
	var elapsed := clampf(song_time - _slow_start, 0.0, _slow_end - _slow_start)
	_slow_motion.set_shader_parameter("elapsed", elapsed)
	_slow_motion.set_shader_parameter("progress", elapsed / (_slow_end - _slow_start))


func _stop_slow_motion() -> void:
	if _slow_end > 0.0:
		_slow_end = 0.0
		_artwork.material = null


func _is_valid_cue(cue: CinematicCue) -> bool:
	return cue != null and is_finite(cue.seconds) and cue.seconds >= 0.0


func _is_earlier(left: CinematicCue, right: CinematicCue) -> bool:
	return left.seconds < right.seconds
