extends RefCounted

const Sheet := preload("res://scripts/gameplay/courtroom/courtroom_vocal_map.gd")
const Vocals := preload("res://scripts/gameplay/courtroom/vocals.gd")
const Dialogue := preload("res://scripts/gameplay/courtroom/dialogue.gd")

var cue := {
	"id": "", "role": "", "singing": false, "jaw": 0.0, "intro": -1,
	"time": 0.0, "beat": 0.0, "phase": 0.0, "elapsed": 0.0,
	"act_time": 0.0, "act_phase": 0.0, "motion": false, "effects": false,
	"memory": false, "cutaway": false,
}


func _settings() -> void:
	cue.motion = GamePrefs.reduced_motion
	cue.effects = GamePrefs.reduced_effects


func speech(index: int, seconds: float) -> void:
	_settings()
	cue.id = "P08"
	cue.intro = index - Dialogue.COURT
	cue.time = Dialogue.clock(index, seconds) - Dialogue.clock(Dialogue.COURT, 0)
	cue.elapsed = seconds
	cue.phase = clampf(seconds / Dialogue.DURATIONS[index], 0, 1)
	cue.act_time = cue.time
	cue.act_phase = cue.time / (Dialogue.clock(Dialogue.DURATIONS.size(), 0) - Dialogue.clock(Dialogue.COURT, 0))
	cue.beat = 0.0
	cue.role = Dialogue.speaker(index)
	cue.singing = cue.role != ""
	cue.jaw = Dialogue.mouth(index, seconds)
	cue.memory = false
	cue.cutaway = false


func song(seconds: float) -> int:
	_settings()
	var t := clampf(seconds, 0, Sheet.DURATION)
	var act := Sheet.ACTS.bsearch(t, false) - 1
	var act_end: float = Sheet.ACTS[act + 1] if act + 1 < Sheet.ACTS.size() else Sheet.DURATION
	cue.intro = -1
	cue.time = t
	cue.beat = Sheet.beat_at(t)
	cue.act_time = t - Sheet.ACTS[act]
	cue.act_phase = inverse_lerp(Sheet.ACTS[act], act_end, t)

	# Keep the previous stage pose between lines, but never mouth a rest.
	var vocal := Sheet.line_at(t)
	cue.singing = vocal >= 0
	cue.role = Sheet.singer(vocal)
	if cue.role == "Ben and Tomas":
		cue.role = "Both"
	cue.jaw = Vocals.level(t) if vocal >= 0 else 0.0
	var i := maxi(0, Sheet.TIMES.bsearch(t, false) - 1)
	if act == 5:
		cue.id = "O"
		cue.elapsed = cue.act_time
		cue.phase = cue.act_phase
	elif act == 1 and Sheet.TIMES[i] < Sheet.ACTS[1]:
		cue.id = "M.00"
		cue.elapsed = cue.act_time
		cue.phase = inverse_lerp(Sheet.ACTS[1], Sheet.TIMES[i + 1], t)
	else:
		if Sheet.TIMES[i] < Sheet.ACTS[act]:
			i += 1
		cue.id = Sheet.IDS[i]
		var end: float = minf(act_end, Sheet.TIMES[i + 1]) if i + 1 < Sheet.TIMES.size() else act_end
		var start: float = Sheet.ACTS[2] if cue.id == "J2.00" else Sheet.TIMES[i]
		cue.elapsed = maxf(0, t - start)
		cue.phase = clampf(inverse_lerp(start, end, t), 0, 1)
	cue.memory = _memory(cue.id, cue.phase)
	cue.cutaway = cue.memory and _cutaway(cue.id, cue.phase)
	return vocal


static func _memory(id: String, phase: float) -> bool:
	match id:
		"M.02": return phase > 0.85
		"M.08": return phase < 0.8
		"B.01A": return phase > 0.56
		"B.06C": return false
		"B.07C": return phase < 0.5
	return (id > "M.02" and id < "M.08") or (id > "B.01A" and id < "B.07C")


static func _cutaway(id: String, phase: float) -> bool:
	match id:
		"M.03": return phase > 0.77
		"M.04": return phase > 0.63
		"M.05": return phase > 0.54
		"M.06": return phase > 0.52
		"M.07": return phase < 0.56
		"B.01C", "B.02C", "B.03C", "B.04B", "B.05B": return true
	return false
