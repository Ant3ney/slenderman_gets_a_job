class_name MorningRushScreenplay
extends RefCounted

const MP3_LEAD := 1105.0 / 44100.0
const GUITAR_SOLO := 176.0
const QUIET_CHOIR := 200.25
const FINAL_BATCH := 220.0
const FINALE := 244.0
const FINAL_HANDOFF := 250.0
const COMPANY_POSE := 254.0

const OPENING := MorningRushOpening.LINES
const CODA := [
	["r15", "r15_01_eli", "Eli", "Is it always like that?"],
	["r15", "r15_02_slenderman", "Slenderman", "Not always."],
	["r15", "r15_03_slenderman", "Slenderman", "Sometimes it's busier."],
	["r15", "r15_04_ruth", "Ruth", "Sit yourselves down a minute. You've earned it."],
]

# Vocal attacks and guitar phrases measured against the supplied WAV stems.
const SHOTS := {
	0.0: "r01",
	4.0: "r02",
	24.0: "r03",
	28.25: "r04",
	54.0: "r05",
	61.0: "r06",
	80.25: "r07",
	104.0: "r08",
	124.0: "r09",
	144.25: "r10",
	FINAL_BATCH: "r13",
	FINALE: "r14",
	FINAL_HANDOFF: "r14a",
	COMPANY_POSE: "r14b",
}
const CHOIR_SHOTS: Array[Dictionary] = [
	{
		"time": QUIET_CHOIR, "id": "r12-knead",
		"camera": Vector4(0.53, 0.62, 0.020, 0.010),
		"effort_a": Vector4(0.30, 0.74, 0.006, 0.038),
		"effort_b": Vector4(0.69, 0.74, -0.022, 0.029),
	},
	{
		"time": 205.32, "id": "r12-relay",
		"camera": Vector4(0.56, 0.55, 0.029, -0.018),
		"effort_a": Vector4(0.46, 0.72, 0.021, -0.021),
		"effort_b": Vector4(0.73, 0.64, 0.021, -0.021),
	},
	{
		"time": 210.12, "id": "r12-counter",
		"camera": Vector4(0.57, 0.55, 0.028, -0.006),
		"effort_a": Vector4(0.52, 0.66, 0.032, -0.024),
		"effort_b": Vector4(0.64, 0.72, 0.027, -0.018),
	},
	{
		"time": 215.68, "id": "r12-turning-point",
		"camera": Vector4(0.50, 0.58, 0.022, -0.015),
		"effort_a": Vector4(0.21, 0.79, 0.033, -0.010),
		"effort_b": Vector4(0.60, 0.63, 0.030, -0.024),
	},
]
const ORDER := {
	0.0: "First orders in\nCooled rolls ready",
	24.0: "Queue growing\nMore orders on the rail",
	54.0: "Packing cooled rolls\nNext batch at the oven",
	144.25: "Orders still coming\nThe crew keeps pace",
	QUIET_CHOIR: "",
	FINAL_BATCH: "Final batch in the oven",
	FINALE: "Final batch cooled\nLast bags checked and packed",
	FINAL_HANDOFF: "Last order handed over\nNo orders pending",
	COMPANY_POSE: "",
}


static func song_cues() -> Array[CinematicCue]:
	var cues: Array[CinematicCue] = []
	for seconds: float in SHOTS:
		cues.append(_cue(seconds, &"bakery_shot", {"id": SHOTS[seconds]}))
	for index in CHOIR_SHOTS.size():
		var shot := CHOIR_SHOTS[index]
		var next_time: float = CHOIR_SHOTS[index + 1]["time"] if index + 1 < CHOIR_SHOTS.size() else FINAL_BATCH
		cues.append(_cue(shot["time"], &"bakery_shot", {
			"id": shot["id"],
			"slow_until": next_time + MP3_LEAD,
			"camera": shot["camera"],
			"effort_a": shot["effort_a"],
			"effort_b": shot["effort_b"],
		}))
	for seconds: float in ORDER:
		cues.append(_cue(seconds, &"bakery_order", {"status": ORDER[seconds]}))
	cues.append(_cue(GUITAR_SOLO, &"eli_flow", {"end": QUIET_CHOIR + MP3_LEAD}))
	cues.append(_cue(QUIET_CHOIR, &"rhythm_visibility", {"visible": false}))
	cues.append(_cue(FINAL_BATCH, &"rhythm_visibility", {"visible": true}))
	cues.append(_cue(FINAL_HANDOFF, &"rhythm_visibility", {"visible": false}))
	return cues


static func _cue(seconds: float, action: StringName, payload: Dictionary) -> CinematicCue:
	var cue := CinematicCue.new()
	cue.seconds = seconds + MP3_LEAD if seconds > 0.0 else 0.0
	cue.action = action
	cue.payload = payload
	return cue
