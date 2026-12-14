class_name PracticeLesson
extends Control

signal play_song_requested
signal main_menu_requested
signal pause_requested

enum Phase { IDLE, INSTRUCTION, APPROACH, HOLDING, FEEDBACK, COMPLETE }

const ART := preload("res://assets/art/screenplay/s30.webp")
const HIT_SOUND := preload("res://assets/audio/dialogue/bakery_bench_tap.mp3")
const SPEECH := "res://assets/audio/dialogue/practice_ruth_%02d.mp3"
const HIT_TIME := 1.75
const STEPS := [
	{
		"line": "Before we start the shift, look at the four lanes below the bench. When a note reaches the line, press the button beneath its lane.",
		"lanes": [],
	},
	{
		"line": "Press is the first lane, all the way to the left. Give its button one quick tap at the line.",
		"lanes": [0],
	},
	{
		"line": "Fold is the second lane from the left. Follow the note down that lane, then tap.",
		"lanes": [1],
	},
	{
		"line": "Slide is the third lane. Try a quick tap this time.",
		"lanes": [2],
	},
	{
		"line": "Check is all the way to the right. Use the button under that lane.",
		"lanes": [3],
	},
	{
		"line": "Now a note with a tail. Hold Slide down until the whole tail crosses the line.",
		"lanes": [2],
		"hold": 1.25,
	},
	{
		"line": "Let's mix them up. Watch which lane each note travels down.",
		"lanes": [3, 1, 0, 2],
	},
	{
		"line": "That's the whole bench. Ready to try it with the song?",
		"lanes": [],
	},
]

var _phase := Phase.IDLE
var _step := -1
var _cue := 0
var _lane := -1
var _time := 0.0
var _hold := 0.0
var _held := 0
var _wrong_lane := -1
var _early := false
var _retry := false
var _paused := false

var _judge := InputJudge.new()
var _highway := NoteHighway.new()
var _voice := AudioStreamPlayer.new()
var _hit_sound := AudioStreamPlayer.new()
var _wait := Timer.new()
var _caption: Label
var _cue_panel: Panel
var _cue_title: Label
var _cue_instruction: Label
var _finish_actions: Control
var _play_song: Button
var _pause: Button


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	BakeryUI.art(self, ART)
	BakeryUI.shade(self, Rect2(0, 0, 475, 720), Color("#0a1218dc"), Color("#0a121800"))
	BakeryUI.label(self, "Practice", Rect2(36, 26, 354, 66), 54, &"Heading")

	_highway.label_keyboard_notes = true
	BakeryUI.place(self, _highway, BakeryUI.STAGE)
	var captions := BakeryUI.plaque(self, Rect2(36, 108, 356, 181))
	BakeryUI.label(captions, "Ruth", Rect2(17, 8, 322, 29), 23, &"Accent")
	_caption = BakeryUI.label(captions, "", Rect2(17, 42, 322, 125), 22)
	_caption.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption.add_theme_constant_override(&"line_spacing", -3)

	_cue_panel = BakeryUI.plaque(self, Rect2(36, 304, 356, 128))
	_cue_title = BakeryUI.label(_cue_panel, "", Rect2(17, 9, 322, 43), 34, &"Heading")
	_cue_instruction = BakeryUI.label(_cue_panel, "", Rect2(17, 53, 322, 64), 22)
	_cue_instruction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_cue_instruction.add_theme_constant_override(&"line_spacing", -3)
	_cue_panel.hide()

	_pause = BakeryUI.button("Pause")
	_pause.focus_mode = Control.FOCUS_NONE
	BakeryUI.place(self, _pause, Rect2(1127, 31, 119, 52))
	_pause.pressed.connect(func() -> void: pause_requested.emit())
	_build_finish_actions()

	_voice.bus = &"SFX"
	_hit_sound.bus = &"SFX"
	_hit_sound.stream = HIT_SOUND
	_hit_sound.volume_db = -6.0
	_wait.one_shot = true
	add_child(_voice)
	add_child(_hit_sound)
	add_child(_wait)
	_voice.finished.connect(func() -> void: _wait.start(0.12))
	_wait.timeout.connect(_on_wait_finished)
	_judge.struck.connect(_on_struck)
	_judge.settled.connect(_on_settled)
	ControllerInput.prompts_changed.connect(_refresh_prompt)
	GamePrefs.bindings_changed.connect(_refresh_prompt)


func _build_finish_actions() -> void:
	_finish_actions = BakeryUI.plaque(self, Rect2(36, 304, 356, 214))
	BakeryUI.label(_finish_actions, "Practice complete", Rect2(17, 12, 322, 49), 37, &"Heading")
	_play_song = BakeryUI.button("Play Song", &"StartButton")
	var main_menu := BakeryUI.button("Main Menu")
	BakeryUI.place(_finish_actions, _play_song, Rect2(17, 70, 322, 52))
	BakeryUI.place(_finish_actions, main_menu, Rect2(17, 133, 322, 52))
	_play_song.pressed.connect(func() -> void: play_song_requested.emit())
	main_menu.pressed.connect(func() -> void: main_menu_requested.emit())
	BakeryUI.link_vertical([_play_song, main_menu])
	_finish_actions.hide()


func start() -> void:
	if _phase == Phase.IDLE and not _paused:
		_next_step()


func stop() -> void:
	_voice.stop()
	_hit_sound.stop()
	_wait.stop()
	_phase = Phase.IDLE


