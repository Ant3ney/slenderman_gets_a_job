extends RefCounted

const Timing := preload("res://scripts/gameplay/tribunal/word_cues.gd")
const FRAME := Vector2(1280, 720)
const REST_GAP := 0.37
const FREDDY := 1
const PENNYWISE := 2
const COMPANY := 4

# Each mouth uses the upper lip's endpoints and the depth of the open jaw
# in the unzoomed image. The last value can hold a creature's jaw partly open.
const MOUTHS := {
	"solo": [
		[FREDDY, Vector2(335, 295), Vector2(471, 292), 74.0],
	],
	"pride": [
		[FREDDY, Vector2(575, 258), Vector2(683, 240), 43.0],
	],
	"respect": [
		[FREDDY, Vector2(846, 351), Vector2(1068, 348), 31.0],
	],
	"bow": [
		[FREDDY, Vector2(665, 360), Vector2(769, 326), 34.0],
	],
	"reproach": [
		[FREDDY, Vector2(788, 375), Vector2(997, 332), 37.0],
	],
	"creed": [
		[FREDDY, Vector2(535, 255), Vector2(695, 234), 43.0],
	],
	"doubt": [
		[FREDDY, Vector2(335, 308), Vector2(425, 302), 28.0],
	],
	"summon": [
		[FREDDY, Vector2(286, 271), Vector2(397, 246), 43.0],
	],
	"duet": [
		[FREDDY, Vector2(468, 243), Vector2(563, 234), 34.0],
		[PENNYWISE, Vector2(791, 289), Vector2(855, 283), 18.0],
	],
	"teeth": [
		[PENNYWISE, Vector2(877, 348), Vector2(1046, 338), 142.0, 0.43],
	],
	"clown": [
		[PENNYWISE, Vector2(606, 351), Vector2(686, 342), 43.0],
	],
	"counter": [
		[FREDDY, Vector2(412, 277), Vector2(502, 283), 34.0],
	],
	"challenge": [
		[FREDDY, Vector2(505, 369), Vector2(668, 311), 74.0],
	],
	"await": [
		[FREDDY, Vector2(548, 271), Vector2(640, 268), 40.0],
	],
	"answer": [
		[COMPANY, Vector2(255, 234), Vector2(329, 234), 34.0],
		[COMPANY, Vector2(791, 234), Vector2(846, 234), 40.0],
		[COMPANY, Vector2(1037, 249), Vector2(1089, 243), 40.0],
	],
	"skeptics": [
		[COMPANY, Vector2(271, 218), Vector2(326, 203), 25.0],
		[COMPANY, Vector2(434, 225), Vector2(502, 228), 22.0],
		[COMPANY, Vector2(578, 212), Vector2(637, 212), 25.0],
		[PENNYWISE, Vector2(782, 265), Vector2(831, 262), 25.0],
	],
	"demand": [
		[FREDDY, Vector2(538, 397), Vector2(711, 360), 68.0],
	],
	"band": [
		[COMPANY, Vector2(252, 237), Vector2(323, 225), 43.0],
		[COMPANY, Vector2(788, 234), Vector2(843, 231), 34.0],
		[COMPANY, Vector2(1046, 243), Vector2(1123, 246), 43.0],
	],
	"united": [
		[COMPANY, Vector2(218, 271), Vector2(274, 268), 25.0],
		[COMPANY, Vector2(357, 268), Vector2(412, 268), 28.0],
		[COMPANY, Vector2(492, 258), Vector2(542, 258), 28.0],
		[PENNYWISE, Vector2(637, 280), Vector2(692, 277), 22.0],
	],
	"judgment": [
		[FREDDY, Vector2(548, 302), Vector2(711, 289), 49.0],
	],
	"formation": [
		[COMPANY, Vector2(354, 225), Vector2(409, 225), 25.0],
		[FREDDY, Vector2(585, 181), Vector2(640, 174), 24.0, 0.45],
		[COMPANY, Vector2(751, 243), Vector2(803, 237), 28.0],
		[COMPANY, Vector2(938, 222), Vector2(994, 228), 28.0],
		[PENNYWISE, Vector2(548, 394), Vector2(618, 385), 37.0, 0.31],
	],
	"refuse": [
		[COMPANY, Vector2(117, 360), Vector2(172, 354), 28.0],
		[FREDDY, Vector2(655, 375), Vector2(766, 372), 49.0],
		[COMPANY, Vector2(960, 369), Vector2(1028, 363), 34.0],
		[COMPANY, Vector2(1098, 369), Vector2(1166, 372), 28.0],
		[PENNYWISE, Vector2(314, 477), Vector2(385, 465), 52.0, 0.34],
	],
	"diagonal": [
		[COMPANY, Vector2(400, 182), Vector2(440, 169), 25.0],
		[FREDDY, Vector2(577, 262), Vector2(632, 244), 22.0, 0.49],
		[COMPANY, Vector2(695, 178), Vector2(751, 157), 22.0],
		[COMPANY, Vector2(865, 178), Vector2(920, 175), 22.0],
		[PENNYWISE, Vector2(400, 400), Vector2(452, 409), 31.0],
	],
	"chorus": [
		[COMPANY, Vector2(305, 268), Vector2(372, 262), 31.0],
		[FREDDY, Vector2(563, 166), Vector2(640, 160), 34.0],
		[COMPANY, Vector2(772, 265), Vector2(837, 258), 31.0],
		[COMPANY, Vector2(1009, 274), Vector2(1068, 271), 31.0],
	],
	"oath": [
		[COMPANY, Vector2(265, 286), Vector2(332, 283), 37.0],
		[FREDDY, Vector2(545, 283), Vector2(625, 277), 46.0],
		[COMPANY, Vector2(788, 311), Vector2(846, 320), 31.0],
		[COMPANY, Vector2(1018, 311), Vector2(1089, 308), 46.0],
	],
	"crimson": [
		[COMPANY, Vector2(280, 252), Vector2(354, 246), 34.0],
		[FREDDY, Vector2(551, 197), Vector2(631, 191), 40.0],
		[COMPANY, Vector2(834, 255), Vector2(898, 249), 34.0],
		[COMPANY, Vector2(1040, 255), Vector2(1095, 252), 40.0],
	],
	"court_left": [
		[PENNYWISE, Vector2(963, 222), Vector2(1052, 182), 111.0, 0.5],
	],
	"court_right": [
		[COMPANY, Vector2(58, 154), Vector2(203, 120), 71.0, 0.34],
		[COMPANY, Vector2(449, 200), Vector2(575, 185), 108.0, 0.54],
		[COMPANY, Vector2(658, 111), Vector2(760, 83), 111.0, 0.64],
		[COMPANY, Vector2(1040, 157), Vector2(1172, 132), 129.0, 0.44],
	],
}


