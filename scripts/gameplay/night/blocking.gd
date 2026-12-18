extends RefCounted

const WARM := Vector3(-2.43, 1.73, 2.6)
const LANTERN := Vector3(-0.72, 0, 0.12)

var q: int
var x: float
var t: float
var quiet: bool
var _order: int


func _init(cue: int, progress: float, seconds: float) -> void:
	q = cue
	x = progress * (6.0 if cue >= 1 and cue <= 13 else 1.0)
	t = seconds
	quiet = GamePrefs.reduced_motion
	_order = _index(q)


static func _index(cue: int) -> int:
	return -14 - cue if cue < 0 else cue


# Song positions count lyric lines from zero. Dialogue positions run 0 to 1.
func after(cue: int, start: float, finish: float) -> float:
	if cue == q:
		return smoothstep(start, finish, x)
	return 1.0 if _order > _index(cue) else 0.0


func hold(cue: int, start: float, up: float, down: float, finish: float) -> float:
	if cue != q:
		return 0.0
	return smoothstep(start, up, x) - smoothstep(down, finish, x)


func accent(cue: int, start: float, peak: float, finish: float) -> float:
	return hold(cue, start, peak, peak, finish)


# The planted shoe stays on its mark while the advancing shoe swings past it.
# A seek lands on the same joint angles without replaying the earlier steps.
class Walk:
	var center: Vector3
	var feet: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
	var swing := 0.0

	func _init(at: Vector3) -> void:
		center = at

	func travel(goal: Vector3, progress: float, count: int, height: float) -> void:
		if progress <= 0:
			return
		if progress >= 1:
			center = goal
			return
		var path := goal - center
		var phase := progress * count
		var step := floori(phase)
		var u := phase - step
		var moving := step % 2
		var from := maxf(0.0, step - 1.0)
		var to := minf(count - 1.0, step + 1.0)
		var landing := lerpf(from, to, smoothstep(0, 1, u))
		var lift := sin(PI * u)
		var body := lerpf((from + step) * 0.5, (to + step) * 0.5, u)
		feet[moving] = path * ((landing - body) / (count - 1)) + Vector3.UP * lift * height
		feet[1 - moving] = path * ((step - body) / (count - 1))
		center += path * (body / (count - 1))
		swing = (moving * 2 - 1) * lift