func restart() -> void:
	stop()
	_step = -1
	_held = 0
	_finish_actions.hide()
	_highway.show()
	set_paused(false)
	start()


func handles_lane_input() -> bool:
	return visible and _phase != Phase.COMPLETE


func lane_at(viewport_position: Vector2) -> int:
	return _highway.lane_at(viewport_position)


func set_paused(value: bool, held := 0) -> void:
	_paused = value
	_held = held
	_voice.stream_paused = value
	_hit_sound.stream_paused = value
	_wait.paused = value
	_pause.disabled = value
	if not value:
		if _phase == Phase.COMPLETE:
			_play_song.grab_focus()
		elif _phase == Phase.HOLDING and (held & (1 << _lane)) == 0:
			_begin_cue()
	_render()


func lane_input(lane: int, pressed: bool, held: int) -> void:
	_held = held
	if _phase == Phase.HOLDING and lane == _lane and not pressed:
		_judge.release(lane, _time)
	elif _phase == Phase.APPROACH and pressed:
		_wrong_lane = lane if lane != _lane else -1
		_early = lane == _lane and _time < HIT_TIME
		if _wrong_lane == -1 and not _early:
			_judge.press(lane, _time)
		_refresh_prompt()
	_render()


func _process(delta: float) -> void:
	if _paused:
		return
	match _phase:
		Phase.APPROACH:
			if _time >= HIT_TIME:
				return
			_time = minf(_time + delta, HIT_TIME)
			if _time >= HIT_TIME:
				_early = false
				_wrong_lane = -1
				_hit_sound.play()
				_refresh_prompt()
		Phase.HOLDING:
			_time += delta
			_judge.advance(_time)
		Phase.FEEDBACK:
			_time += delta
		_:
			return
	_render()


func _next_step() -> void:
	_step += 1
	_cue = 0
	var exercise: Dictionary = STEPS[_step]
	_caption.text = exercise["line"]
	if exercise["lanes"].is_empty():
		_lane = -1
		_highway.setup(null, _judge)
		_highway.guide_lane(-1)
		_highway.reset()
	else:
		_begin_cue()
	_phase = Phase.INSTRUCTION
	_refresh_prompt()
	_render()

	var path := SPEECH % _step
	var speech := load(path) as AudioStream if ResourceLoader.exists(path) else null
	if speech:
		_voice.stream = speech
		_voice.play()
	else:
		_wait.start(clampf(_caption.text.length() / 24.0, 1.5, 5.5))


func _begin_cue() -> void:
	var exercise: Dictionary = STEPS[_step]
	_lane = exercise["lanes"][_cue]
	_hold = exercise.get("hold", 0.0)
	_time = 0.0
	_wrong_lane = -1
	_early = false
	_retry = false
	_phase = Phase.APPROACH
	var chart := Beatmap.new()
	chart.add_note(HIT_TIME, HIT_TIME + _hold, _lane)
	_judge.setup(chart)
	_highway.setup(chart, _judge)
	_highway.guide_lane(_lane)
	_highway.reset()
	_refresh_prompt()
	_render()


func _finish_instruction() -> void:
	if _phase != Phase.INSTRUCTION:
		return
	if _step == STEPS.size() - 1:
		_phase = Phase.COMPLETE
		_highway.hide()
		_finish_actions.show()
		_play_song.grab_focus()
	elif _lane == -1:
		_next_step()
	else:
		_phase = Phase.APPROACH
		_refresh_prompt()


func _on_struck(lane: int, _rating: ScoreManager.Judgment) -> void:
	_highway.strike(lane, _time)
	if _hold > 0.0:
		_phase = Phase.HOLDING


func _on_settled(_note: int, rating: ScoreManager.Judgment) -> void:
	_retry = rating == ScoreManager.Judgment.MISS
	_phase = Phase.FEEDBACK
	_wait.start(0.85 if _retry else 0.6)
	_refresh_prompt()


func _on_wait_finished() -> void:
	if _phase == Phase.INSTRUCTION:
		_finish_instruction()
	elif _phase == Phase.FEEDBACK:
		if not _retry:
			_cue += 1
		if _cue < STEPS[_step]["lanes"].size():
			_begin_cue()
		else:
			_next_step()


func _refresh_prompt() -> void:
	_cue_panel.visible = _lane >= 0
	if _lane < 0:
		return
	var lane_name: String = NoteHighway.LANE_ACTIONS[_lane]
	var binding := GamePrefs.active_lane_label(_lane)
	var action := "Hold" if _hold > 0.0 else "Tap"
	_cue_title.text = "Lane %d · %s" % [_lane + 1, lane_name]
	_cue_title.add_theme_color_override(&"font_color", NoteRenderer.PAINT[_lane])
	if _phase == Phase.HOLDING:
		_cue_instruction.text = "Keep holding %s until the tail clears." % binding
	elif _phase == Phase.FEEDBACK:
		_cue_instruction.text = "Keep the button down through the tail." if _retry else "Good."
	elif _wrong_lane >= 0:
		_cue_instruction.text = "%s is lane %d. Use %s for %s." % [
			NoteHighway.LANE_ACTIONS[_wrong_lane], _wrong_lane + 1, binding, lane_name
		]
	elif _early:
		_cue_instruction.text = "Wait for the note to reach the line."
	elif _time >= HIT_TIME:
		_cue_instruction.text = "%s %s now." % [action, binding]
	else:
		_cue_instruction.text = "%s %s at the line." % [action, binding]


func _render() -> void:
	_highway.render(_time, _time, _held)
