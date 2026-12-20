class_name SongTransport
extends Node

signal finished
signal playback_failed(message: String)

const WEB_SCRIPT := "res://scripts/audio/web_song.js"
const STEM_TRIM := 0.82
const CLEAN_MIX := Vector4(1.0, 1.0, 0.0, 0.0)
const OVERDRIVE_CURVATURE := 90.0
const OVERDRIVE_LEVEL := 0.105

@onready var _player: AudioStreamPlayer = $Music
@onready var _instrumental: AudioStreamPlayer = $Instrumental
@onready var _vocals_bus := AudioServer.get_bus_index(&"Vocals")
@onready var _instrumental_bus := AudioServer.get_bus_index(&"Instrumental")

var _web: JavaScriptObject
var _duration := 0.0
var _stems := false
var _active := false
var _paused := false
var _held_position := 0.0
var _mix := CLEAN_MIX
var playback_rate := 1.0
var start_offset := 0.0


static func unlock_web_audio() -> void:
	if not OS.has_feature("web"):
		return
	var bridge := _web_interface()
	if bridge:
		bridge.unlock()


static func _web_interface() -> JavaScriptObject:
	var loaded := bool(JavaScriptBridge.eval("typeof globalThis.BakerySong === 'object'", true))
	if not loaded:
		if not FileAccess.file_exists(WEB_SCRIPT):
			return null
		JavaScriptBridge.eval(FileAccess.get_file_as_string(WEB_SCRIPT), true)
	return JavaScriptBridge.get_interface("BakerySong")


func _ready() -> void:
	_player.finished.connect(_on_finished)
	GamePrefs.audio_changed.connect(_apply_music_volume)
	GamePrefs.output_delay_changed.connect(_apply_output_delay)
	set_process(false)


func set_recording(recording: ShiftRecording) -> void:
	stop()
	_web = null
	_stems = recording != null and recording.has_stems()
	var primary: AudioStream
	var secondary: AudioStreamMP3
	if recording:
		primary = recording.vocals if _stems else recording.audio
		secondary = recording.instrumental if _stems else null
	_duration = primary.get_length() if primary else 0.0
	if OS.has_feature("web") and primary is AudioStreamMP3:
		_web = _web_interface()
		if _web:
			var key := primary.resource_path
			if secondary:
				key += "|" + secondary.resource_path
			if not _web.ready(key):
				var other := Marshalls.raw_to_base64(secondary.data) if secondary else ""
				_web.prepare(key, Marshalls.raw_to_base64(primary.data), other)
			_web.setTrim(STEM_TRIM if _stems else 1.0)
			_apply_web_mix()
			_apply_music_volume()
			_apply_output_delay()
			_player.stream = null
			_instrumental.stream = null
			return
	_player.bus = &"Vocals" if _stems else &"Music"
	_player.stream = primary
	_instrumental.stream = secondary
	if _stems:
		_apply_native_mix()
	else:
		_player.volume_linear = 1.0


func available() -> bool:
	return duration() > 0.0


func uses_mixer_clock() -> bool:
	return _web == null


func uses_stems() -> bool:
	return _stems


func is_playing() -> bool:
	return _active and not _paused


func start() -> void:
	stop()
	if not available():
		return
	_active = true
	if _web:
		_web.playFrom(start_offset, playback_rate)
		set_process(true)
	else:
		_player.pitch_scale = playback_rate
		_instrumental.pitch_scale = playback_rate
		_play_native(start_offset)


func pause() -> void:
	if not is_playing():
		return
	if _web:
		_web.pause()
		_held_position = float(_web.position())
	else:
		AudioServer.lock()
		_held_position = _native_position(_player)
		_player.stream_paused = true
		_instrumental.stream_paused = true
		AudioServer.unlock()
	_paused = true


func resume() -> void:
	if not _paused:
		return
	_paused = false
	if _web:
		_web.play()
	elif _player.has_stream_playback():
		AudioServer.lock()
		_player.stream_paused = false
		_instrumental.stream_paused = false
		AudioServer.unlock()
	else:
		_play_native(_held_position)


func seek(seconds: float) -> void:
	_held_position = clampf(seconds, 0.0, duration())
	if not _active:
		return
	if _held_position >= duration():
		_on_finished()
	elif _web:
		_web.seek(_held_position)
	elif _paused:
		_stop_native()
	else:
		_play_native(_held_position)


func stop() -> void:
	_stop_sources()
	_held_position = 0.0


func _stop_sources() -> void:
	if _web:
		_web.stop()
	else:
		_stop_native()
	set_process(false)
	_active = false
	_paused = false


func _exit_tree() -> void:
	stop()


func position() -> float:
	if not is_playing():
		return _held_position
	if _web:
		return float(_web.position())
	return _native_position(_player)


func duration() -> float:
	return _duration


func stem_positions() -> Vector2:
	if not _stems:
		return Vector2.ZERO
	if not is_playing() or _web:
		var shared := position()
		return Vector2(shared, shared)
	AudioServer.lock()
	var positions := Vector2(_native_position(_player), _native_position(_instrumental))
	AudioServer.unlock()
	return positions


func set_stem_mix(value: Vector4) -> void:
	if not _stems or value == _mix:
		return
	_mix = value
	if _web:
		_apply_web_mix()
	else:
		_apply_native_mix()


func _process(_delta: float) -> void:
	if _paused:
		return
	var error := String(_web.error())
	if not error.is_empty():
		stop()
		playback_failed.emit(error)
	elif _web.finished():
		_on_finished()


func _apply_music_volume() -> void:
	if _web:
		_web.setVolume(0.0 if GamePrefs.muted else GamePrefs.master * GamePrefs.music)


func _apply_output_delay() -> void:
	if _web:
		_web.setOutputDelay(GamePrefs.output_delay_ms * 0.001)


func _apply_web_mix() -> void:
	var mix := _mix if _stems else CLEAN_MIX
	_web.setMix(mix.x, mix.y, mix.z, mix.w)


func _on_finished() -> void:
	if not _active:
		return
	_stop_sources()
	_held_position = duration()
	finished.emit()


func _play_native(at: float) -> void:
	# Both streams enter the same mixer block, including when seeking.
	AudioServer.lock()
	_player.stop()
	_instrumental.stop()
	_player.play(at)
	if _stems:
		_instrumental.play(at)
	AudioServer.unlock()


func _stop_native() -> void:
	AudioServer.lock()
	_player.stop()
	_instrumental.stop()
	AudioServer.unlock()


func _native_position(player: AudioStreamPlayer) -> float:
	return clampf(player.get_playback_position(), 0.0, _duration)


func _apply_native_mix() -> void:
	AudioServer.lock()
	_set_native_stem(_player, _vocals_bus, _mix.x, _mix.z)
	_set_native_stem(_instrumental, _instrumental_bus, _mix.y, _mix.w)
	AudioServer.unlock()


func _set_native_stem(player: AudioStreamPlayer, bus: int, volume: float, distortion: float) -> void:
	# Stream gain interpolates inside each mixer block. Compensate for its effect on the saturation knee.
	var level := STEM_TRIM * volume
	player.volume_linear = level
	var effect := AudioServer.get_bus_effect(bus, 0) as AudioEffectDistortion
	var curvature := OVERDRIVE_CURVATURE * distortion * distortion
	var compensated := curvature / maxf(level, 0.1)
	var makeup := 1.0 + OVERDRIVE_LEVEL * curvature
	effect.drive = compensated / (compensated + 2.0)
	effect.post_gain = linear_to_db(makeup / (1.0 + compensated))
