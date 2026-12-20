extends RefCounted

const Court := preload("res://scripts/gameplay/courtroom/court.gd")
const Dialogue := preload("res://scripts/gameplay/truth/dialogue.gd")
const Witness := preload("res://scripts/gameplay/truth/testimony.gd")
const Timeline := preload("res://scripts/gameplay/truth/timeline.gd")
const Score := preload("res://scripts/gameplay/truth/score.gd")
const T := Score.TIMES
const W := Score.WORDS
const LAUNCH := Timeline.COLLAPSE_WAVES
const BURST_HOLD := 0.69
const EYES := Vector3(3.15, 1.81, 0.06)
const ENTRANCE_TIMES := [0.0, 4.84, 6.53, 8.19, 9.64, 11.43, 18.9, Dialogue.WALK_START]
const ENTRANCE := ["point", "bow", "listen", "officer", "bench", "doors", "threshold"]
const OATH := ["", "threshold", "bench", "judge", "nod", "answer", "bench",
	"slender", "answer", "judge", "cross", "clerk", "oath"]
const VERDICT := ["wide", "fury", "judge", "bench", "witness", "close", "clerk", "officer",
	"bakers", "witness", "judge", "wide", "bench", "slender", "judge", "rows", "bench",
	"cross", "home", "exit"]
# Use one timed take across adjacent phrases so the camera never resets on a lyric.
const SONG_SHOTS := [
	[0.0, "oath"], [W[1][2], "slender"], [W[1][-1] + 0.37, "nod"], [T[2], "close"],
	[T[3], "memory"], [W[7][6], "eli"], [T[8], "memory"], [T[9], "wave"],
	[W[9][-1] + 0.45, "rows"], [T[10], "memory"], [T[11], "witness"], [W[11][-1] + 0.22, "eli"],
	[T[12], "track"], [W[12][4], "slender"], [T[13], "wave"], [T[13] + 1.22, "sweep"],
	[W[13][-1], "officer"],
	[LAUNCH[0], "burst"], [LAUNCH[0] + BURST_HOLD, "sweep"],
	[T[15], "hero"], [W[15][4], "eli"], [W[15][6], "rows"], [W[15][-1], "hero"],
	[T[16], "restore"], [W[17][3], "judge"], [T[18], "close"], [W[19][-2], "slender"],
	[T[20], "track"], [T[20] + 1.38, "sweep"], [W[21][1], "slender"], [W[21][-1], "eli"], [T[22], "witness"],
	[LAUNCH[1], "burst"], [LAUNCH[1] + BURST_HOLD, "sweep"], [W[23][2], "fury"], [W[23][5], "hero"],
	[T[24], "memory"], [T[26], "hero"], [W[26][-1], "fury"], [W[27][3], "officer"], [W[27][6], "hero"],
	[T[28], "restore"], [W[28][3], "judge"], [T[29], "memory"], [T[30], "close"], [T[31], "slender"],
	[LAUNCH[2], "burst"], [LAUNCH[2] + BURST_HOLD, "sweep"], [W[31][7], "alibi"], [T[32], "close"],
	[T[33], "fury"], [W[34][1], "track"], [W[35][5], "slender"], [W[35][-2], "hero"],
	[W[36][-2], "fury"], [T[37], "hero"], [W[37][2], "eli"], [T[38], "final"],
]
var court: Court
var shot := ""
var progress := 0.0
var _song_times := PackedFloat64Array()


func _init() -> void:
	for take: Array in SONG_SHOTS:
		_song_times.append(take[0])
	_song_times.append(Score.DURATION)


