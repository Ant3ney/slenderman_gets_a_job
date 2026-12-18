extends TextureRect

const LipSync := preload("res://scripts/gameplay/tribunal/lip_sync.gd")
const SPEECH_START := 5.277
const WORDS := [
	[0.22, 0.41], [0.64, 1.31], [1.60, 2.08], [2.16, 2.68],
	[2.96, 3.28], [3.44, 3.60], [3.68, 3.92], [4.00, 4.29],
]

@onready var _sound: AudioStreamPlayer = $"../../ScareSound"

var _shown_at := 0
var _speaking := false
var _opening := 0.0


func _ready() -> void:
	visibility_changed.connect(_track_scare)
	set_process(false)


func _track_scare() -> void:
	_shown_at = Time.get_ticks_msec()
	_speaking = false
	set_process(is_visible_in_tree() and not GamePrefs.reduced_motion)
	queue_redraw()


func _process(_delta: float) -> void:
	# The browser plays the cue in the shared Web Audio backend.
	var position_seconds := _sound.get_playback_position() if _sound.playing else (Time.get_ticks_msec() - _shown_at) * 0.001
	if position_seconds >= SPEECH_START:
		_speaking = true
		_opening = LipSync.word_opening(WORDS, position_seconds - SPEECH_START)
		queue_redraw()


func _draw() -> void:
	if _speaking:
		LipSync.draw_mouths(self, "challenge", texture, Rect2(Vector2.ZERO, size), Color.WHITE, LipSync.FREDDY, _opening)
