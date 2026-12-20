class_name BakerySequence
extends ShiftSequence

enum Scene { EXTERIOR, OPENING, SONG, CODA }

const ART := "res://assets/art/screenplay/%s.webp"
const AUDIO := "res://assets/audio/dialogue/%s.mp3"
const LINE_GAP := 0.22
const THEATER_DOOR_DELAY := 1.6
const ORDER_Y := 265.0
const MARKET_ORDER_BOUNDS := Rect2(996, 524, 253, 114)
const COMPANY_ORDER_Y := 438.0
const COMPANY_ORDER_SHOTS := ["s18", "s24", "s24a", "s25", "s25a", "s27", "s27a"]

@onready var _director: CinematicDirector = $CinematicDirector
var _morning_rush := false
var _order: Panel
var _order_status: Label
var _captions: Panel
var _speaker: Label
var _line: Label
var _pause: Button
var _skip: Button
var _voice := AudioStreamPlayer.new()
var _effects := AudioStreamPlayer.new()
var _wait := Timer.new()
var _scene := Scene.SONG
var _shot := ""
var _line_index := 0
var _ready_to_open := false
var _paused := false
var _shot_elapsed := 0.0
var _speech_elapsed := 0.0
var _speaker_name := ""
var _speech_duration := 0.0


func _process(delta: float) -> void:
	if _paused or _scene == Scene.SONG or _shot.is_empty():
		return
	if _scene == Scene.EXTERIOR and not _ready_to_open:
		return
	_shot_elapsed += delta
	_speech_elapsed += delta
	var speaking := _speaker_name if _speech_elapsed < _speech_duration else ""
	_director.dialogue(_shot_elapsed, speaking, _line_index, _speech_elapsed, _speech_duration)


func setup(game: RhythmGameController) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_morning_rush = game.morning_rush
	var cues := MorningRushScreenplay.song_cues() if _morning_rush else BakeryScreenplay.song_cues()
	_director.stage(game.backdrop, cues, _morning_rush, game._chart)
	_director.cue_reached.connect(_on_cue)
	_director.timeline_reset.connect(_clear_order)
	var order_bounds := MARKET_ORDER_BOUNDS if _morning_rush else Rect2(31, ORDER_Y, 253, 114)
	_order = BakeryUI.plaque(self, order_bounds)
	var order_title := "Market day orders" if _morning_rush else "Order for the hall · 12"
	BakeryUI.label(_order, order_title, Rect2(14, 8, 225, 29), 22, &"Accent")
	_order_status = BakeryUI.label(_order, "", Rect2(14, 40, 225, 61), 20)
	_order_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_order.hide()

	_captions = BakeryUI.plaque(self, Rect2(196, 561, 888, 123))
	_speaker = BakeryUI.label(_captions, "", Rect2(24, 8, 840, 28), 22, &"Accent")
	_line = BakeryUI.label(_captions, "", Rect2(24, 33, 840, 77), 25)
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_captions.hide()

	entry = BakeryUI.button("Open the bakery door")
	BakeryUI.place(self, entry, Rect2(496, 617, 288, 55))
	entry.pressed.connect(_open_door)
	entry.hide()
	_pause = BakeryUI.button("Pause")
	BakeryUI.place(self, _pause, Rect2(1127, 31, 119, 52))
	_pause.pressed.connect(func() -> void: pause_requested.emit())
	_pause.hide()
	_skip = BakeryUI.button("Skip")
	BakeryUI.place(self, _skip, Rect2(1028, 36, 85, 42))
	_skip.pressed.connect(_skip_dialogue)
	_skip.hide()
	BakeryUI.link_vertical([entry, _skip, _pause])
	_skip.focus_neighbor_right = _skip.get_path_to(_pause)
	_pause.focus_neighbor_left = _pause.get_path_to(_skip)

	_voice.bus = &"SFX"
	_effects.bus = &"SFX"
	add_child(_voice)
	add_child(_effects)
	add_child(_wait)
	_wait.one_shot = true
	_wait.timeout.connect(_on_wait_finished)
	_voice.finished.connect(func() -> void: _wait.start(LINE_GAP))


func prepare_opening() -> void:
	stop()
	_scene = Scene.EXTERIOR
	_show_shot("rt01" if _morning_rush else "s01")
	entry.disabled = true
	entry.visible = not theater
	_pause.show()
	_skip.tooltip_text = "Skip opening"
	_skip.disabled = true
	_skip.show()


func reveal_opening() -> void:
	if _scene != Scene.EXTERIOR or _ready_to_open:
		return
	_ready_to_open = true
	entry.disabled = _paused
	_skip.disabled = _paused
	if not _paused:
		if theater:
			_wait.start(THEATER_DOOR_DELAY)
			_skip.grab_focus()
		else:
			entry.grab_focus()
		_play_effect("bakery_street", -18.0 if _morning_rush else -10.0, true)


