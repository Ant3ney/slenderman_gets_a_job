extends Control

const INTRO := preload("res://scenes/startup/logo_intro.tscn")
const PAUSE := preload("res://scenes/menus/pause.tscn")
const CONFIRM_QUIT := preload("res://scenes/menus/confirm_quit.tscn")
const SETTINGS := preload("res://scenes/menus/settings.tscn")
const BAKERY_GAMEPLAY := preload("res://scenes/gameplay/rhythm_game.tscn")
const MORNING_RUSH_RECORDING := "res://resources/audio/morning_rush.tres"
const NEXT_SHIFT: Dictionary[StringName, StringName] = {
	&"first_shift": &"morning_rush",
	&"morning_rush": &"slender_must_fall",
	&"slender_must_fall": &"take_it_easy",
	&"take_it_easy": &"weight_of_a_name",
	&"weight_of_a_name": &"confrontation",
	&"confrontation": &"night",
	&"night": &"creed",
	&"creed": &"march",
	&"march": &"courtroom",
	&"courtroom": &"truth",
	&"truth": &"ruth",
}
const SCREENS := {
	&"headphones": preload("res://scenes/startup/headphones.tscn"),
	&"title": preload("res://scenes/menus/title.tscn"),
	&"main_menu": preload("res://scenes/menus/main_menu.tscn"),
	&"shifts": preload("res://scenes/menus/shifts.tscn"),
	&"difficulty": preload("res://scenes/menus/difficulty.tscn"),
	&"practice": preload("res://scenes/menus/practice.tscn"),
	&"credits": preload("res://scenes/menus/credits.tscn"),
	&"first_shift": BAKERY_GAMEPLAY,
	&"morning_rush": BAKERY_GAMEPLAY,
	&"slender_must_fall": preload("res://scenes/gameplay/slender_must_fall.tscn"),
	&"take_it_easy": preload("res://scenes/gameplay/take_it_easy.tscn"),
	&"weight_of_a_name": preload("res://scenes/gameplay/weight_of_a_name.tscn"),
	&"confrontation": preload("res://scenes/gameplay/confrontation.tscn"),
	&"night": preload("res://scenes/gameplay/night.tscn"),
	&"creed": preload("res://scenes/gameplay/creed.tscn"),
	&"march": preload("res://scenes/gameplay/march.tscn"),
	&"courtroom": preload("res://scenes/gameplay/courtroom.tscn"),
	&"truth": preload("res://scenes/gameplay/truth.tscn"),
	&"ruth": preload("res://scenes/gameplay/ruth.tscn"),
	&"results": preload("res://scenes/menus/results.tscn"),
	&"exit": preload("res://scenes/menus/exit.tscn"),
}

@onready var _screen_layer: Control = $ScreenLayer
@onready var _overlay_layer: Control = $OverlayLayer
@onready var _curtain: ColorRect = $Curtain

var _screen: StageScreen
var _overlay: StageScreen
var _switching := false
var _practice := false
var _movement := 0
var _speed := 1.0
var _teach_practice := false
var _theater := false
var _shift := &"first_shift"
var _difficulty := RhythmDifficulty.Level.NORMAL
var _result: ScoreManager
var _result_recording: ShiftRecording
var _result_was_loss := false
var _foreground := true
var _portrait := false
var _browser_focus_callback: JavaScriptObject


func _ready() -> void:
	_apply_theme()
	GamePrefs.accessibility_changed.connect(_apply_theme)
	_screen = _mount(INTRO, _screen_layer)
	if OS.has_feature("web"):
		_connect_browser_focus()
	else:
		get_tree().auto_accept_quit = false
		get_window().close_requested.connect(_route.bind(&"quit"))


func _apply_theme() -> void:
	theme = BakeryUI.active_theme()


