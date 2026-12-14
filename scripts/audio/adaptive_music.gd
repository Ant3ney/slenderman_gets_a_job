class_name AdaptiveMusic
extends RefCounted

enum Stage {
	PERFECT, REDUCED_VOCALS, VOCAL_DETERIORATION, MUSICAL_DETERIORATION, COLLAPSE,
	VOCAL_CLARITY, INSTRUMENTAL_RETURN, FULL_RESTORATION,
}

const STAGE_NAMES: PackedStringArray = [
	"Perfect", "Reduced vocals", "Vocal deterioration", "Musical deterioration",
	"Musical collapse", "Vocal clarity", "Instrumental return", "Full restoration",
]

var stage := Stage.PERFECT
var overridden := false
# Vocal gain, instrumental gain, vocal distortion, instrumental distortion.
var mix := Vector4(1.0, 1.0, 0.0, 0.0)

var _settings: AdaptiveMusicSettings
var _last_decline := Stage.PERFECT
var _evidence := 0.0
var _from: Vector4
var _target: Vector4
var _started_at := 0.0
var _settled_at := 0.0
var _next_transition_at := 0.0
var _volume_fade := 0.0
var _volume_delay := 0.0
var _vocal_fade := 0.0
var _instrumental_fade := 0.0
var _instrumental_delay := 0.0


func _init(settings: AdaptiveMusicSettings) -> void:
	_settings = settings
	reset()


func reset() -> void:
	overridden = false
	stage = Stage.PERFECT
	_last_decline = Stage.PERFECT
	_evidence = 0.0
	_next_transition_at = 0.0
	_settled_at = 0.0
	mix = _target_for(Stage.PERFECT)
	_target = mix


func record(rating: ScoreManager.Judgment, time: float) -> void:
	if overridden:
		return
	var weight := _settings.good_hit_weight
	if rating == ScoreManager.Judgment.PERFECT:
		weight = 1.0
	elif rating == ScoreManager.Judgment.MISS:
		weight = -1.0
	advance(time, weight)


func advance(time: float, judgment_weight := 0.0) -> void:
	_sample_mix(time)
	if overridden:
		return
	if stage == Stage.FULL_RESTORATION and time >= _settled_at:
		stage = Stage.PERFECT
		_last_decline = Stage.PERFECT
		_evidence = 0.0
	var miss_threshold := _settings.misses_before_deterioration if stage == Stage.PERFECT else _settings.misses_per_stage
	var lower := 0.0 if stage == Stage.COLLAPSE else -float(miss_threshold)
	var upper := 0.0 if stage == Stage.PERFECT else _settings.hits_per_stage
	var opening := _settings.opening_forgiveness_seconds
	if judgment_weight < 0.0 and stage != Stage.PERFECT and opening > 0.0:
		var ramp := smoothstep(opening, opening + _settings.opening_miss_ramp_seconds, time)
		judgment_weight *= lerpf(_settings.opening_miss_weight, 1.0, ramp)
	_evidence = clampf(_evidence + judgment_weight, lower, upper)
	if stage == Stage.PERFECT:
		if _evidence <= -miss_threshold:
			_begin(Stage.REDUCED_VOCALS, time)
		return
	if time < _next_transition_at:
		return
	if _evidence <= -miss_threshold:
		if stage != _last_decline:
			_begin(_last_decline, time)
		elif stage < Stage.COLLAPSE:
			_begin((stage + 1) as Stage, time)
	elif _evidence >= _settings.hits_per_stage:
		_begin(_next_recovery(), time)


func simulate(target: Stage, time: float) -> void:
	_sample_mix(time)
	overridden = true
	if target >= Stage.VOCAL_CLARITY:
		_last_decline = Stage.COLLAPSE
	_begin(target, time)


func use_judgments() -> void:
	overridden = false
	_evidence = 0.0


func shift_time(seconds: float) -> void:
	_started_at += seconds
	_settled_at += seconds
	_next_transition_at += seconds


