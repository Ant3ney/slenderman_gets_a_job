extends RefCounted

var _start: Transform3D
var _lens: float
var _distance: float
var _depth: float


func capture(camera: Camera3D, distance: float, depth: float) -> void:
	_start = camera.transform
	_lens = camera.fov
	_distance = distance
	_depth = depth


# Turn around the point in focus. A straight line between two profile shots
# would run through the performer. Geometric distance keeps a push-in even.
func blend(camera: Camera3D, distance: float, depth: float, weight: float, widen := 0.0) -> Vector2:
	var from := _start.origin - _start.basis.z * _distance
	var to := camera.position - camera.basis.z * distance
	var facing := _start.basis.slerp(camera.basis, weight)
	var travel := _distance * pow(distance / _distance, weight)
	travel *= 1.0 + widen * 4.0 * weight * (1.0 - weight)
	if camera.position.is_equal_approx(_start.origin):
		camera.basis = facing
	else:
		camera.transform = Transform3D(facing, from.lerp(to, weight) + facing.z * travel)
	camera.fov = lerpf(_lens, camera.fov, weight)
	return Vector2(travel, lerpf(_depth, depth, weight))
