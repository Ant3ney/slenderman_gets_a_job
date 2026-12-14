class_name ScoreManager
extends RefCounted

signal changed

enum Judgment { PERFECT, GOOD, MISS }

const PERFECT_POINTS := 1000
const GOOD_POINTS := 700
const COMBO_STEP := 10
const MAX_MULTIPLIER := 4

var score := 0
var combo := 0
var highest_combo := 0
var perfect := 0
var good := 0
var misses := 0


func reset() -> void:
	score = 0
	combo = 0
	highest_combo = 0
	perfect = 0
	good = 0
	misses = 0
	changed.emit()


func multiplier() -> int:
	@warning_ignore("integer_division")
	return mini(1 + combo / COMBO_STEP, MAX_MULTIPLIER)


func judged_notes() -> int:
	return perfect + good + misses


func accuracy() -> float:
	var count := judged_notes()
	return (perfect + good * 0.7) / count if count > 0 else 0.0


func record(rating: Judgment) -> void:
	match rating:
		Judgment.PERFECT:
			perfect += 1
		Judgment.GOOD:
			good += 1
		Judgment.MISS:
			misses += 1
			combo = 0
			changed.emit()
			return

	combo += 1
	highest_combo = maxi(highest_combo, combo)
	var points := PERFECT_POINTS if rating == Judgment.PERFECT else GOOD_POINTS
	score += points * multiplier()
	changed.emit()