func frame(c: Dictionary) -> void:
	var i: int = c.line
	var p: float = c.phase
	if c.act == "pre":
		shot = OATH[i]
		if i == 0:
			var k := clampi(ENTRANCE_TIMES.bsearch(c.time, false) - 1, 0, ENTRANCE.size() - 1)
			shot = ENTRANCE[k]
			p = inverse_lerp(ENTRANCE_TIMES[k], ENTRANCE_TIMES[k + 1], c.time)
		elif i == 1 and c.motion and c.time >= 24.1:
			shot = "approach"
	elif c.act == "out":
		shot = VERDICT[i]
		if i == 10 and p > 0.55:
			shot = "slender"
		elif i == 15 and p > 0.56:
			shot = "fury"
		elif i == 16 and p > 0.72:
			shot = "witness"
	else:
		var k := clampi(_song_times.bsearch(c.time, false) - 1, 0, SONG_SHOTS.size() - 1)
		shot = SONG_SHOTS[k][1]
		p = inverse_lerp(_song_times[k], _song_times[k + 1], c.time)
	progress = 0.5 if c.motion else smoothstep(0, 1, p)
	_compose(c)


func _aim(eye: Vector3, target: Vector3, lens: float, iris := 0.0, roll := 0.0) -> void:
	court._aim(eye, target, lens, roll, iris)


