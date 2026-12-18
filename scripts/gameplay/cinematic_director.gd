class_name CinematicDirector
extends Control

signal cue_reached(cue: CinematicCue)
signal timeline_reset

const Shop := preload("res://scripts/gameplay/bakery/bakery.gd")
const Blocking := preload("res://scripts/gameplay/bakery/blocking.gd")
const Count := preload("res://scripts/gameplay/bakery/count_it_true.gd")
const Rush := preload("res://scripts/gameplay/bakery/market_day.gd")
const SLOW_MOTION := preload("res://assets/art/screenplay/slow_motion.gdshader")

@export var cues: Array[CinematicCue] = []

var song_time := 0.0
var shop: Shop
var _next := 0
var _ordered: Array[CinematicCue] = []
var _artwork: TextureRect
var _viewport: SubViewport
var _action: Blocking
var _shot := ""
var _start := 0.0
var _eli_flow: EliFlowShot
var _slow_motion := ShaderMaterial.new()
var _slow_end := 0.0
var _bench: Shop
var _inset: Panel
var _insert_view: SubViewport


func stage(_backdrop: Texture2D, additional_cues: Array[CinematicCue] = [],
		rush := false, chart: Beatmap = null) -> void:
	_ordered.assign(cues.filter(_is_valid_cue))
	_ordered.append_array(additional_cues.filter(_is_valid_cue))
	_ordered.sort_custom(_is_earlier)
	if additional_cues.is_empty():
		return
	shop = Shop.new()
	_viewport = shop.screen(self)
	_artwork = get_child(-1)
	if rush:
		_action = Rush.new(shop, chart)
		_slow_motion.shader = SLOW_MOTION
		_eli_flow = EliFlowShot.new()
		add_child(_eli_flow)
	else:
		_action = Count.new(shop)
		_inset = BakeryUI.plaque(self, Rect2(927, 332, 320, 185))
		_inset.hide()


func show_shot(id: String, at: float) -> void:
	_shot = id
	_start = at
	_slow_end = 0.0
	_artwork.material = null
	if _eli_flow:
		_eli_flow.hide()
	if _inset:
		_inset.visible = id in BakeryScreenplay.MEMORIES
	if id.begins_with("rt") or id in ["s01", "s02", "s03", "s04", "s30", "r01", "r15"]:
		dialogue(0, "", 0, 0, 0)


func dialogue(t: float, speaker: String, line: int, elapsed: float, duration: float) -> void:
	if _shot.is_empty():
		return
	var progress := clampf(elapsed / maxf(0.001, duration), 0, 1)
	_action.frame(_shot, t, speaker.to_lower(), line, elapsed, progress)
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE


func show_slow_motion(cue: CinematicCue) -> void:
	_slow_end = cue.payload["slow_until"]


func show_eli_flow(start_time: float, end_time: float) -> void:
	_eli_flow.begin(start_time, end_time)
	_artwork.material = _eli_flow._effect


func reset() -> void:
	_next = 0
	song_time = 0.0
	_shot = ""
	_slow_end = 0.0
	if _artwork:
		_artwork.material = null
	if _eli_flow:
		_eli_flow.hide()
	timeline_reset.emit()


func sync(seconds: float) -> void:
	song_time = seconds
	while _next < _ordered.size() and _ordered[_next].seconds <= song_time:
		var cue := _ordered[_next]
		_next += 1
		cue_reached.emit(cue)
	if _shot.is_empty():
		return
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	if _eli_flow and _eli_flow.visible:
		_eli_flow.sync(song_time, shop, _action.soloist())
		_action.lights.light("solo", 0, 0, false)
		return
	var t := maxf(0, song_time - _start)
	if _slow_end > _start:
		var progress := clampf(t / (_slow_end - _start), 0.0, 1.0)
		_artwork.material = null if GamePrefs.reduced_motion else _slow_motion
		_slow_motion.set_shader_parameter("progress", progress)
		_slow_motion.set_shader_parameter("elapsed", t)
		_action.frame(_shot, t, "", 0, 0, progress)
	else:
		_action.frame(_shot, t)
	if _inset and _inset.visible:
		_bench_frame()


func _bench_frame() -> void:
	if not _bench:
		_bench = Shop.new()
		_insert_view = _bench.screen(_inset)
		_insert_view.size = Vector2i(312, 177)
		var feed: TextureRect = _inset.get_child(-1)
		feed.position = Vector2(4, 4)
		feed.size = Vector2(312, 177)
		_bench.aim(Vector3(0, 1.93, 4.5), Vector3(0, 1.44, 0.0), 36)
	var t := 0.0 if GamePrefs.reduced_motion else song_time
	_bench.reset()
	_bench.pose("slender", -0.79, 0.02, "knead", t)
	_bench.pose("eli", 0.79, 0.02, "knead", t - 0.6)
	_bench.prop("first", "dough", Vector3(-0.79, 0.91, 0.55))
	_bench.prop("copy", "dough", Vector3(0.79, 0.91, 0.55))
	_insert_view.render_target_update_mode = SubViewport.UPDATE_ONCE


func _is_valid_cue(cue: CinematicCue) -> bool:
	return cue != null and is_finite(cue.seconds) and cue.seconds >= 0.0


func _is_earlier(left: CinematicCue, right: CinematicCue) -> bool:
	return left.seconds < right.seconds
