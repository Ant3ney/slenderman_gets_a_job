extends RefCounted

const TAKES := "res://assets/audio/dialogue/confrontation/"
const FIRST := -20
const LAST_WORK := -11
const LINES := {
	-19: ["Ruth", "Eli, how did that last batch come out?", preload(TAKES + "bench19_ruth.mp3"), 1.8],
	-17: ["Eli", "Good. This one's got a funny little ear on it.", preload(TAKES + "bench17_eli.mp3"), 2.6],
	-16: ["Slenderman", "That's the rabbit.", preload(TAKES + "bench16_slenderman.mp3"), 1.0],
	-15: ["Eli", "That's a rabbit?", preload(TAKES + "bench15_eli.mp3"), 2.0],
	-14: ["Slenderman", "It was when it went in.", preload(TAKES + "bench14_slenderman.mp3"), 2.9],
	-13: ["Ruth", "Send him down here, Eli. I'll have him with my tea.", preload(TAKES + "bench13_ruth.mp3"), -1.3],
	-1: ["Accuser", "It really is you.", preload(TAKES + "pre01_accuser.mp3"), 5.0],
	-2: ["Slenderman", "Yes.", preload("res://assets/audio/dialogue/passage/07_slenderman.mp3"), 9.0],
	-3: ["Eli", "Sir?", preload(TAKES + "pre03_eli.mp3"), 3.5],
	-8: ["Accuser", "I remember you.", preload(TAKES + "pre08_accuser.mp3"), 1.5],
	32: ["Eli", "Sir...?", preload(TAKES + "post32_eli.mp3"), 4.0],
	34: ["Slenderman", "Give me a moment, lad.", preload(TAKES + "post34_slenderman.mp3"), 3.0],
}

# IDs outside IN00 and Q01 to Q28 run on the dialogue clock, including their pauses.
const DURATIONS := {
	-20: 3.1, -19: 3.04, -18: 1.5, -17: 3.42, -16: 1.64,
	-15: 1.56, -14: 2.27, -13: 3.8, -12: 1.72, -11: 3.9,
	-1: 2.45, -2: 2.0, -3: 1.9, -4: 1.2, -5: 0.68, -6: 0.92, -7: 0.70, -8: 2.8,
	29: 2.65, 30: 3.0, 31: 1.9, 32: 2.4, 33: 2.3, 34: 2.9, 35: 3.4, 36: 1.1, 37: 1.0,
}
const ACTIONS := {
	-18: [3, "Check the rolls"],
	-12: [2, "Slide the roll to Ruth"],
	-5: [0, "Steady the tray"],
	-6: [2, "Slide it onto the ledge"],
	-7: [3, "Check the counter"],
	36: [3, "Look toward the door"],
}
