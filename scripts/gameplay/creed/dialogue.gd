extends RefCounted

const READINESS := 6
const RETURN := 7
const EMPTY := 11
const MARKS := [0.0, 0.16, 0.28, 0.44, 0.55, 0.8, 0.95, 0.0, 0.16, 0.36, 0.54, 0.84]
const DURATIONS := [2.9, 2.0, 2.6, 2.1, 3.85, 2.5, 2.3, 2.5, 3.25, 2.7, 5.4, 3.0]
const TAKES := "res://assets/audio/dialogue/creed/"
const LINES := {
	1: ["Freddy", "My friends.", preload(TAKES + "pre01_freddy.mp3"), 2.9],
	2: ["Freddy", "Listen to that silence.", preload(TAKES + "pre02_freddy.mp3"), 8.2],
	3: ["Monster", "They sleep.", preload(TAKES + "pre03_monster.mp3"), 5.8],
	4: ["Freddy", "They have forgotten what a monster is.", preload(TAKES + "pre04_freddy.mp3"), -0.3],
	5: ["Freddy", "Let us remind them.", preload(TAKES + "pre05_freddy.mp3"), 2.2],
	8: ["Monster", "And what shall they remember?", preload(TAKES + "post08_monster.mp3"), 0.7],
	9: ["Freddy", "Not us.", preload(TAKES + "post09_freddy.mp3"), 0.6],
}
const LEVELS := {
	1: "000001149985323349876443222211100000",
	2: "00001125799886339635886847786799963553236754432100",
	3: "00110147755989985444432210165221111100",
	4: "00003369878767972112763220499996325766555664666568798988543321335544225654432122211100",
	5: "000001126776533322589999976544423343321111100000",
	8: "0145555334346314555563589879999852485322222111000000",
	9: "0000016999988754315865332222221210000000",
}


static func progress(cue: int, seconds: float) -> float:
	var finish: float = 1.0 if cue in [READINESS, EMPTY] else MARKS[cue + 1]
	return lerpf(MARKS[cue], finish, clampf(seconds / DURATIONS[cue], 0.0, 1.0))


static func clock(cue: int, seconds: float) -> float:
	for i in range(RETURN if cue >= RETURN else 0, cue):
		seconds += DURATIONS[i]
	return seconds


static func mouth(cue: int, seconds: float) -> float:
	if not LEVELS.has(cue):
		return 0.0
	var samples: String = LEVELS[cue]
	var frame := seconds * 25.0
	var i := floori(frame)
	if i + 1 >= samples.length():
		return 0.0
	return (lerpf(samples.unicode_at(i), samples.unicode_at(i + 1), frame - i) - 48) / 9.0
