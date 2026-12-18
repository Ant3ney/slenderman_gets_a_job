extends Node3D

const Timeline := preload("res://scripts/gameplay/creed/timeline.gd")
const Sheet := preload("res://scripts/gameplay/creed/cue_sheet.gd")
const Vocals := preload("res://scripts/gameplay/creed/vocals.gd")

var company := preload("res://scripts/gameplay/creed/company.gd").new()
var town := preload("res://scripts/gameplay/creed/town.gd").new()
var camera := preload("res://scripts/gameplay/creed/camera.gd").new()
var timeline := Timeline.new()


func build() -> void:
	add_child(town)
	town.build()
	add_child(company)
	company.build()
	add_child(camera)
	camera.current = true


func dialogue(closing: bool, progress: float, time: float, mouth: float) -> void:
	var verse := Timeline.OUTRO if closing else Timeline.INTRO
	var z := 96.0 if closing else 0.0
	town.play(verse, progress, time, z, GamePrefs.reduced_motion, GamePrefs.reduced_effects)
	company.play(verse, progress, time, z, 0.0, mouth, GamePrefs.reduced_motion)
	camera.dialogue(company, closing, progress)


func sing(time: float) -> int:
	timeline.sample(time)
	var q := timeline.verse
	var p := timeline.progress
	var z := timeline.z
	var reduced := GamePrefs.reduced_motion
	var laughing := (q == Timeline.INTERLUDE and time < 186.9
		or time >= 350.835 and time < 354.7 or time >= 366.74 and time < 368.08)
	var mouth := Vocals.level(time) if timeline.line >= 0 or laughing else 0.0
	town.play(q, p, time, z, reduced, GamePrefs.reduced_effects)
	company.play(q, p, time, z, Sheet.beat_at(time), mouth, reduced)
	camera.frame(company, timeline, time)
	return timeline.line