static func singers_for(speaker: String) -> int:
	match speaker:
		"Freddy":
			return FREDDY
		"Pennywise":
			return PENNYWISE
		"Company":
			return PENNYWISE | COMPANY
		"Freddy and company":
			return FREDDY | PENNYWISE | COMPANY
	return 0


static func opening_for(cue_id: String, seconds: float) -> float:
	return word_opening(Timing.WORDS.get(cue_id, []), seconds)


static func word_opening(words: Array, seconds: float) -> float:
	for word: Array in words:
		var start: float = word[0]
		var end: float = word[1]
		if seconds < start:
			break
		if seconds < end:
			var duration := end - start
			var attack := smoothstep(start, start + minf(0.11, duration * 0.37), seconds)
			var release := smoothstep(end - minf(0.15, duration * 0.39), end, seconds)
			return attack * (1.0 - release)
	return 0.0


static func draw_mouths(
	canvas: CanvasItem, art: String, texture: Texture2D, frame: Rect2, light: Color,
	singers: int, opening: float
) -> void:
	for mouth: Array in MOUTHS.get(art, []):
		var visible_opening := opening if (mouth[0] & singers) != 0 else 0.0
		if visible_opening < 0.995:
			_draw_jaw(canvas, texture, frame, light, mouth, visible_opening)


static func _draw_jaw(
	canvas: CanvasItem, texture: Texture2D, frame: Rect2, light: Color, mouth: Array, opening: float
) -> void:
	var upper_left: Vector2 = mouth[1]
	var along: Vector2 = mouth[2] - upper_left
	var width := along.length()
	var right := along / width
	var down := Vector2(-right.y, right.x)
	var depth: float = mouth[3]
	var rest: float = mouth[4] if mouth.size() > 4 else REST_GAP
	var lift := depth * (1.0 - lerpf(rest, 1.0, opening))
	var chin := depth + maxf(depth * 0.26, width * 0.19)
	var columns: Array[float] = [-width * 0.20, 0.0, width, width * 1.20]
	var rows: Array[float] = [0.0, depth, chin, chin + maxf(depth * 0.9, width * 0.21)]
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()

	# Anchor the outer border and upper lip. The two inner rows lift the
	# lower teeth and chin together while the jaw closes.
	for row in rows.size():
		for column in columns.size():
			var source := upper_left + right * columns[column] + down * rows[row]
			var moved := source
			if row in [1, 2] and column in [1, 2]:
				moved -= down * lift
			uvs.append(source / FRAME)
			points.append(frame.position + moved / FRAME * frame.size)

	for row in 3:
		for column in 3:
			var a := row * columns.size() + column
			var b := a + 1
			var c := b + columns.size()
			var d := a + columns.size()
			canvas.draw_colored_polygon(
				[points[a], points[b], points[c], points[d]], light,
				[uvs[a], uvs[b], uvs[c], uvs[d]], texture
			)