func _mount(packed: PackedScene, layer: Control) -> StageScreen:
	var instance := packed.instantiate() as StageScreen
	if instance is RhythmGameController:
		instance.practice = _practice
		instance.teach_practice = _teach_practice
		instance.theater = _theater
		var difficulty := RhythmDifficulty.Level.NORMAL if _theater else _difficulty
		match _shift:
			&"morning_rush":
				instance.morning_rush = true
				instance.recording = load(MORNING_RUSH_RECORDING) as ShiftRecording
				instance.chart_path = RhythmDifficulty.MORNING_RUSH_CHARTS[difficulty]
			&"slender_must_fall":
				instance.chart_path = RhythmDifficulty.SLENDER_MUST_FALL_CHARTS[difficulty]
			&"take_it_easy":
				instance.chart_path = RhythmDifficulty.TAKE_IT_EASY_CHARTS[difficulty]
			&"weight_of_a_name":
				instance.chart_path = RhythmDifficulty.WEIGHT_OF_A_NAME_CHARTS[difficulty]
			&"confrontation":
				instance.chart_path = RhythmDifficulty.CONFRONTATION_CHARTS[difficulty]
			&"night":
				instance.chart_path = RhythmDifficulty.NIGHT_CHARTS[difficulty]
			&"creed":
				instance.chart_path = RhythmDifficulty.CREED_CHARTS[difficulty]
			&"march":
				instance.chart_path = RhythmDifficulty.MARCH_CHARTS[difficulty]
			&"courtroom":
				instance.chart_path = RhythmDifficulty.COURTROOM_CHARTS[difficulty]
			&"truth":
				instance.chart_path = RhythmDifficulty.TRUTH_CHARTS[difficulty]
			&"ruth":
				instance.chart_path = RhythmDifficulty.RUTH_CHARTS[difficulty]
			&"first_shift":
				if difficulty != RhythmDifficulty.Level.NORMAL:
					instance.chart_path = RhythmDifficulty.CHARTS[difficulty]
		if _practice and _shift in [&"take_it_easy", &"confrontation", &"night", &"creed", &"march", &"courtroom", &"truth", &"ruth"]:
			instance.practice_movement = _movement
			instance.playback_rate = _speed
	elif instance is DifficultyMenu:
		if _shift == &"morning_rush":
			instance.shift_title = "The Morning Rush"
		elif _shift == &"slender_must_fall":
			instance.shift_title = "Slender Must Fall"
		elif _shift == &"take_it_easy":
			instance.shift_title = "Take It Easy, Do It Well"
			instance.offer_rehearsal = true
		elif _shift == &"weight_of_a_name":
			instance.shift_title = "The Weight of a Name"
		elif _shift in [&"courtroom", &"truth", &"ruth"]:
			instance.truth = _shift == &"truth"
			instance.ruth = _shift == &"ruth"
			instance.shift_title = _three_chart_recording().title
			instance.offer_rehearsal = true
			instance.courtroom = true
		elif _shift == &"march":
			instance.shift_title = "We March Until It’s Done"
			instance.offer_rehearsal = true
			instance.march = true
		elif _shift == &"creed":
			instance.shift_title = "Freddy’s Creed"
			instance.offer_rehearsal = true
			instance.creed = true
		elif _shift in [&"confrontation", &"night"]:
			instance.night = _shift == &"night"
			instance.shift_title = "Let the Night Unfold" if instance.night else "The Confrontation"
			instance.offer_rehearsal = true
			instance.duet = true
		instance.selected.connect(_select_difficulty)
	elif instance is Playbill and instance.page == Playbill.Page.SHIFTS:
		instance.theater = _theater
	elif instance is Playbill and instance.page == Playbill.Page.RESULTS:
		instance.performance = _result
		instance.practice_result = _practice
		instance.failed_result = _result_was_loss
		instance.duet_result = _shift in [&"confrontation", &"night", &"creed", &"march", &"courtroom", &"truth", &"ruth"]
		instance.next_shift_available = NEXT_SHIFT.has(_shift) and not (_practice or _result_was_loss)
		instance.recording = _result_recording
		_result_recording = null
		instance.difficulty = _difficulty
	instance.requested.connect(_route)
	layer.add_child(instance)
	return instance


