class_name RhythmHUD
extends Control

signal pause_requested

const FEEDBACK_TIME := 0.62

var compact_readouts := false
var duet := false

var _scores: ScoreManager
var _readouts := Control.new()
var _score_label: Label
var _combo_label: Label
var _multiplier: Label
var _accuracy: Label
var _time_label: Label
var _progress: ProgressBar
var _feedback: Label
var _notice: Label
var _pause: Button
var _last_second := -1
var _feedback_until := 0.0


func setup(title: String, duration: float, practice: bool, scores: ScoreManager) -> void:
	_scores = scores
	_readouts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	BakeryUI.place(self, _readouts, BakeryUI.STAGE)
	if compact_readouts:
		_compact_score("Practice" if practice else title)
	else:
		_standard_score(title, practice)

	BakeryUI.plaque(_readouts, Rect2(824, 31, 284, 58))
	_progress = ProgressBar.new()
	_progress.max_value = maxf(duration, 1.0)
	_progress.show_percentage = false
	_progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	BakeryUI.place(_readouts, _progress, Rect2(841, 46, 250, 7))
	_time_label = BakeryUI.label(_readouts, "", Rect2(841, 53, 250, 30), 18, &"Label", true)
	_time_label.text = "%s / %s" % [_format_time(0.0), _format_time(duration)]
	_pause = BakeryUI.button("Pause")
	BakeryUI.place(self, _pause, Rect2(1127, 31, 119, 52))
	_pause.pressed.connect(func() -> void: pause_requested.emit())

	_feedback = BakeryUI.label(_readouts, "", Rect2(48, 570, 220, 62), 38 if duet else 58, &"Heading", true)
	_feedback.add_theme_constant_override(&"outline_size", 5)
	_feedback.add_theme_color_override(&"font_outline_color", Color("#0a141ae8"))
	_notice = BakeryUI.label(self, "", Rect2(820, 94, 424, 72), 20, &"Quiet")
	if duet:
		_notice.position.x = 727
	_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	_scores.changed.connect(_update_score)
	_update_score()


func _compact_score(title: String) -> void:
	BakeryUI.plaque(_readouts, Rect2(32, 22, 354, 112))
	BakeryUI.label(_readouts, title, Rect2(48, 21, 320, 51), 22 if title.length() > 26 else (31 if title.length() > 18 else 36), &"Heading")
	BakeryUI.tint(_readouts, Color(BakeryUI.BRASS, 0.35), Rect2(49, 70, 319, 1))
	BakeryUI.label(_readouts, "Score", Rect2(49, 74, 94, 20), 17, &"Quiet")
	BakeryUI.label(_readouts, "Combo", Rect2(207, 74, 76, 20), 17, &"Quiet")
	BakeryUI.label(_readouts, "Accuracy", Rect2(285, 74, 87, 20), 17, &"Quiet")
	_score_label = BakeryUI.label(_readouts, "0", Rect2(49, 94, 106, 29), 24)
	_multiplier = BakeryUI.label(_readouts, "x1", Rect2(157, 94, 42, 29), 22, &"Accent")
	_combo_label = BakeryUI.label(_readouts, "0", Rect2(207, 94, 76, 29), 24)
	_accuracy = BakeryUI.label(_readouts, "--", Rect2(285, 94, 87, 29), 24)


func _standard_score(title: String, practice: bool) -> void:
	BakeryUI.plaque(_readouts, Rect2(32, 30, 354, 79 if practice else 64))
	BakeryUI.label(_readouts, title, Rect2(51, 34, 316, 50 if practice else 55), 40, &"Heading")
	if practice:
		BakeryUI.label(_readouts, "Practice", Rect2(53, 77, 303, 25), 19, &"Quiet")

	var score_y := 128 if practice else 111
	BakeryUI.plaque(_readouts, Rect2(32, score_y, 223, 135))
	BakeryUI.label(_readouts, "Score", Rect2(51, score_y + 7, 90, 26), 19, &"Quiet")
	_score_label = BakeryUI.label(_readouts, "0", Rect2(50, score_y + 26, 137, 43), 37, &"Heading")
	_multiplier = BakeryUI.label(_readouts, "x1", Rect2(176, score_y + 24, 53, 42), 29, &"Accent", true)
	BakeryUI.tint(_readouts, Color(BakeryUI.BRASS, 0.35), Rect2(51, score_y + 71, 185, 1))
	BakeryUI.label(_readouts, "Combo", Rect2(51, score_y + 77, 91, 22), 18, &"Quiet")
	BakeryUI.label(_readouts, "Accuracy", Rect2(154, score_y + 77, 82, 22), 18, &"Quiet")
	_combo_label = BakeryUI.label(_readouts, "0", Rect2(51, score_y + 98, 92, 28), 24)
	_accuracy = BakeryUI.label(_readouts, "--", Rect2(154, score_y + 98, 84, 28), 24)


func frame(time: float, duration: float) -> void:
	_progress.value = time
	var second := floori(time)
	if second != _last_second:
		_last_second = second
		_time_label.text = "%s / %s" % [_format_time(time), _format_time(duration)]
	if time >= _feedback_until:
		_feedback.hide()
	elif _feedback.visible:
		_feedback.modulate.a = clampf((_feedback_until - time) * 7.0, 0.0, 1.0)


func clear_feedback() -> void:
	_feedback_until = 0.0
	_feedback.hide()


func count_in(remaining: int) -> void:
	_feedback.text = str(remaining)
	_feedback.add_theme_color_override(&"font_color", BakeryUI.IVORY)
	_feedback.modulate.a = 1.0
	_feedback.show()


func judgment(rating: ScoreManager.Judgment, time: float) -> void:
	_feedback.text = "Perfect" if rating == ScoreManager.Judgment.PERFECT else "Good"
	if duet:
		_feedback.text = ["On Beat", "Close", "Miss"][rating]
	var color := Color("#ffe1a0") if rating == ScoreManager.Judgment.PERFECT else BakeryUI.IVORY
	_feedback.add_theme_color_override(&"font_color", color)
	_feedback_until = time + FEEDBACK_TIME
	_feedback.modulate.a = 1.0
	_feedback.show()


func show_notice(message: String) -> void:
	_notice.text = message
	_notice.visible = not message.is_empty()


func set_readout_alpha(alpha: float) -> void:
	_readouts.modulate.a = alpha


func set_paused(paused: bool) -> void:
	_pause.disabled = paused


func reset() -> void:
	_last_second = -1
	clear_feedback()


func _update_score() -> void:
	_score_label.text = str(_scores.score)
	_combo_label.text = str(_scores.combo)
	_multiplier.text = "x%d" % _scores.multiplier()
	_accuracy.text = "%.1f%%" % (_scores.accuracy() * 100.0) if _scores.judged_notes() > 0 else "--"


func _format_time(seconds: float) -> String:
	var whole := floori(seconds)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]
