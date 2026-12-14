class_name SongTransport
extends Node

signal finished

@onready var _player: AudioStreamPlayer = $Music

var _paused := false
var _held_position := 0.0


func _ready() -> void:
	_player.finished.connect(_on_finished)


func set_recording(recording: AudioStream) -> void:
	stop()
	_player.stream = recording


func available() -> bool:
	return duration() > 0.0


func start() -> void:
	stop()
	if available():
		_player.play()


func pause() -> void:
	if not _player.playing or _paused:
		return
	_player.stream_paused = true
	_held_position = clampf(_player.get_playback_position(), 0.0, duration())
	_paused = true


func resume() -> void:
	if _paused:
		_player.stream_paused = false
		_paused = false


func restart() -> void:
	start()


func stop() -> void:
	_player.stop()
	_player.stream_paused = false
	_paused = false
	_held_position = 0.0


func position() -> float:
	# This clock comes from the playback backend, including Web Audio on the browser.
	if _paused or not _player.playing:
		return _held_position
	return clampf(_player.get_playback_position(), 0.0, duration())


func duration() -> float:
	return _player.stream.get_length() if _player.stream else 0.0


func _on_finished() -> void:
	_held_position = duration()
	_paused = false
	finished.emit()