func _select_difficulty(level: RhythmDifficulty.Level) -> void:
	if _switching:
		return
	_difficulty = level
	var menu := _screen as DifficultyMenu
	if menu.rehearsing:
		_movement = menu.movement
		_speed = menu.speed
		_route(&"rehearse")
	else:
		_route(&"gameplay")


func _route(destination: StringName) -> void:
	if _switching:
		return
	match destination:
		&"pause":
			_open_pause()
		&"resume":
			_resume()
		&"restart":
			if _foreground:
				_clear_overlay()
				(_screen as RhythmGameController).restart_gameplay()
		&"settings":
			if _screen is RhythmGameController:
				_show_overlay(SETTINGS)
			else:
				_switch(SETTINGS)
		&"back_settings":
			GamePrefs.flush()
			if _screen is RhythmGameController:
				_show_overlay(PAUSE)
			else:
				_switch(SCREENS[&"main_menu"])
		&"quit":
			if OS.has_feature("web"):
				_switch(SCREENS[&"exit"])
			else:
				if _screen is RhythmGameController:
					(_screen as RhythmGameController).pause_gameplay()
				_show_overlay(CONFIRM_QUIT)
		&"cancel_quit":
			if _screen is RhythmGameController:
				_show_overlay(PAUSE)
			else:
				_clear_overlay()
				_screen.focus_primary()
		&"exit_application":
			if _screen is RhythmGameController:
				(_screen as RhythmGameController).stop_gameplay()
			GamePrefs.flush()
			get_tree().quit()
		&"shifts", &"theater":
			_theater = destination == &"theater"
			_switch(SCREENS[&"shifts"])
		&"first_shift", &"morning_rush", &"slender_must_fall", &"take_it_easy", &"weight_of_a_name", &"confrontation", &"night", &"creed", &"march", &"courtroom", &"truth", &"ruth":
			_shift = destination
			if _theater:
				_practice = false
				_teach_practice = false
				_result = null
				_switch(SCREENS[_shift])
			else:
				_switch(SCREENS[&"difficulty"])
		&"gameplay", &"practice_play", &"rehearse", &"replay", &"next_shift":
			_teach_practice = destination == &"practice_play"
			if destination != &"replay":
				_practice = _teach_practice or destination == &"rehearse"
				if _teach_practice:
					_shift = &"first_shift"
					_difficulty = RhythmDifficulty.Level.NORMAL
			_result = null
			if destination == &"next_shift":
				_shift = NEXT_SHIFT[_shift]
				if _shift == &"courtroom":
					_difficulty = clampi(_difficulty, RhythmDifficulty.Level.EASY, RhythmDifficulty.Level.HARD) as RhythmDifficulty.Level
			_switch(SCREENS[_shift])
		&"results":
			var gameplay := _screen as RhythmGameController
			_result = gameplay.result
			_result_recording = gameplay.recording
			_result_was_loss = gameplay.lost
			if not _practice and _result != null and not _result_was_loss:
				GamePrefs.complete_duet(_shift)
			_switch(SCREENS[&"results"])
		_:
			if SCREENS.has(destination):
				_theater = false
				_switch(SCREENS[destination])


func _switch(packed: PackedScene) -> void:
	_switching = true
	_curtain.mouse_filter = Control.MOUSE_FILTER_STOP
	if _screen is RhythmGameController:
		(_screen as RhythmGameController).stop_gameplay()
	await _fade_to(1.0, 0.17)
	var title_card: Control
	if OS.has_feature("web") and packed in [SCREENS[&"march"], SCREENS[&"courtroom"], SCREENS[&"truth"], SCREENS[&"ruth"]]:
		# Paint the title before building the cast and compiling the stage shaders.
		title_card = _loading_title()
		await RenderingServer.frame_post_draw
		await get_tree().process_frame
	_clear_overlay()
	_screen_layer.remove_child(_screen)
	_screen.queue_free()
	_screen = _mount(packed, _screen_layer)
	if _screen is RhythmGameController and OS.has_feature("web"):
		await (_screen as RhythmGameController)._sequence.warm_up()
	if title_card:
		title_card.queue_free()
	if _screen is RhythmGameController and not _foreground:
		_open_pause()
	if not is_instance_valid(_overlay):
		_screen.focus_primary()
	await _fade_to(0.0, 0.27)
	_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_switching = false
	if _screen is RhythmGameController:
		(_screen as RhythmGameController).reveal_finished()


