extends Node3D

const Bass := preload("res://scripts/gameplay/night/petition.gd")
const Tenor := preload("res://scripts/gameplay/night/doubt.gd")
const Blocking := preload("res://scripts/gameplay/night/blocking.gd")

var freddy := Bass.new()
var accuser := Tenor.new()


func build() -> void:
	add_child(freddy)
	add_child(accuser)
	act(-1, 0, 0, 0)


func act(q: int, p: float, t: float, mouth: float) -> void:
	var cue := Blocking.new(q, p, t)
	var bass := q in [-4, -5, -7, -9, -12] or (q >= 1 and q <= 13 and q % 2 == 1)
	var tenor := q in [-6, -8, -11, 16, 18] or (q >= 2 and q <= 12 and q % 2 == 0)
	freddy.play(cue, mouth if bass else 0.0)
	accuser.play(cue, mouth if tenor else 0.0, bear_face())


func bear_face() -> Vector3:
	return freddy.head.to_global(Vector3(0, 0.062, 0.34))


func man_face() -> Vector3:
	return accuser.head.to_global(Vector3(0, 0.199, 0.193))


func hand() -> Vector3:
	return accuser.left.to_global(Vector3(0, -0.079, 0))
