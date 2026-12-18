extends RefCounted

const Timing := preload("res://scripts/gameplay/tribunal/word_cues.gd")
const FREDDY := 1
const PENNYWISE := 2
const COMPANY := 4


static func singers_for(speaker: String) -> int:
	match speaker:
		"Freddy":
			return FREDDY
		"Pennywise":
			return PENNYWISE
		"Company":
			return PENNYWISE | COMPANY
		"Freddy and company":
			return FREDDY | PENNYWISE | COMPANY
	return 0


static func opening_for(cue_id: String, seconds: float) -> float:
	return word_opening(Timing.WORDS.get(cue_id, []), seconds)


static func word_opening(words: Array, seconds: float) -> float:
	for word: Array in words:
		var start: float = word[0]
		var end: float = word[1]
		if seconds < start:
			break
		if seconds < end:
			var duration := end - start
			var attack := smoothstep(start, start + minf(0.11, duration * 0.37), seconds)
			var release := smoothstep(end - minf(0.15, duration * 0.39), end, seconds)
			return attack * (1.0 - release)
	return 0.0
