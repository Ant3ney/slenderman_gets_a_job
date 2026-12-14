class_name CinematicDirector
extends Control

signal cue_reached(cue: CinematicCue)
signal timeline_reset

@export var cues: Array[CinematicCue] = []

var song_time := 0.0
var _next := 0
var _ordered: Array[CinematicCue] = []
var _artwork: TextureRect


func stage(artwork: Texture2D, additional_cues: Array[CinematicCue] = []) -> void:
	BakeryUI.tint(self, BakeryUI.NIGHT)
	_artwork = BakeryUI.art(self, artwork)
	_ordered.assign(cues.filter(_is_valid_cue))
	_ordered.append_array(additional_cues.filter(_is_valid_cue))
	_ordered.sort_custom(_is_earlier)


func show_artwork(artwork: Texture2D) -> void:
	_artwork.texture = artwork


func reset() -> void:
	_next = 0
	song_time = 0.0
	timeline_reset.emit()


func sync(seconds: float) -> void:
	song_time = seconds
	while _next < _ordered.size() and _ordered[_next].seconds <= song_time:
		var cue := _ordered[_next]
		_next += 1
		cue_reached.emit(cue)


func _is_valid_cue(cue: CinematicCue) -> bool:
	return cue != null and is_finite(cue.seconds) and cue.seconds >= 0.0


func _is_earlier(left: CinematicCue, right: CinematicCue) -> bool:
	return left.seconds < right.seconds
