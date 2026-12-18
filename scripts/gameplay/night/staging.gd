extends Node3D

const Passage := preload("res://scripts/gameplay/night/passage.gd")
const Company := preload("res://scripts/gameplay/night/company.gd")
const Camera := preload("res://scripts/gameplay/night/camera.gd")

var swarm := preload("res://scripts/gameplay/night/swarm.gd").new()
var company := Company.new()
var camera := Camera.new()
var passage := Passage.new()


func build() -> void:
	add_child(passage)
	add_child(swarm)
	add_child(company)
	company.build()
	# The small bounce boards by the lantern should not wash out the shadow
	# on the visitor's far cheek when he steps into the light.
	for part: MeshInstance3D in company.freddy.find_children("*", "MeshInstance3D", true, false):
		part.layers = 2
	add_child(camera)
	camera.current = true


func show_cue(q: int, p: float, t: float, mouth: float) -> void:
	company.act(q, p, t, mouth)
	swarm.play(t if q > 0 and q <= 14 else 0.0, company.man_face())
	passage.illuminate(q, p, t)
	camera.frame(company, q, p, t)