func _compose(c: Dictionary) -> void:
	var p := progress
	match shot:
		"point":
			var settle := 0.0 if c.motion else smoothstep(0.10, 1.0, p)
			_aim(Vector3(-1.15, 0.85, 3.31).lerp(Vector3(-2.18, 1.50, 5.52), settle),
				Vector3(0.13, 1.314, 7.73).lerp(Vector3(0.72, 1.79, 8.48), settle),
				lerpf(37.4, 41, settle), 0, lerpf(-10.42, -3.0, settle))
		"doors":
			_aim(Vector3(-0.28 + p * 0.19, 0.94, 5.47 + p * 1.35), Vector3(0, 1.95, 14.02), 39)
		"threshold":
			_doorway(c.time, c.motion)
		"bow":
			_aim(Vector3(-0.47, 1.25 + 0.41 * p, 5.88), Vector3(-2.44, 1.56, 4.35), 34, 6)
		"listen":
			_aim(Vector3(-0.49, 1.43, 7.52 - 0.2 * p), Vector3(-2.12, 1.28, 6.69), 35, 6)
		"officer":
			_aim(Vector3(1.69, 1.08, 2.46), Vector3(5.64, 1.29, 2.11), 39)
		"bench":
			_aim(Vector3(1.41 - p * 0.27, 2.16, 0.39), Vector3(0, 1.962 + 0.118 * p, -1.65), 32, 6)
		"judge":
			_aim(Vector3(-1.72 + 0.35 * p, 2.23, 0.86), Vector3(-0.02, 2.01, -1.65), 32, 5)
		"approach":
			_aim(Vector3(0.66, 1.53, -0.32), Vector3(-0.15, 1.28, 5.23), 39)
		"answer":
			_aim(Vector3(-1.49 + p * 0.30, 1.65, -0.34), Vector3(-0.25, 1.47, 1.35), 37, 7)
		"cross":
			var reach := 1.0 - p if c.act == "out" else p
			_aim(Vector3(-1.68 + 2.5 * p, 2.44, 4.92), Vector3(0.46 + 2.04 * reach, 1.38, 0), 36)
		"clerk":
			_aim(Vector3(-2.75, 1.71, 2.74), Vector3(-4.11, 1.14, -0.12), 31, 7)
		"slender":
			_aim(Vector3(-0.34, 1.44, 2.28 + p * 0.28), Vector3(-2.45, 1.44, 4.25), 32, 5)
		"eli":
			_aim(Vector3(-0.76, 1.31, 4.43), Vector3(-2.12, 1.18, 6.69), 34, 4)
		"nod":
			_aim(Vector3(2.42, 1.94, 4.23 + 0.31 * p), Vector3(1.12, 1.85, 7.44), 36, 5)
		"fury":
			_aim(Vector3(2.11, 1.85, 4.56 + 0.37 * p), Vector3(1.12, 1.71, 7.43), 34, 5, -4.5)
		"bakers":
			_aim(Vector3(1.72, 1.56, 3.61), Vector3(2.64, 1.21, 6.68), 34, 3)
		"rows":
			_aim(Vector3(-1.09, 1.87, 5.21), Vector3(-3.58 - 0.69 * p, 1.24, 8.71), 41)
		"wide":
			_aim(Vector3(-0.31, 3.41, 6.63 - p * 0.86), Vector3(0.35, 1.16, -0.46), 47)
		"home":
			_aim(Vector3(-3.8, 2.16, 5.15), Vector3(-1, 1.79, 5.47), 43)
		"exit":
			_aim(Vector3(-0.64, 2.46, 2.86 + p * 1.98), Vector3(0, 1.51, 9.8), 44)
		"oath":
			var oath := 1.0 if c.act == "song" and not c.motion else p
			_aim(Vector3(1.96 + oath * 0.34, 2.09, 2.76), EYES, 31, 4)
		"close":
			_aim(Vector3(2.05 + p * 0.28, 2.09, 2.15), EYES - Vector3.UP * 0.05, 30, 6)
		"memory":
			_aim(Vector3(2.75 - p * 0.26, 2.01, 3.11), EYES + Vector3(0.82, 0, 0), 32)
		"wave":
			_aim(Vector3(2.28 - 0.4 * p, 1.65, 3.69), EYES, 29)
		"burst":
			_aim(Vector3(1.25 - 0.11 * p, 1.57 + 0.23 * p, 4.42 + 0.47 * p),
				Vector3(3.16, 1.48, 0.0), 38 + 5 * p)
		"sweep":
			_aim(Vector3(-2.26 + p * 0.56, 6.36 - p * 0.30, 13.10 - p * 0.47),
				Vector3(0.69, 1.29, 4.45), 54)
		"track":
			_aim(Vector3(1.52 - 2.47 * p, 1.73 + p * 0.41, 3.52 + 3.98 * p),
				EYES - Vector3(1.66 * p, 0.29 * p, 0), 36 + 8 * p)
		"restore":
			_aim(Vector3(2.69, 1.55, 3.63).lerp(Vector3(-0.49, 2.51, 6.73), p),
				EYES.lerp(Vector3(1.42, 1.48, -0.12), p), lerpf(29, 44, p), 0, -2.4 * (1.0 - p))
		"hero":
			_aim(Vector3(2.29 + p * 0.4, 1.55, 3.88 - p * 0.25), EYES, 29, 0, -2.4)
		"final":
			var arc := 0.30 if c.motion else sin(PI * smoothstep(T[-1], Score.ENDS[-1], c.time))
			_aim(Vector3(2.71 - arc * 2.71, 1.65 + 2.38 * arc, 3.65 + arc * 7.78),
				EYES - Vector3(2.92 * arc, 0.14 * arc, 0), 31 + 16 * arc)
		_:
			_aim(Vector3(1.68 + 0.96 * p, 1.97, 3.11), EYES, 31, 5)


func _doorway(seconds: float, still: bool) -> void:
	var portal := Vector3(0.03, 1.92, 14.02)
	if still:
		_aim(Vector3(0.42, 1.20, 8.13), portal, 42)
		return
	var near := smoothstep(18.9, 21.85, seconds)
	var dolly := smoothstep(22.18, Dialogue.WALK_END, seconds)
	var mark := Witness.aisle_mark(seconds)
	var eye := Vector3(lerpf(0.49 - 0.12 * near, 0.67, dolly),
		lerpf(1.16, 1.57, dolly), lerpf(8.46 + 0.50 * near, -0.32, dolly))
	var subject := Vector3(mark.x, 1.15 + 0.23 * dolly, mark.z)
	_aim(eye, portal.lerp(subject, smoothstep(21.24, 24.35, seconds)), lerpf(42, 38, dolly), 3 * dolly)
