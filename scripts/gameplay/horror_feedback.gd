class_name HorrorFeedback
extends Control

signal scare_finished

const STAGE_TENSION := [0.0, 0.24, 0.52, 0.82, 1.0, 0.30, 0.12, 0.0]
const ATTACK_SECONDS := 0.48
const RELEASE_SECONDS := 0.8
const SCARE_PULSE_TIMES := [0.23, 2.55, 4.40, 6.45]
const PULSE_DIM_SECONDS := 0.055
const PULSE_RETURN_SECONDS := 0.145
const LUNGE_SECONDS := 0.16

@export_range(0.0, 1.0, 0.01) var static_volume := 0.8
@export_range(0.0, 1.0, 0.01) var ambience_volume := 0.65
@export_range(1.0, 2.5, 0.01) var scare_zoom := 1.0

@onready var _static_noise: AudioStreamPlayer = $Static
@onready var _ambience: AudioStreamPlayer = $Ambience
@onready var _sting: AudioStreamPlayer = $ScareSound
@onready var _scare: Control = $Scare
@onready var _image: TextureRect = $Scare/Image
@onready var _shade: ColorRect = $Scare/Shade

var _tension := 0.0
var _sequence: Tween
var _web: JavaScriptObject
var _web_scare_finished: JavaScriptObject


func _ready() -> void:
	_sting.finished.connect(_fade_scare)
	if not OS.has_feature("web"):
		return
	_web = JavaScriptBridge.get_interface("BakeryHorror")
	if not _web:
		return
	_web_scare_finished = JavaScriptBridge.create_callback(
		func(_arguments: Array) -> void: _fade_scare()
	)
	var players := [_static_noise, _ambience, _sting]
	for index in players.size():
		# The browser cache outlives a shift, and each shift can supply its own scare.
		if players[index] == _sting or not _web.ready(index):
			var stream := players[index].stream as AudioStreamWAV
			_web.prepare(index, Marshalls.raw_to_base64(stream.data), 2 if stream.stereo else 1, stream.mix_rate)
	GamePrefs.audio_changed.connect(_apply_web_volume)
	_apply_web_volume()


func update_mix(stage: AdaptiveMusic.Stage, delta: float) -> void:
	var target: float = STAGE_TENSION[stage]
	if stage >= AdaptiveMusic.Stage.VOCAL_CLARITY:
		target = minf(target, _tension)
	if _tension == target:
		return
	var was_silent := _tension == 0.0
	var duration := ATTACK_SECONDS if target > _tension else RELEASE_SECONDS
	_tension = move_toward(_tension, target, delta / duration)
	if _web:
		_web.setBeds(static_volume * _tension, ambience_volume * sqrt(_tension))
		return
	_static_noise.volume_linear = static_volume * _tension
	_ambience.volume_linear = ambience_volume * sqrt(_tension)
	if was_silent and _tension > 0.0:
		_static_noise.play()
		_ambience.play()
	elif _tension == 0.0:
		_stop_beds()


func set_paused(paused: bool) -> void:
	if _web:
		_web.pauseBeds(paused)
	else:
		_static_noise.stream_paused = paused
		_ambience.stream_paused = paused


func reset() -> void:
	stop()
	_scare.hide()


func stop() -> void:
	_tension = 0.0
	if _web:
		_web.stop()
	else:
		_stop_beds()
		_sting.stop()
	if _sequence:
		_sequence.kill()
		_sequence = null


func play_scare() -> void:
	stop()
	_shade.color.a = 0.0
	_image.scale = Vector2.ONE
	_scare.show()
	if not GamePrefs.reduced_motion:
		if scare_zoom > 1.0:
			_image.pivot_offset = _image.size * 0.5
			_sequence = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			_sequence.tween_property(_image, "scale", Vector2.ONE * scare_zoom, LUNGE_SECONDS)
		else:
			_flash_during_scare(_sting.stream.get_length())
	if _web:
		_web.playScare(_web_scare_finished)
	else:
		_sting.play()


func _flash_during_scare(duration: float) -> void:
	var pulse_length := PULSE_DIM_SECONDS + PULSE_RETURN_SECONDS
	if SCARE_PULSE_TIMES[0] + pulse_length >= duration:
		return
	_sequence = create_tween()
	var pulse_end := 0.0
	for time: float in SCARE_PULSE_TIMES:
		if time + pulse_length >= duration:
			break
		_sequence.tween_interval(time - pulse_end)
		_sequence.tween_property(_shade, "color:a", 0.72, PULSE_DIM_SECONDS)
		_sequence.tween_property(_shade, "color:a", 0.0, PULSE_RETURN_SECONDS)
		pulse_end = time + pulse_length


func _fade_scare() -> void:
	if not _scare.visible:
		return
	if _sequence:
		_sequence.kill()
	_sequence = create_tween()
	_sequence.tween_property(_shade, "color:a", 1.0, 0.26)
	_sequence.tween_callback(scare_finished.emit)


func _stop_beds() -> void:
	_static_noise.stop()
	_ambience.stop()


func _apply_web_volume() -> void:
	_web.setVolume(0.0 if GamePrefs.muted else GamePrefs.master * GamePrefs.sfx)
