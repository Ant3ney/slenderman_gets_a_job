class_name InputJudge
extends RefCounted

signal settled(note: int, judgment: ScoreManager.Judgment)
signal struck(lane: int, judgment: ScoreManager.Judgment)

enum NoteState { PENDING, HOLDING, HIT, MISSED, SKIPPED }

const PERFECT_WINDOW := 0.050
const GOOD_WINDOW := 0.110
const RELEASE_GRACE := 0.050
const RESUME_GRACE := 0.180
const EPSILON := 0.000001

var states := PackedByteArray()
var perfect_window := PERFECT_WINDOW
var good_window := GOOD_WINDOW
var release_grace := RELEASE_GRACE
var resume_grace := RESUME_GRACE

var _chart: Beatmap
var _expiry := 0
var _held_mask := 0
var _lane_cursor := PackedInt32Array([0, 0, 0, 0])
var _holds := PackedInt32Array([-1, -1, -1, -1])
var _head_ratings := PackedByteArray([0, 0, 0, 0])
var _regrip_until := PackedFloat64Array([-1.0, -1.0, -1.0, -1.0])


func configure_timing(speed: float, story: bool) -> void:
	# Chart seconds slow down with rehearsal playback. Keep the window in real milliseconds.
	perfect_window = (0.085 if story else PERFECT_WINDOW) * speed
	good_window = (0.170 if story else GOOD_WINDOW) * speed
	release_grace = RELEASE_GRACE * speed
	resume_grace = RESUME_GRACE * speed


func hold_end(lane: int, time: float) -> float:
	var note := _holds[lane]
	return _chart.ends[note] if note >= 0 else time


func setup(chart: Beatmap, start_at := 0.0) -> void:
	_chart = chart
	states.resize(chart.size())
	states.fill(NoteState.PENDING)
	_expiry = chart.times.bsearch(start_at)
	for note in _expiry:
		states[note] = NoteState.SKIPPED
	_held_mask = 0
	_lane_cursor.fill(0)
	_holds.fill(-1)
	_regrip_until.fill(-1.0)


func advance(time: float) -> void:
	while _expiry < _chart.size() and time - _chart.times[_expiry] > good_window + EPSILON:
		if states[_expiry] == NoteState.PENDING:
			_settle(_expiry, ScoreManager.Judgment.MISS)
		_expiry += 1

	for lane in Beatmap.LANE_COUNT:
		var note := _holds[lane]
		if note < 0:
			continue
		if _regrip_until[lane] >= 0.0 and time > _regrip_until[lane] + EPSILON:
			_release_hold(lane, _regrip_until[lane])
		elif time >= _chart.ends[note] - EPSILON:
			_complete_hold(lane)


func press(lane: int, time: float) -> void:
	var mask := 1 << lane
	if (_held_mask & mask) != 0:
		return
	advance(time)
	_held_mask |= mask

	if _holds[lane] >= 0:
		_regrip_until[lane] = -1.0
		return

	var note := _nearest_note(lane, time)
	if note < 0:
		return
	var rating := ScoreManager.Judgment.PERFECT if absf(time - _chart.times[note]) <= perfect_window + EPSILON else ScoreManager.Judgment.GOOD
	if _chart.ends[note] > _chart.times[note]:
		states[note] = NoteState.HOLDING
		_holds[lane] = note
		_head_ratings[lane] = rating
	else:
		_settle(note, rating)
	struck.emit(lane, rating)


func release(lane: int, time: float) -> void:
	var mask := 1 << lane
	if (_held_mask & mask) == 0:
		return
	advance(time)
	_held_mask &= ~mask
	if _holds[lane] >= 0:
		_release_hold(lane, time)


func restore_held(time: float, held_mask: int) -> void:
	_held_mask = held_mask
	for lane in Beatmap.LANE_COUNT:
		var needs_regrip := _holds[lane] >= 0 and (held_mask & (1 << lane)) == 0
		_regrip_until[lane] = time + resume_grace if needs_regrip else -1.0


func finish(time: float) -> void:
	advance(time)
	for lane in Beatmap.LANE_COUNT:
		if _holds[lane] >= 0:
			_release_hold(lane, time)
	for note in range(_expiry, _chart.size()):
		if states[note] == NoteState.PENDING:
			_settle(note, ScoreManager.Judgment.MISS)
	_expiry = _chart.size()


func _nearest_note(lane: int, time: float) -> int:
	var indices := _chart.lane_indices[lane]
	var cursor := _lane_cursor[lane]
	while cursor < indices.size() and states[indices[cursor]] != NoteState.PENDING:
		cursor += 1
	_lane_cursor[lane] = cursor

	var best := -1
	var smallest := good_window + EPSILON
	for offset in range(cursor, indices.size()):
		var note: int = indices[offset]
		var error := _chart.times[note] - time
		if error > good_window + EPSILON:
			break
		if states[note] != NoteState.PENDING:
			continue
		if _chart.ends[note] > _chart.times[note] and time >= _chart.ends[note]:
			continue
		if absf(error) < smallest:
			best = note
			smallest = absf(error)
	return best


func _release_hold(lane: int, time: float) -> void:
	var note := _holds[lane]
	if _chart.ends[note] - time <= release_grace + EPSILON:
		_complete_hold(lane)
	else:
		_holds[lane] = -1
		_regrip_until[lane] = -1.0
		_settle(note, ScoreManager.Judgment.MISS)


func _complete_hold(lane: int) -> void:
	var note := _holds[lane]
	_holds[lane] = -1
	_regrip_until[lane] = -1.0
	_settle(note, _head_ratings[lane] as ScoreManager.Judgment)


func _settle(note: int, rating: ScoreManager.Judgment) -> void:
	states[note] = NoteState.MISSED if rating == ScoreManager.Judgment.MISS else NoteState.HIT
	settled.emit(note, rating)