func _next_recovery() -> Stage:
	match stage:
		Stage.VOCAL_DETERIORATION, Stage.MUSICAL_DETERIORATION, Stage.COLLAPSE:
			return Stage.VOCAL_CLARITY
		Stage.VOCAL_CLARITY:
			if is_zero_approx(mix.y):
				return Stage.INSTRUMENTAL_RETURN
	return Stage.FULL_RESTORATION


func _begin(target_stage: Stage, time: float) -> void:
	stage = target_stage
	if stage <= Stage.COLLAPSE:
		_last_decline = stage
	_evidence = 0.0
	_from = mix
	_target = _target_for(stage)
	_started_at = time

	var recovering := stage == Stage.PERFECT or stage >= Stage.VOCAL_CLARITY
	var volume_time := _settings.recovery_volume_seconds if recovering else _settings.decline_volume_seconds
	var distortion_time := _settings.recovery_distortion_seconds if recovering else _settings.decline_distortion_seconds
	var cooldown := _settings.recovery_cooldown_seconds if recovering else _settings.decline_cooldown_seconds
	_volume_fade = volume_time if _from.x != _target.x or _from.y != _target.y else 0.0
	_vocal_fade = distortion_time if _from.z != _target.z else 0.0
	_instrumental_fade = distortion_time if _from.w != _target.w else 0.0
	_instrumental_delay = _vocal_fade if recovering and _instrumental_fade > 0.0 else 0.0
	var distortion_end := maxf(_vocal_fade, _instrumental_delay + _instrumental_fade)
	var raising_volume := _target.x > _from.x or _target.y > _from.y
	_volume_delay = distortion_end if recovering and raising_volume else 0.0
	_settled_at = time + maxf(distortion_end, _volume_delay + _volume_fade)
	_next_transition_at = _settled_at + cooldown


func _target_for(target: Stage) -> Vector4:
	var vocal := clampf(_settings.vocal_volume, 0.05, 1.0)
	var instrumental := clampf(_settings.instrumental_volume, 0.05, 1.0)
	var quiet_vocal := clampf(_settings.reduced_vocal_volume, 0.05, vocal)
	var quiet_instrumental := clampf(_settings.reduced_instrumental_volume, 0.05, instrumental)
	var vocal_fx := clampf(_settings.vocal_distortion, 0.0, 1.0)
	var instrumental_fx := clampf(_settings.instrumental_distortion, 0.0, 1.0)
	match target:
		Stage.REDUCED_VOCALS:
			return Vector4(quiet_vocal, instrumental, 0.0, 0.0)
		Stage.VOCAL_DETERIORATION:
			return Vector4(quiet_vocal, instrumental, vocal_fx, 0.0)
		Stage.MUSICAL_DETERIORATION:
			return Vector4(quiet_vocal, instrumental, vocal_fx, instrumental_fx)
		Stage.COLLAPSE:
			return Vector4(quiet_vocal, 0.0, vocal_fx, instrumental_fx)
		Stage.VOCAL_CLARITY:
			var held_instrumental := 0.0 if overridden else mix.y
			return Vector4(quiet_vocal, held_instrumental, 0.0, 0.0)
		Stage.INSTRUMENTAL_RETURN:
			return Vector4(quiet_vocal, quiet_instrumental, 0.0, 0.0)
	return Vector4(vocal, instrumental, 0.0, 0.0)


func _sample_mix(time: float) -> void:
	if time >= _settled_at:
		mix = _target
		return
	var elapsed := time - _started_at
	var volume_amount := _ramp(elapsed - _volume_delay, _volume_fade)
	mix = Vector4(
		lerpf(_from.x, _target.x, volume_amount),
		lerpf(_from.y, _target.y, volume_amount),
		lerpf(_from.z, _target.z, _ramp(elapsed, _vocal_fade)),
		lerpf(_from.w, _target.w, _ramp(elapsed - _instrumental_delay, _instrumental_fade))
	)


func _ramp(elapsed: float, duration: float) -> float:
	return smoothstep(0.0, duration, elapsed) if duration > 0.0 else 1.0
