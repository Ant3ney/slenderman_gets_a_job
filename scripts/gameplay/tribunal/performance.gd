extends ShiftSequence

const Sheet := preload("res://scripts/gameplay/tribunal/cue_sheet.gd")
const Staging := preload("res://scripts/gameplay/tribunal/staging.gd")
const OPENING: float = Sheet.SHOTS[0].start

@onready var _stage: Staging = $Stage
@onready var _tea: AudioStreamPlayer = $Tea
@onready var _street: AudioStreamPlayer = $Street

var _sheet: Sheet
var _time := OPENING
var _opening_end_ms: int
var _highway_start: float
var _highway_shown := false
var _skip: Button
var _captions: Button
var _speaker: Label
var _lyric: Label
var _subtitles: Control


func setup(game: RhythmGameController) -> void:
	_sheet = Sheet.new(game._clock.duration())
	_stage.setup(_sheet)
	game._hud.compact_readouts = true
	if game._chart:
		_stage.cast.markers = game._chart.markers
		# Leave the full approach visible even at maximum positive visual offset.
		_highway_start = game._chart.times[0] - NoteRenderer.APPROACH \
			- GamePrefs.MAX_TIMING_OFFSET_MS * 0.001 - RhythmGameController.HIGHWAY_FADE_SECONDS
	entry = BakeryUI.button("Pause")
	BakeryUI.place(self, entry, Rect2(1127, 31, 119, 52))
	entry.pressed.connect(func() -> void: pause_requested.emit())
	_skip = BakeryUI.button("Skip")
	_skip.tooltip_text = "Skip opening"
	_skip.pressed.connect(func() -> void: opening_finished.emit())
	BakeryUI.place(self, _skip, Rect2(1028, 36, 85, 42))
	entry.focus_neighbor_left = entry.get_path_to(_skip)
	_skip.focus_neighbor_right = _skip.get_path_to(entry)
	BakeryUI.link_vertical([entry, _skip])
	_captions = BakeryUI.button("CC")
	_captions.tooltip_text = "Hide lyrics"
	_captions.toggle_mode = true
	_captions.button_pressed = true
	_captions.toggled.connect(func(enabled: bool) -> void:
		_captions.tooltip_text = "Hide lyrics" if enabled else "Show lyrics"
		_update_lyrics(_sheet.at(_time))
	)
	BakeryUI.place(self, _captions, Rect2(1169, 96, 77, 42))
	_subtitles = Control.new()
	_subtitles.mouse_filter = Control.MOUSE_FILTER_IGNORE
	BakeryUI.place(self, _subtitles, Rect2(390, 0, 430, 105))
	_speaker = BakeryUI.label(_subtitles, "", Rect2(0, 18, 430, 30), 21, &"Accent", true)
	_lyric = BakeryUI.label(_subtitles, "", Rect2(0, 42, 430, 51), 31, &"Label", true)
	for label in [_speaker, _lyric]:
		label.add_theme_constant_override(&"outline_size", 6)
		label.add_theme_color_override(&"font_outline_color", Color("130f18"))


func prepare_opening() -> void:
	stop()
	_time = OPENING
	_skip.show()
	_skip.disabled = true
	entry.show()
	_captions.hide()
	_present()


func reveal_opening() -> void:
	if _opening_end_ms != 0:
		return
	_skip.disabled = false
	_opening_end_ms = Time.get_ticks_msec() - roundi(OPENING * 1000)
	_tea.volume_db = -9.0
	_tea.play()
	set_process(true)


func _process(delta: float) -> void:
	var previous := _time
	# Live audio follows real time. MovieWriter instead mixes a fixed sample count per frame.
	var movie := not Engine.get_write_movie_path().is_empty()
	if movie:
		_time += delta
	else:
		_time = (Time.get_ticks_msec() - _opening_end_ms) / 1000.0
	if _time >= (-delta * 0.5 if movie else 0.0):
		_time = 0.0
		opening_finished.emit()
		return
	if previous < -7.0 and _time >= -7.0:
		_street.play(_time + 7.0)
	_tea.volume_db = -9.0 - 46.0 * smoothstep(-9.0, -4.0, _time)
	_street.volume_linear = 0.28 * smoothstep(-7.0, -5.0, _time) * smoothstep(0.0, 3.8, -_time)
	_present()


func show_song() -> void:
	stop()
	_skip.hide()
	entry.hide()
	_captions.show()
	reset()


func reset() -> void:
	_highway_shown = false
	rhythm_visibility_changed.emit(false, -RhythmGameController.HIGHWAY_FADE_SECONDS)


func sync(seconds: float) -> void:
	_time = seconds
	if not _highway_shown and seconds >= _highway_start:
		_highway_shown = true
		rhythm_visibility_changed.emit(true, _highway_start)
	_present()


func _present() -> void:
	var cue := _sheet.at(_time)
	_stage.present(_time, GamePrefs.reduced_motion)
	_update_lyrics(cue)


func _update_lyrics(cue: Sheet.Cue) -> void:
	_subtitles.visible = _captions.button_pressed and cue.line > 0
	if _subtitles.visible:
		_speaker.text = cue.speaker
		_lyric.text = cue.lyric_anchor


func set_paused(paused: bool) -> void:
	if _opening_end_ms == 0:
		return
	_tea.stream_paused = paused
	_street.stream_paused = paused
	set_process(not paused)
	if not paused:
		_opening_end_ms = Time.get_ticks_msec() - roundi(_time * 1000)


func stop() -> void:
	set_process(false)
	_opening_end_ms = 0
	_tea.stop()
	_street.stop()
