extends "res://scripts/gameplay/bakery/bakery.gd"


func frame(t: float, _zoom: float) -> void:
	reset()
	bench.hide()
	dressing.hide()
	sun.light_energy = 0.67
	fill.light_energy = 0.29
	camera.environment.ambient_light_energy = 0.29
	var breath := sin(t * 1.9)
	var baker := pose("slender", 0, 0, "rest", t, 0, 3 * sin(t), 1)
	baker.chest.rotation.x = deg_to_rad(17.0 + 1.7 * breath)
	baker.head.position.y = 0.838
	baker.head.rotation_degrees = Vector3(17.0 + 2 * sin(t * 2.4), 4.0 * breath, -15.0 + 2.0 * sin(t))
	baker.hands(Vector3(-0.63, 1.33, 0.94), Vector3(0.63, 1.33, 0.94))
	var center := baker.head.to_global(Vector3(0, 0.284, 0.032))
	aim(center + Vector3(0.08, -0.115, 0.855), center - Vector3.UP * 0.09, 48)
