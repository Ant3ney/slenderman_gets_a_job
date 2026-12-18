extends RefCounted

const Sheet := preload("res://scripts/gameplay/creed/cue_sheet.gd")
const SECTIONS := {
	"Overture": 0, "Doors slam": 4, "The chorus": 7, "The square": 10,
	"Stand tall": 14, "Reprise": 17, "The dance": 26, "One name": 31,
}
const LINE_MARKS := [0.0, 0.125, 0.25, 0.5, 0.625, 0.75, 1.0]
const INTRO := 0
const OUTRO := 33
const INTERLUDE := 34
const BOW := 35
const OVERTURE := 36

var verse: int
var progress: float
var z: float
var line: int


static func entrance(section: int) -> float:
	var first: int = SECTIONS.values()[section]
	return Sheet.TIMES[(first - 1) * 6] if first else 0.0


# The singers anticipate some downbeats. Follow the six actual entrances
# for acting, and let the underlying beat grid carry the feet between them.
func sample(time: float) -> void:
	line = Sheet.line_at(time)
	if time < Sheet.TIMES[0]:
		_break(OVERTURE, time, 0.0, Sheet.TIMES[0])
	elif time >= Sheet.END:
		_break(BOW, time, Sheet.END, Sheet.DURATION)
	elif time >= Sheet.ENDS[95] and time < Sheet.TIMES[96]:
		_break(INTERLUDE, time, Sheet.ENDS[95], Sheet.TIMES[96])
	else:
		var i := Sheet.TIMES.bsearch(time, false) - 1
		verse = 1 + floori(i / 6.0)
		var last := i == 95 or i == 191
		var until: float = Sheet.ENDS[i] if last else Sheet.TIMES[i + 1]
		var phase := inverse_lerp(Sheet.TIMES[i], until, time)
		progress = lerpf(LINE_MARKS[i % 6], LINE_MARKS[i % 6 + 1], phase)
		z = 6.0 * ((verse - 1) % 16 + progress)
		if verse in [16, 32]:
			z = 90.0 + 6.0 * minf(progress / 0.777, 1.0)


func _break(cue: int, time: float, start: float, finish: float) -> void:
	verse = cue
	progress = clampf(inverse_lerp(start, finish, time), 0.0, 1.0)
	z = 0.0 if cue == OVERTURE else 96.0