func show_song() -> void:
	_scene = Scene.SONG
	entry.hide()
	_captions.hide()
	_pause.hide()
	_skip.hide()
	_show_shot("r01" if _morning_rush else "s04")


func sync(seconds: float) -> void:
	_director.sync(seconds)


func reset() -> void:
	_shot = ""
	_director.reset()


func play_coda() -> void:
	_scene = Scene.CODA
	_clear_order()
	_line_index = 0
	_pause.show()
	_skip.tooltip_text = "Skip closing dialogue"
	_skip.disabled = _paused
	_skip.show()
	if not _paused:
		_skip.grab_focus()
	_advance_dialogue()


func set_paused(paused: bool) -> void:
	_paused = paused
	_wait.paused = paused
	_voice.stream_paused = paused
	_effects.stream_paused = paused
	_pause.disabled = paused
	entry.disabled = paused or not _ready_to_open
	_skip.disabled = paused or (_scene == Scene.EXTERIOR and not _ready_to_open)
	if paused:
		return
	if entry.visible:
		entry.grab_focus()
	elif _skip.visible:
		_skip.grab_focus()


func stop() -> void:
	_wait.stop()
	_voice.stop()
	_effects.stop()
	_ready_to_open = false
	_line_index = 0
	_shot = ""
	_captions.hide()
	_skip.hide()
	_clear_order()


func _open_door() -> void:
	if _scene != Scene.EXTERIOR or _paused or not _ready_to_open:
		return
	entry.hide()
	_skip.grab_focus()
	_scene = Scene.OPENING
	_line_index = 0
	_show_shot("rt01" if _morning_rush else "s02")
	_play_effect("bakery_doorbell", -4.0)
	_wait.start(0.5)


func _skip_dialogue() -> void:
	if _skip.disabled or not _skip.visible:
		return
	stop()
	if _scene == Scene.CODA:
		coda_finished.emit()
	else:
		opening_finished.emit()


func _on_wait_finished() -> void:
	if _scene == Scene.EXTERIOR:
		_open_door()
	else:
		_advance_dialogue()


func _advance_dialogue() -> void:
	var lines := BakeryScreenplay.OPENING if _scene == Scene.OPENING else BakeryScreenplay.CODA
	if _morning_rush:
		lines = MorningRushScreenplay.OPENING if _scene == Scene.OPENING else MorningRushScreenplay.CODA
	if _line_index >= lines.size():
		_captions.hide()
		if _scene == Scene.OPENING:
			if not _morning_rush:
				_play_effect("bakery_bench_tap")
			opening_finished.emit()
		elif _line_index == lines.size():
			_line_index += 1
			_speech_elapsed = 0.0
			_speech_duration = 0.0
			if not _morning_rush:
				_play_effect("bakery_doorbell", -6.0)
			_wait.start(0.8)
		else:
			stop()
			coda_finished.emit()
		return

	var line: Array = lines[_line_index]
	_line_index += 1
	_show_shot(line[0])
	_speaker_name = line[2]
	_speech_elapsed = 0.0
	_set_caption(line[2], line[3])
	if line.size() > 4:
		_play_effect(line[4], -10.0)
	var clip := _load_audio(line[1]) if not String(line[1]).is_empty() else null
	if clip:
		_speech_duration = clip.get_length()
		_voice.stream = clip
		_voice.play()
	else:
		_speech_duration = maxf(1.75, _line.text.length() / 20.0)
		_wait.start(_speech_duration)


func _set_caption(speaker: String, copy: String) -> void:
	_speaker.text = speaker
	_line.text = copy
	_captions.show()


func _on_cue(cue: CinematicCue) -> void:
	match cue.action:
		&"rhythm_visibility":
			rhythm_visibility_changed.emit(cue.payload["visible"], cue.seconds)
		&"bakery_shot":
			_show_shot(cue.payload["id"], cue.seconds)
			if cue.payload.has("slow_until"):
				_director.show_slow_motion(cue)
		&"eli_flow":
			_director.show_eli_flow(cue.seconds, cue.payload["end"])
		&"bakery_order":
			_order_status.text = cue.payload["status"]
			_order.visible = not _order_status.text.is_empty()


func _clear_order() -> void:
	_order.hide()


func _show_shot(shot: String, at := 0.0) -> void:
	if shot == _shot:
		return
	_shot = shot
	_shot_elapsed = 0.0
	_speech_duration = 0.0
	_director.show_shot(shot, at)
	if not _morning_rush:
		_order.position.y = COMPANY_ORDER_Y if shot in COMPANY_ORDER_SHOTS else ORDER_Y


func _load_audio(cue: String) -> AudioStreamMP3:
	var path := AUDIO % cue
	return load(path) as AudioStreamMP3 if ResourceLoader.exists(path) else null


func _play_effect(cue: String, gain := 0.0, loop := false) -> void:
	_effects.stop()
	var clip := _load_audio(cue)
	if clip:
		clip.loop = loop
		_effects.stream = clip
		_effects.volume_db = gain
		_effects.play()
