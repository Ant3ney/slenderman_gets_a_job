class_name SongClock
extends RefCounted

var _transport: SongTransport
var _latency := 0.0
var _position := 0.0
var _paused := false


func _init(transport: SongTransport) -> void:
	_transport = transport


func start() -> void:
	_position = _transport.start_offset
	_paused = false
	_latency = AudioServer.get_output_latency()
	_transport.start()


func pause() -> void:
	sample()
	_transport.pause()
	_paused = true


func resume() -> void:
	_transport.resume()
	_paused = false
	_latency = AudioServer.get_output_latency()


func stop() -> void:
	_transport.stop()
	_position = 0.0
	_paused = true


func seek(seconds: float) -> void:
	_position = clampf(seconds, 0.0, duration())
	_transport.seek(_position)


func sample() -> float:
	if _paused:
		return _position
	var stream_time := _transport.position()
	if _transport.uses_mixer_clock() and stream_time > 0.0 and _transport.is_playing():
		stream_time += (AudioServer.get_time_since_last_mix() - _latency) * _transport.playback_rate
	_position = maxf(_position, clampf(stream_time, 0.0, duration()))
	return _position


func duration() -> float:
	return _transport.duration()
