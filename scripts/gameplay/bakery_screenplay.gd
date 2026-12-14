class_name BakeryScreenplay
extends RefCounted

const ACCIDENT_START := 142.55
const ACCIDENT_END := 153.05
const ARRIVAL := 133.9
const ADMISSION := 164.2
const RECOUNT := 211.1
const FINALE := 224.0
const DELIVERY := 227.35
const COMPANY_CALL := 229.6

const OPENING := [
	["s02", "s02_01_ruth", "Ruth", "Eli Turner?"],
	["s02", "s02_02_eli", "Eli", "Yes, ma’am. First job. I got here early."],
	["s02", "s02_03_ruth", "Ruth", "Good. You’re on the clock. Apron’s by the sink. Twelve rolls for the hall at seven. The man at the bench will show you how we do them."],
	["s03", "s03_01_slenderman", "Slenderman", "Morning, Eli. You’re going to want to turn that apron around."],
	["s03", "s03_02_eli", "Eli", "You’re Slenderman. You used to go around killing people."],
	["s03", "s03_03_slenderman", "Slenderman", "I did terrible things. That was my old life. I’ve changed how I live."],
	["s03", "s03_04_eli", "Eli", "How does that happen? How do you go from the woods to making bread?"],
	["s03", "s03_05_slenderman", "Slenderman", "First you get up before the bread."],
]
const CODA := [
	["s30", "s30_01_ruth", "Ruth", "You told me while we had time to fix it. Can you come back tomorrow?"],
	["s30", "s30_02_eli", "Eli", "What time?"],
	["s30", "s30_03_slenderman", "Slenderman", "A quarter to five."],
	["s30", "s30_04_eli", "Eli", "I’ll be here. Want me to put the kettle on?"],
	["s30", "s30_05_slenderman", "Slenderman", "I’d like that."],
]

# Shot changes share the recording clock with the gameplay chart.
const SHOTS := {
	0.0: "s04",
	10.0: "s05",
	23.8: "s06",
	34.1: "s07",
	43.7: "s08",
	53.26: "s09",
	58.02: "s10",
	67.66: "s11",
	77.1: "s12",
	86.44: "s13",
	95.88: "s14",
	100.64: "s14a",
	105.3: "s15",
	110.02: "s15a",
	114.94: "s16",
	124.6: "s17",
	ARRIVAL: "s18",
	ACCIDENT_START: "s19",
	ACCIDENT_END: "s20",
	ADMISSION: "s21",
	169.26: "s22",
	179.04: "s23",
	192.42: "s24",
	196.7: "s24a",
	201.9: "s25",
	206.24: "s25a",
	RECOUNT: "s26",
	FINALE: "s27",
	DELIVERY: "s27a",
	COMPANY_CALL: "s28",
	231.58: "s28a",
	235.12: "s29",
}
const MEMORIES := ["s06", "s07", "s08", "s09", "s10", "s11", "s12", "s13"]
const ORDER := {
	ARRIVAL: "Tray  6 + 6 = 12\nLedger  12 · Unverified",
	147.2: "One roll was discarded.\nLedger  12 · Unverified",
	ACCIDENT_END: "Tray  6 + 5 = 11\nLedger  12 · Unverified",
	ADMISSION: "Tray  6 + 5 = 11\nLedger corrected to 11",
	176.1: "Spare roll added\nLedger  11 · Unverified",
	RECOUNT: "First row  6\nLedger  11 · Unverified",
	215.88: "Tray  6 + 6 = 12\nLedger  12 · Verified",
	FINALE: "Bag sealed\nLedger  12 · Verified",
	DELIVERY: "Order delivered\nLedger  12 · Verified",
	COMPANY_CALL: "",
}


static func song_cues() -> Array[CinematicCue]:
	var cues: Array[CinematicCue] = []
	for seconds: float in SHOTS:
		cues.append(_cue(seconds, &"bakery_shot", {"id": SHOTS[seconds]}))
	for seconds: float in ORDER:
		cues.append(_cue(seconds, &"bakery_order", {"status": ORDER[seconds]}))
	return cues


static func _cue(seconds: float, action: StringName, payload: Dictionary) -> CinematicCue:
	var cue := CinematicCue.new()
	cue.seconds = seconds
	cue.action = action
	cue.payload = payload
	return cue
