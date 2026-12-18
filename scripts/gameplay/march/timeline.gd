extends RefCounted

const Sheet := preload("res://scripts/gameplay/march/military_vocal_map.gd")
const Vocals := preload("res://scripts/gameplay/march/vocals.gd")
const Dialogue := preload("res://scripts/gameplay/march/dialogue.gd")
const Direction := preload("res://scripts/gameplay/march/direction.gd")
const STRIDE := 0.64
const CYCLES := [1, 14, 27, 40]

var cue := Direction.new()


static func entrance(section: int) -> float:
	return Sheet.TIMES[(CYCLES[section] - 1) * 2] if section else 0.0


static func floor_z(exchange: int) -> float:
	return Sheet.beat_at(Sheet.TIMES[(exchange - 1) * 2]) * 0.5 * STRIDE


func _reset() -> void:
	cue.reduced_motion = GamePrefs.reduced_motion
	cue.reduced_effects = GamePrefs.reduced_effects
	cue.officer = 0.0
	cue.sergeant = 0.0
	cue.ranks = 0.0
	cue.shopkeeper = 0.0


func song(seconds: float) -> int:
	_reset()
	cue.dialogue = -1
	cue.time = seconds
	# Odd drum pulses are the heavy contacts, including the last downbeat.
	var steps := Sheet.beat_at(seconds) * 0.5
	cue.beat = steps + 0.5
	cue.z = steps * STRIDE
	var i := maxi(0, Sheet.TIMES.bsearch(seconds, false) - 1)
	cue.exchange = Sheet.EXCHANGES[i]
	var since: float = Sheet.TIMES[i]
	var until: float = Sheet.TIMES[i + 1] if i + 1 < Sheet.TIMES.size() else Sheet.END
	# Let formations settle during the instrumental breaks between cycles.
	if not Sheet.OFFICER[i] and cue.exchange % 13 == 0:
		until = Sheet.ENDS[i]
	cue.phase = clampf(inverse_lerp(since, until, seconds), 0.0, 1.0)
	cue.progress = (0.0 if Sheet.OFFICER[i] else 0.5) + 0.5 * cue.phase
	if seconds < since or seconds >= Sheet.ENDS[i]:
		return -1
	if Sheet.OFFICER[i]:
		cue.officer = Vocals.level(seconds)
	else:
		cue.ranks = Vocals.level(seconds)
	return i


func speech(index: int, elapsed: float) -> void:
	_reset()
	var closing := index >= Dialogue.RETURN
	cue.exchange = 53 if closing else 0
	cue.dialogue = index
	elapsed = minf(elapsed, Dialogue.DURATIONS[index])
	cue.time = Dialogue.clock(index, elapsed)
	cue.phase = elapsed / Dialogue.DURATIONS[index]
	cue.progress = Dialogue.progress(index, elapsed)
	if closing:
		var ease := minf(1.0, cue.time / 2.0)
		var steps := Sheet.beat_at(Sheet.DURATION) * 0.5 + (2.0 - ease) * ease
		cue.z = steps * STRIDE
		if index == Dialogue.DEPARTURE:
			cue.z += 14.0 * cue.phase
	else:
		if index == 0:
			cue.z = lerpf(-15.0, -1.92, smoothstep(0.0, 1.0, cue.phase))
		elif index < 11:
			cue.z = -1.92
		else:
			cue.z = -1.92 * (1.0 - (index - 11 + cue.phase) * 0.5)
	cue.beat = cue.z / STRIDE + 0.5
	if Dialogue.LINES.has(index):
		var jaw := Dialogue.mouth(index, elapsed)
		match Dialogue.LINES[index][0]:
			"Officer": cue.officer = jaw
			"Ranks": cue.ranks = jaw
			"Sergeant": cue.sergeant = jaw
			"Shopkeeper": cue.shopkeeper = jaw