func _three_chart_recording() -> ShiftRecording:
	if _shift == &"ruth":
		return preload("res://resources/audio/ruth.tres")
	if _shift == &"truth":
		return preload("res://resources/audio/truth.tres")
	return preload("res://resources/audio/courtroom.tres")


func _loading_title() -> Control:
	var card := Control.new()
	BakeryUI.place(_curtain, card, BakeryUI.STAGE)
	var song := preload("res://resources/audio/march.tres")
	if _shift != &"march":
		song = _three_chart_recording()
	BakeryUI.label(card, song.title, Rect2(60, 282, 1160, 92), 57, &"Heading", true)
	BakeryUI.rule(card, Vector2(640, 389), 402)
	BakeryUI.label(card, "Loading", Rect2(400, 401, 480, 44), 26, &"Accent", true)
	return card


func _fade_to(alpha: float, duration: float) -> void:
	if GamePrefs.reduced_motion:
		_curtain.color.a = alpha
		await get_tree().process_frame
		return
	var tween := create_tween()
	tween.tween_property(_curtain, "color:a", alpha, duration).set_trans(Tween.TRANS_SINE)
	await tween.finished


func _show_overlay(packed: PackedScene) -> void:
	_clear_overlay()
	_screen.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	_overlay = _mount(packed, _overlay_layer)
	_overlay.focus_primary()


func _clear_overlay() -> void:
	if is_instance_valid(_overlay):
		_overlay_layer.remove_child(_overlay)
		_overlay.queue_free()
		_overlay = null
	if is_instance_valid(_screen):
		_screen.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_ENABLED


func _open_pause() -> void:
	var gameplay := _screen as RhythmGameController
	if gameplay and not gameplay.paused and not gameplay.lost:
		gameplay.pause_gameplay()
		_show_overlay(PAUSE)


func _resume() -> void:
	if _screen is RhythmGameController and _foreground:
		_clear_overlay()
		(_screen as RhythmGameController).resume_gameplay()


func _input(_event: InputEvent) -> void:
	if _portrait:
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if _switching:
		get_viewport().set_input_as_handled()
		return
	var pad_pause := event.is_action_pressed(&"pause_game") and _screen is RhythmGameController
	if not event.is_action_pressed(&"ui_cancel") and not pad_pause:
		return
	var receiver := _overlay if is_instance_valid(_overlay) else _screen
	if receiver.handle_back():
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_lost_focus()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_foreground = not _portrait


func _connect_browser_focus() -> void:
	var window := JavaScriptBridge.get_interface("window")
	var document := JavaScriptBridge.get_interface("document")
	_browser_focus_callback = JavaScriptBridge.create_callback(_on_browser_focus_event)
	document.addEventListener("visibilitychange", _browser_focus_callback)
	window.addEventListener("blur", _browser_focus_callback)
	window.addEventListener("focus", _browser_focus_callback)
	window.addEventListener("bakeryorientationchange", _browser_focus_callback)
	_portrait = _browser_in_portrait()
	_foreground = not _portrait and not bool(document.hidden)


func _on_browser_focus_event(arguments: Array) -> void:
	var event: JavaScriptObject = arguments[0]
	var blurred := String(event.type) == "blur"
	var hidden := bool(JavaScriptBridge.eval("document.hidden", true))
	_portrait = _browser_in_portrait()
	if blurred or hidden or _portrait:
		_lost_focus()
	else:
		_foreground = true


func _browser_in_portrait() -> bool:
	return OS.has_feature("web") and bool(JavaScriptBridge.eval(
		"Boolean(globalThis.BakeryDisplay?.isPortrait())", true
	))


func _lost_focus() -> void:
	_foreground = false
	_open_pause()
	GamePrefs.flush()
