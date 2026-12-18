extends Node3D

var town := preload("res://scripts/gameplay/march/town.gd").new()
var company := preload("res://scripts/gameplay/march/company.gd").new()
var camera := preload("res://scripts/gameplay/march/camera.gd").new()
var timeline := preload("res://scripts/gameplay/march/timeline.gd").new()


func build() -> void:
	add_child(town)
	town.build()
	add_child(company)
	company.build()
	add_child(camera)
	camera.current = true


func speech(index: int, elapsed: float) -> void:
	timeline.speech(index, elapsed)
	_pose()


func march(seconds: float) -> int:
	var line := timeline.song(seconds)
	_pose()
	return line


func _pose() -> void:
	town.play(timeline.cue)
	company.play(timeline.cue)
	camera.frame(timeline.cue)
