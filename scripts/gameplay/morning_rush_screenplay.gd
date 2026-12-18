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
	{"time": QUIET_CHOIR, "id": "r12-knead"},
	{"time": 205.32, "id": "r12-relay"},
	{"time": 210.12, "id": "r12-counter"},
	{"time": 215.68, "id": "r12-turning-point"},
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
