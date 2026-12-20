extends RefCounted

const Score := preload("res://scripts/gameplay/truth/score.gd")
const Dialogue := preload("res://scripts/gameplay/truth/dialogue.gd")
const Pressure := preload("res://scripts/gameplay/truth/pressure.gd")
const Vocals := preload("res://scripts/gameplay/truth/vocals.gd")
const T := Score.TIMES
const W := Score.WORDS
const END := Score.ENDS
const COLLAPSE_WAVES := [T[14], T[23], W[31][4]]
const COLLAPSE_LEAD := 1.28
# Each pair specifies a vocal accent and the strength of its wave.
const FRONTS := [
	Vector2(W[2][-1], 0.22), Vector2(W[9][-1], 0.38),
	Vector2(T[13], 0.63), Vector2(COLLAPSE_WAVES[0], 0.96), Vector2(W[15][5], 0.91),
	Vector2(T[20], 0.96), Vector2(W[21][-1], 0.68), Vector2(COLLAPSE_WAVES[1], 1.0),
	Vector2(T[27], 0.77), Vector2(COLLAPSE_WAVES[2], 0.9), Vector2(T[33], 0.88),
	Vector2(T[35], 0.83), Vector2(T[37], 0.74), Vector2(W[38][-1], 1.0),
	Vector2(W[39][-1], 0.86),
]
const PRESSURE := [
	[0, 0], [W[2][-1], 0.09], [T[3], 0], [T[8], 0], [W[8][2], 0.18],
	[W[9][1], 0.29], [T[10], 0.21], [T[11], 0.27], [W[11][-1], 0.43],
	[W[12][1], 0.61], [W[13][1], 0.78], [W[14][-1], 0.89], [T[15], 0.94],
	[END[15], 1], [T[16] + 0.64, 0.17], [T[17], 0],
	[T[20] - 0.1, 0], [T[20] + 0.14, 0.84], [T[22], 0.58], [T[23], 1],
	[END[23], 0.93], [T[25], 0.57], [T[26], 0.83], [W[27][5], 1],
	[END[27], 0.64], [T[28], 0.1], [T[29], 0], [W[31][4] - 0.08, 0],
	[W[31][4] + 0.18, 0.88], [T[32], 0.96], [W[32][1], 0.64], [T[33], 0.83],
	[T[34], 0.94], [T[35], 0.77], [W[35][-1], 1], [T[36], 0.65], [T[37], 0.78],
	[W[38][-1], 1], [T[39], 0.55], [W[39][5], 0.7], [W[39][-1], 1],
	[END[39], 0.94], [Score.LAST_CHORD, 0.18], [Score.LAST_CHORD + 2, 0],
]
const FOLD := [
	[0, 0], [COLLAPSE_WAVES[0] + COLLAPSE_LEAD, 0], [W[14][1], 0.23], [W[14][-1], 0.52],
	[T[15], 0.79], [W[15][5], 1], [END[15], 1], [T[16] + 1, 0.58], [T[17] + 1, 0],
	[COLLAPSE_WAVES[1] + COLLAPSE_LEAD, 0], [W[23][1] + 0.66, 0.44],
	[W[23][2] + 0.36, 0.91], [W[23][-1], 1],
	[T[25], 0.65], [T[27], 0.91], [W[27][-1], 1], [END[27], 0.8], [T[28] + 3, 0],
	[COLLAPSE_WAVES[2] + COLLAPSE_LEAD, 0], [W[31][6], 0.49], [T[32], 0.96], [T[33], 0.78], [T[34], 1],
	[T[35], 0.67], [W[35][-1], 1], [T[36], 0.79], [W[38][-1], 1],
	[W[39][1], 0.67], [W[39][-1], 1], [END[39], 1], [Score.LAST_CHORD, 0.21],
	[Score.LAST_CHORD + 2, 0],
]


static func _cue(act: String, i: int, t: float, elapsed: float, duration: float) -> Dictionary:
	return {
		"act": act, "time": t, "line": i, "elapsed": elapsed,
		"phase": clampf(elapsed / duration, 0, 1), "role": "", "voice": 0.0,
		"motion": GamePrefs.reduced_motion, "effects": GamePrefs.reduced_effects,
		"pressure": 0.0, "fold": 0.0, "spin": 0.0, "pulse": 0.0,
		"second": 0.0, "waves": [], "tail": 0.0,
	}


static func speech(out: bool, i: int, elapsed: float) -> Dictionary:
	var times := Dialogue.OUT_TIMES if out else Dialogue.PRE_TIMES
	var lines := Dialogue.OUT if out else Dialogue.PRE
	var t := elapsed
	for j in i:
		t += times[j]
	var c := _cue("out" if out else "pre", i, t, elapsed, times[i])
	if lines.has(i):
		c.role = lines[i][0]
		c.voice = Vocals.level(elapsed, lines[i][4])
	return c


static func song(t: float) -> Dictionary:
	var i := T.bsearch(t, false) - 1
	var start: float = T[i] if i >= 0 else 0.0
	var finish: float = T[i + 1] if i + 1 < T.size() else END[-1]
	var c := _cue("song", i, t, t - start, finish - start)
	if i >= 0 and t < END[i]:
		c.role = Score.SINGER
		c.voice = Vocals.level(t)
	c.tail = smoothstep(END[-1], Score.DURATION, t)
	c.second = float(i >= 20)
	c.pressure = _sample(PRESSURE, t)
	c.fold = _sample(FOLD, t)
	c.spin = _sample(FOLD, t, true) * 1.42
	# Sample the handful of active waves directly so seeks and pauses restore the wake.
	for index in range(FRONTS.size() - 1, -1, -1):
		var accent: Vector2 = FRONTS[index]
		var age := t - accent.x
		if age < 0.0:
			continue
		if age > Pressure.MAJOR_MAX_AGE:
			break
		var major := accent.y >= Pressure.MAJOR_STRENGTH
		if not major and age > Pressure.MAX_AGE:
			continue
		c.waves.append(Vector2(age, accent.y))
		var pulse := smoothstep(0.0, 0.28, age) * (1.0 - smoothstep(0.28, 0.96, age))
		c.pulse = maxf(c.pulse, pulse * accent.y * (1.65 if major and not c.motion else 1.0))
	return c


# Integrating the smoothstep analytically keeps spin continuous at a change
# of speed and gives the same angle after a seek or a skipped frame.
static func _sample(points: Array, t: float, integral := false) -> float:
	var area := 0.0
	for i in range(1, points.size()):
		var a: Array = points[i - 1]
		var b: Array = points[i]
		var length: float = b[0] - a[0]
		if t <= b[0]:
			var x: float = (t - a[0]) / length
			if integral:
				return area + length * (a[1] * x + (b[1] - a[1]) * x * x * x * (1.0 - x * 0.5))
			return lerpf(a[1], b[1], smoothstep(0, 1, x))
		area += length * 0.5 * (a[1] + b[1])
	return area if integral else points[-1][1]
