extends Node2D

const Sheet := preload("res://scripts/gameplay/tea/cue_sheet.gd")

# Closed-mouth facets in the original 1280 x 720 composition, clockwise from upper left.
const MOUTHS := {
	"m01": [[Color("#be672b"), 619, 239, 677, 221, 676, 266, 636, 275]],
	"m03": [[Color("#ee995d"), 658, 192, 711, 181, 700, 205, 671, 209]],
	"m04": [[Color("#bf632d"), 566, 273, 619, 249, 640, 306, 591, 319]],
	"m06": [[Color("#f39152"), 513, 272, 566, 258, 567, 294, 541, 299]],
	"m08": [[Color("#cf723b"), 345, 303, 429, 278, 423, 329, 384, 340]],
	"m10": [[Color("#b95f23"), 617, 286, 651, 281, 644, 299, 627, 299],
		[Color("#ef9f62"), 883, 270, 909, 263, 908, 282, 890, 282]],
	"m11": [[Color("#b96631"), 604, 323, 686, 305, 676, 345, 635, 356]],
	"m13": [[Color("#ef995e"), 588, 224, 638, 210, 638, 246, 614, 250]],
	"m14": [[Color("#c36933"), 442, 349, 502, 328, 508, 367, 472, 380]],
	"m16": [[Color("#e68d4e"), 657, 271, 719, 258, 722, 287, 665, 300]],
	"m17": [[Color("#c76829"), 612, 220, 674, 197, 678, 252, 640, 263]],
	"m19": [[Color("#ec9659"), 613, 190, 661, 183, 657, 209, 636, 214]],
	"m20": [[Color("#ae5a22"), 287, 316, 320, 305, 321, 326, 300, 329],
		[Color("#f3a366"), 925, 285, 959, 293, 948, 308, 924, 305]],
	"m21": [[Color("#f09d5e"), 554, 196, 599, 185, 598, 207, 570, 214]],
	"m23": [[Color("#c86629"), 637, 227, 703, 210, 701, 249, 661, 258]],
	"m24": [[Color("#ee9c5d"), 638, 182, 686, 177, 683, 209, 658, 210]],
	"m26": [[Color("#bc6126"), 662, 254, 714, 241, 707, 270, 672, 273]],
	"m28": [[Color("#ee9c61"), 636, 180, 683, 171, 683, 197, 651, 204]],
	"m29": [[Color("#b45e28"), 596, 226, 654, 214, 644, 252, 617, 256]],
	"m30": [[Color("#b45b24"), 548, 316, 581, 315, 573, 330, 555, 328],
		[Color("#ef9b5e"), 826, 292, 853, 295, 848, 302, 830, 300]],
	"m31": [[Color("#bf6628"), 714, 226, 787, 206, 778, 253, 743, 258]],
	"m32": [[Color("#eb8f52"), 627, 200, 669, 189, 677, 218, 651, 226]],
	"m34": [[Color("#be672b"), 612, 222, 683, 202, 680, 246, 642, 256]],
	"m35": [[Color("#ee9d5d"), 540, 170, 591, 163, 592, 189, 556, 195]],
	"m38": [[Color("#bd662b"), 626, 200, 674, 187, 669, 215, 640, 218]],
	"m40": [[Color("#d6722f"), 292, 283, 320, 275, 318, 296, 304, 297],
		[Color("#f9a560"), 895, 266, 918, 261, 917, 274, 902, 274]],
}

const SCREEN := [Vector2(936, 309), Vector2(978, 313), Vector2(967, 350), Vector2(928, 346)]

var _shot := ""
var _closed := false
var _snow := -1


func perform(shot: String, seconds: float, line: int, singing: bool) -> void:
	var closed := false
	if MOUTHS.has(shot) and not GamePrefs.reduced_motion:
		closed = not singing or _between_words(seconds, Sheet.WORDS[line])
	var snow := -1
	if shot == "m16" and line == 46 and singing and seconds >= Sheet.PHONE_STATIC_AT:
		snow = 0 if GamePrefs.reduced_motion else floori(seconds * 8.0)
	if _shot == shot and _closed == closed and _snow == snow:
		return
	_shot = shot
	_closed = closed
	_snow = snow
	queue_redraw()


func _between_words(seconds: float, words: Array) -> bool:
	for word: Array in words:
		if seconds < word[1]:
			var duration: float = word[1] - word[0]
			return duration > 0.22 and word[1] - seconds < minf(0.08, duration * 0.2)
	return true


func _draw() -> void:
	if _closed:
		for face: Array in MOUTHS[_shot]:
			var a := Vector2(face[1], face[2])
			var b := Vector2(face[3], face[4])
			var c := Vector2(face[5], face[6])
			var d := Vector2(face[7], face[8])
			var skin: Color = face[0]
			var width := a.distance_to(b)
			var left := a.lerp(d, 0.36)
			var right := b.lerp(c, 0.52)
			var edge := maxf(1.6, width * 0.055)
			var top := a.lerp(b, 0.5) - Vector2(0, edge * 1.55)
			draw_colored_polygon([
				a - Vector2(edge, 1), top, b + Vector2(edge, -1), right + Vector2(edge * 1.8, 0),
				c + Vector2(edge * 2, 2), d + Vector2(-edge * 2, 2), left - Vector2(edge * 2, 0)
			], skin)
			var lip := left.lerp(right, 0.55) + Vector2.DOWN * a.distance_to(b) * 0.09
			draw_polyline([left, lip, right], skin.darkened(0.72), width * 0.055, true)
	if _shot == "m16":
		_draw_phone()


func _draw_phone() -> void:
	if _snow < 0:
		draw_colored_polygon(SCREEN, Color("#382d2a"))
		return
	draw_colored_polygon(SCREEN, Color("#f0e6d6"))
	var noise := RandomNumberGenerator.new()
	noise.seed = _snow
	for y in 11:
		var left := SCREEN[0].lerp(SCREEN[3], (y + 0.5) / 11.0)
		for x in 12:
			var shade := noise.randf_range(0.45, 1.0)
			draw_rect(Rect2(left + Vector2(x * 3.1, x * 0.33), Vector2(3, 3)), Color(shade, shade, shade))
