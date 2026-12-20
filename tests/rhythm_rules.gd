extends Node

const ConfrontationSequence := preload("res://scripts/gameplay/confrontation/performance.gd")

class ClockTransport extends SongTransport:
	var recorded_position := 0.0

	func start() -> void:
		recorded_position = 0.0

	func pause() -> void:
		pass

	func resume() -> void:
		pass

	func seek(to: float) -> void:
		recorded_position = to

	func position() -> float:
		return recorded_position

	func duration() -> float:
		return 240.039

	func uses_mixer_clock() -> bool:
		return false

var _failures := 0


func _ready() -> void:
	_check_bundled_chart()
	_check_difficulty_charts()
	_check_morning_rush_charts()
	_check_morning_rush_assets()
	_check_slender_must_fall()
	preload("res://tests/tea_charts.gd").check(_expect)
	_check_tea_shift()
	preload("res://tests/passage.gd").check(self, _expect)
	_check_solo_and_choir()
	_check_chart_during_cutaway()
	_check_windows_and_chords()
	_check_controller_chord()
	_check_pointer_chord()
	_check_practice_lesson()
	_check_theater_mode()
	_check_sustains()
	_check_combo_and_zero_input()
	_check_clock_and_cinematics()
	_check_adaptive_music()
	_check_intermediate_recovery()
	await _check_stem_transport()
	print("Rhythm rules: %d failure(s)." % _failures)
	get_tree().quit(_failures)


func _check_theater_mode() -> void:
	var bakery := preload("res://scenes/gameplay/rhythm_game.tscn").instantiate() as RhythmGameController
	bakery.theater = true
	add_child(bakery)
	bakery.reveal_finished()
	var door := bakery._sequence as BakerySequence
	_expect(not door.entry.visible and not door._wait.is_stopped(), "Open the theater bakery without an input prompt")
	door._wait.timeout.emit()
	_expect(door._scene == BakerySequence.Scene.OPENING, "Keep the bakery entrance action")
	bakery.stop_gameplay()
	bakery.free()

	var game := preload("res://scenes/gameplay/confrontation.tscn").instantiate() as RhythmGameController
	game.theater = true
	var destinations: Array[StringName] = []
	game.requested.connect(func(to: StringName) -> void: destinations.append(to))
	add_child(game)
	game.reveal_finished()
	var sequence := game._sequence as ConfrontationSequence
	for _step in 60:
		if game._started:
			break
		_expect(not sequence._action.visible, "Keep lane prompts hidden during theater dialogue")
		sequence._voice.stop()
		sequence._process(20.0)
	_expect(game._started and game._hud.visible and not game._highway.visible, "Play the theater song with its HUD and no lanes")
	_expect(game._judge == null and not game._accepting_notes() and not sequence._lesson.visible,
		"Ignore note input and hide lesson prompts in theater")
	game._transport.seek(game._clock.duration())
	for _step in 30:
		if not destinations.is_empty():
			break
		sequence._voice.stop()
		sequence._process(20.0)
	_expect(destinations == [&"theater"] and game.result == null, "Finish the theater coda without a Continue prompt or results")
	game.stop_gameplay()
	game.free()


func _check_bundled_chart() -> void:
	var loader := BeatmapLoader.new()
	var chart := loader.load_file("res://resources/charts/slenderman_standard_draft.chart.json", 240.039)
	_expect(chart != null and chart.size() > 500 and chart.longest_hold > 0.4, "Play the bundled chart with authored holds")
	_expect(chart != null and not chart.markers.is_empty(), "Read measured beat markers")
	chart = loader.read_chart({"notes": [
		{"time": 1.0, "lane": 0, "type": "hold", "duration": 0.5},
		{"time": 1.3, "lane": 0, "type": "tap"}
	]}, 2.0)
	_expect(chart == null and not loader.error.is_empty(), "Reject notes that overlap a hold in the same lane")


func _check_difficulty_charts() -> void:
	var loader := BeatmapLoader.new()
	var duration := preload("res://resources/audio/bakery_shift.tres").audio.get_length()
	var previous_count := 0
	for level in RhythmDifficulty.LEVELS:
		var chart := loader.load_file(RhythmDifficulty.CHARTS[level], duration)
		var label := RhythmDifficulty.TITLES[level]
		_expect(chart != null, "Load the %s chart against the bundled recording: %s" % [label, loader.error])
		if chart:
			_expect(chart.size() > previous_count, "%s has more playable notes than the preceding level" % label)
			previous_count = chart.size()


func _check_morning_rush_charts() -> void:
	var recording := preload("res://resources/audio/morning_rush.tres")
	_expect(recording.has_stems(), "Morning Rush has both aligned stems")
	var duration := recording.vocals.get_length()
	var loader := BeatmapLoader.new()
	var previous_count := 0
	var calibration := GamePrefs.MAX_TIMING_OFFSET_MS * 0.001
	var visibility := MorningRushScreenplay.song_cues().filter(
		func(cue: CinematicCue) -> bool: return cue.action == &"rhythm_visibility"
	)
	visibility.sort_custom(func(a: CinematicCue, b: CinematicCue) -> bool: return a.seconds < b.seconds)
	for level in RhythmDifficulty.LEVELS:
		var chart := loader.load_file(RhythmDifficulty.MORNING_RUSH_CHARTS[level], duration)
		var label := RhythmDifficulty.TITLES[level]
		_expect(chart != null, "Load the Morning Rush %s chart: %s" % [label, loader.error])
		if chart == null:
			continue
		_expect(chart.size() > previous_count, "Morning Rush %s increases note count" % label)
		previous_count = chart.size()
		var windows_clear := true
		for index in visibility.size():
			var cue: CinematicCue = visibility[index]
			if cue.payload["visible"]:
				continue
			var next := duration
			if index + 1 < visibility.size():
				next = visibility[index + 1].seconds + NoteRenderer.APPROACH + calibration
				next += RhythmGameController.HIGHWAY_FADE_SECONDS
			for note in chart.size():
				var last_input := maxf(chart.ends[note], chart.times[note] + InputJudge.GOOD_WINDOW)
				if last_input + calibration >= cue.seconds and chart.times[note] < next:
					windows_clear = false
		_expect(windows_clear, "Morning Rush %s keeps every playable note outside hidden sections" % label)


func _check_morning_rush_assets() -> void:
	var shots := {"r00": true, "rt01": true}
	for cue in MorningRushScreenplay.song_cues():
		if cue.action == &"bakery_shot":
			shots[cue.payload["id"]] = true
	var opening_duration := 0.5
	var rush_reveal := -1.0
	var lines := MorningRushScreenplay.OPENING + MorningRushScreenplay.CODA
	for index in lines.size():
		var line: Array = lines[index]
		shots[line[0]] = true
		var path := BakerySequence.AUDIO % line[1]
		var clip := load(path) as AudioStreamMP3 if ResourceLoader.exists(path) else null
		_expect(clip != null and clip.get_length() > 0.0 and not clip.loop, "Play dialogue for %s" % line[1])
		if clip != null and index < MorningRushScreenplay.OPENING.size():
			if line[0] == "rt05" and rush_reveal < 0.0:
				rush_reveal = opening_duration
			opening_duration += clip.get_length() + BakerySequence.LINE_GAP
	for shot in shots:
		_expect(ResourceLoader.exists(BakerySequence.ART % shot, "Texture2D"), "Load Morning Rush shot %s" % shot)
	_expect(opening_duration >= 105.0 and opening_duration <= 145.0, "Tuesday opening lasts about two minutes")
	_expect(rush_reveal >= 45.0 and rush_reveal <= 75.0, "Tuesday rush emerges about a minute into the opening")


func _check_slender_must_fall() -> void:
	var game := preload("res://scenes/gameplay/slender_must_fall.tscn").instantiate() as RhythmGameController
	add_child(game)
	var scene := game._sequence
	var duration := game._clock.duration()
	_expect(not game._transport.uses_stems() and absf(duration - 229.960) < 0.03,
		"Play the replacement stereo master")
	var previous_end := -INF
	var lyrics := PackedFloat64Array()
	for cue in scene._sheet.cues:
		var start: float = cue.verified_start_seconds
		var end: float = cue.verified_end_seconds
		_expect(start >= previous_end and start < end and end <= duration, "Time cue %s within the track" % cue.cue_id)
		_expect(scene._sheet.at(start) == cue, "Resolve %s on its first frame" % cue.cue_id)
		previous_end = end
		if cue.line > 0:
			lyrics.append(start)
	_expect(lyrics.size() == 102 and scene._sheet.at(0.0).shot_id == 4,
		"Start at the facade and cover all seventeen stanzas")
	var first_lyric := 17.470
	_expect(scene._sheet.at(first_lyric - 0.001).line == 0 and scene._sheet.at(first_lyric).lyric_anchor == "Lights fade",
		"Enter on the first sung word of the replacement master")
	_check_fall_charts(duration, first_lyric, lyrics)
	_expect(game._chart != null and game._judge != null, "Load a scored chart for Slender Must Fall")
	var stage = scene._stage
	var house = stage.cast.house
	var shots := {}
	for start in stage._starts:
		scene.sync(start)
		var cue = scene._sheet.at(start)
		shots[cue.shot_id] = true
		var directory := "screenplay" if stage.shot in ["s06", "s15", "s22", "r15"] else "tribunal"
		_expect(ResourceLoader.exists("res://assets/art/%s/%s.webp" % [directory, stage.shot]),
			"Keep the reference board for %s" % cue.cue_id)
		_expect(stage._screen.get_camera_3d() == stage.camera and stage.camera.transform.is_finite()
			and (stage._prelude.visible or stage._forest.visible or stage.cast.visible),
			"Compose the live scene for %s" % cue.cue_id)
	_expect(shots.size() == 31, "Cover every shot from the tea break to the release")
	var motion := GamePrefs.reduced_motion
	for reduced in [false, true]:
		GamePrefs.reduced_motion = reduced
		scene.show_song()
		if not reduced:
			for i in range(1, stage._starts.size()):
				if stage._cuts[i] in stage.PRELUDE or stage._cuts[i - 1] in stage.PRELUDE:
					continue
				if "s06" not in [stage._cuts[i - 1], stage._cuts[i]]:
					_check_camera_turn(scene, stage.camera, stage._starts[i])
			_check_camera_turn(scene, stage.camera, 0.0)
		scene.sync(12.0)
		game._render(12.0)
		_expect(is_zero_approx(game._highway.modulate.a), "Leave the instrumental introduction clear")
		_expect(stage.shot == "asleep", "Start with all four performers asleep")
		var dark: float = house.atmosphere.ambient_light_energy
		_expect(is_zero_approx(house._main.light_energy) and not house._marquee.visible,
			"Keep the spots and marquee off before Freddy wakes")
		scene.sync(16.0)
		_expect(stage.shot == "first_light" and house._main.light_energy > 0
			and is_zero_approx(house._wings[0].light_energy), "Light Freddy alone before the solo")
		for time in [16.8, first_lyric, 85.81, 130.064, 206.0, 219.5, 228.07]:
			scene.sync(time)
			game._render(time)
			_expect(is_equal_approx(game._highway.modulate.a, 1.0) and game._highway._renderer._slot_count > 0,
				"Show the approach, voices and instrumental ending at %.2f" % time)
		scene.sync(109.252)
		var clown = stage.cast.guests[0]
		var solo_pose: Transform3D = clown.jaw.transform
		var framing: Transform3D = stage.camera.transform
		_expect(clown._fire.visible, "Light the clown's throat during the teeth reveal")
		scene.sync(130.064)
		_expect(not stage.cast.wings[0].eyes.visible, "Keep the wings dark until their entrance")
		_expect(stage.shot == "await", "Keep the band dormant through the question")
		scene.sync(130.065)
		_expect(stage.cast.wings[0].eyes.visible, "Power up the wings on the answer")
		_expect(scene._lyric.text == "His bread" and stage.shot == "answer",
			"Wake Bonnie, Chica and Foxy on the first ensemble lyric")
		scene.sync(146.565)
		_expect(stage.shot == "soma", "Point to the diver on the first And you")
		scene.sync(147.955)
		_expect(stage.shot == "amnesia", "Point to the Brute on the second And you")
		scene.sync(206.0)
		_expect(stage.shot == "crimson" and stage.band.visible and stage.company.visible
			and stage.band.get_child_count() == 4 and stage.company.get_child_count() == 10,
			"Hold all fourteen performers through the title")
		var tableau: String = stage.shot
		var final_camera: Transform3D = stage.camera.transform
		var held_head: Transform3D = clown.head.global_transform
		_expect(house.atmosphere.ambient_light_energy > dark * 3 and house._marquee.visible
			and house._wings[0].light_energy > 0, "Bring up the full rig for the title")
		_expect(stage.camera.fov < 26 and stage.camera.position.z > 17 and stage.camera.focus_plane.visible,
			"Frame the company with the long lens")
		scene.sync(208.62)
		_expect(final_camera.is_equal_approx(stage.camera.transform) if reduced else stage.camera.fov < 16,
			"Punch in on fall only with camera motion enabled")
		scene.sync(209.428)
		var dancers: Array = stage.band.get_children() + stage.company.get_children()
		var feet: Array[Vector3] = []
		for dancer in dancers:
			feet.append(dancer.legs[0].end.position)
		var beam: Transform3D = house._fan[0].transform
		scene.sync(209.898)
		_expect(beam.is_equal_approx(house._fan[0].transform) == reduced, "Sweep the lights on the beat")
		for i in dancers.size():
			var step := feet[i].distance_to(dancers[i].legs[0].end.position)
			_expect(is_zero_approx(step) if reduced else step > 0.35, "Check the kick for %s" % dancers[i].role)
		scene.sync(218.034)
		_expect(final_camera.is_equal_approx(stage.camera.transform)
			and held_head.is_equal_approx(clown.head.global_transform), "Return to the title pose after the kicks")
		_expect(scene._lyric.text == "SLENDERMAN MUST FALL", "Hold the title through the sustained vocal")
		scene.sync(218.035)
		_expect(not scene._subtitles.visible and stage.shot == tableau, "Begin the release after the vocal")
		scene.sync(227.835)
		var apex: float = stage.cast.lead.position.y
		scene.sync(228.07)
		var drop: float = apex - stage.cast.lead.position.y
		_expect(is_zero_approx(drop) if reduced else drop > 0.3, "Land the jump on the final chord")
		scene.sync(duration)
		_expect(not scene._subtitles.visible and scene._sheet.at(duration).shot_id == 31
			and stage.shot == tableau, "Hold the stage to natural end")
		scene.sync(109.252)
		_expect(framing.is_equal_approx(stage.camera.transform) and solo_pose.is_equal_approx(clown.jaw.transform),
			"Restore the same framing and moving jaw after a backward seek")
	GamePrefs.reduced_motion = motion
	game.free()


func _check_fall_charts(duration: float, first_lyric: float, lyrics: PackedFloat64Array) -> void:
	var loader := BeatmapLoader.new()
	var previous_count := 0
	for level in RhythmDifficulty.LEVELS:
		var chart := loader.load_file(RhythmDifficulty.SLENDER_MUST_FALL_CHARTS[level], duration)
		var label := "Slender Must Fall " + RhythmDifficulty.TITLES[level]
		_expect(chart != null, "Load %s: %s" % [label, loader.error])
		if not chart:
			continue
		_expect(chart.size() > previous_count, label + " increases note count")
		previous_count = chart.size()
		_expect(is_equal_approx(chart.times[0], first_lyric), label + " starts with Lights")
		for time in lyrics:
			var note_index := chart.times.bsearch(time - 0.0005)
			_expect(note_index < chart.size() and absf(chart.times[note_index] - time) < 0.0005,
				"%s charts the phrase at %.3f" % [label, time])
		var covered_until := first_lyric
		var gap := 0.0
		for note in chart.size():
			gap = maxf(gap, chart.times[note] - covered_until)
			covered_until = maxf(covered_until, chart.ends[note])
		_expect(gap < 1.85, label + " keeps a continuous rhythm through the final refrain")
		_expect(is_equal_approx(chart.times[-1], 228.070), label + " reaches the last orchestral accent")
		if level == RhythmDifficulty.Level.SUPER_EASY:
			_expect(chart.longest_hold == 0.0 and chart.lane_indices[0].is_empty() and chart.lane_indices[3].is_empty(),
				"Super Easy uses single taps on the two center lanes")
		else:
			_expect(is_equal_approx(covered_until, 229.680), label + " sustains the last chord through its decay")


func _check_tea_shift() -> void:
	var packed := preload("res://scenes/gameplay/take_it_easy.tscn")
	var game := packed.instantiate() as RhythmGameController
	add_child(game)
	var sequence := game._sequence
	game.reveal_finished()
	sequence._next.pressed.emit()
	_expect(sequence._voice.playing and not game._transport.is_playing(), "Keep dialogue before the song")
	game.pause_gameplay()
	_expect(sequence._voice.stream_paused and sequence._wait.paused, "Pause tea dialogue and reaction holds")
	game.resume_gameplay()
	sequence._skip.pressed.emit()
	_expect(not sequence._voice.playing and game._transport.is_playing(), "Stop dialogue on Skip")
	_expect(game._horror == null and not game.allow_collapse, "Allow the whole crew to take their break")
	var stage = sequence._stage
	for lines: Array in [TeaDialogue.OPENING, TeaDialogue.CLOSING]:
		var cue := 0
		for i in lines.size():
			var row: Array = lines[i]
			cue = 0 if i == 0 or lines[i - 1][0] != row[0] else cue + 1
			stage.frame_dialogue(row[0], row[1], cue, 1.08, 0.5, not row[1].is_empty())
			_expect(ResourceLoader.exists(stage.ART % row[0]) and stage.shot == row[0]
				and stage.shop.camera.transform.is_finite(), "Compose bakery dialogue " + row[0])
	for index in TeaCueSheet.LINES.size():
		var line: Array = TeaCueSheet.LINES[index]
		sequence.sync(line[0])
		var shot := "m%02d" % (1 + floori(index / 3.0))
		_expect(stage.shot == shot and stage._screen.get_camera_3d() == stage.shop.camera, "Show the singer at " + shot)
		_expect(sequence._speaker.text == line[2] and sequence._line.text == line[3], "Caption " + shot)
		var name_on_cue := "slender" if line[2] == "Slenderman" else str(line[2]).to_lower()
		var singers := ["tomas", "slender", "ben"] if line[2] == "All men" else [name_on_cue]
		_expect(stage.singers == singers, "Cue the correct singers in " + shot)
		for baker in singers:
			_expect(stage.shop.actors.has(baker) and stage.shop.actors[baker].is_visible_in_tree(),
				"Keep %s in the 3D scene for %s" % [baker, shot])
	for note in game._chart.size():
		sequence.sync(game._chart.ends[note])
		_expect(game._rhythm_visible and sequence._inset.visible, "Keep all tea notes and tails visible")
	_check_tea_camera(sequence)
	sequence._captions.button_pressed = false
	_expect(not sequence._subtitles.visible, "Hide lyrics with CC")
	sequence.sync(TeaCueSheet.LINES[-1][1])
	_expect(stage.shot == "toast" and not sequence._inset.visible, "Raise the cups after the final lyric")
	game._clock.seek(game._clock.duration())
	_expect(game.result.misses == game._chart.size() and not game.lost, "Finish with no input")
	_expect(stage.shot == "post01" and not game._highway.visible, "Pour tea after playback ends")
	game.pause_gameplay()
	game.restart_gameplay()
	_expect(stage.shot == "pre01" and game._score.judged_notes() == 0, "Reset tea score and staging")
	game.stop_gameplay()
	game.free()


func _check_camera_turn(sequence: ShiftSequence, camera: Camera3D, at: float) -> void:
	sequence.sync(at - 0.001)
	var before := camera.transform
	var lens := camera.fov
	sequence.sync(at + 0.001)
	var after := camera.transform
	_expect(before.origin.distance_to(after.origin) < 0.12 and before.basis.z.dot(after.basis.z) > 0.99995
		and before.basis.y.dot(after.basis.y) > 0.99995 and absf(lens - camera.fov) < 0.2,
		"Keep the eye, aim, roll and lens continuous at %.3f" % at)
	sequence.sync(at + 2.0)
	if sequence is BakerySequence:
		sequence.reset()
	sequence.sync(at + 0.001)
	_expect(camera.transform.is_equal_approx(after), "Reconstruct the camera turn at %.3f after seeking" % at)


func _check_tea_camera(sequence: ShiftSequence) -> void:
	var saved := GamePrefs.reduced_motion
	var stage = sequence._stage
	var camera: Camera3D = stage.shop.camera
	var tomas = stage.shop.actor("tomas")
	GamePrefs.reduced_motion = false
	for i in range(0, TeaCueSheet.LINES.size(), 3):
		_check_camera_turn(sequence, camera, TeaCueSheet.LINES[i][0])
	sequence.sync(26.405)
	_expect(tomas.visible and stage.shop.actor("slender").visible and tomas.position.x < -1.0,
		"Keep both bakers on separate marks during the first reply")
	stage.frame_dialogue("post02", "Ben", 2, 3.0, 0.0, true)
	stage.frame_dialogue("post02", "Ben", 2, 5.0, 1.0, false)
	var ben := camera.transform
	stage.frame_dialogue("post02", "Tomas", 3, 5.0, 0.0, true)
	_expect(ben.is_equal_approx(camera.transform), "Start the reply at Ben's framing")
	stage.frame_dialogue("post02", "Tomas", 3, 5.5, 0.25, true)
	var halfway := camera.transform
	stage.frame_dialogue("post02", "Tomas", 3, 6.1, 0.55, true)
	_expect(not halfway.is_equal_approx(ben) and not halfway.is_equal_approx(camera.transform),
		"Pan between speakers at the table")
	for reduced in [false, true]:
		GamePrefs.reduced_motion = reduced
		sequence.sync(48.1)
		var clock: Transform3D = camera.transform
		sequence.sync(49.8)
		_expect(not camera.transform.is_equal_approx(clock), "Cut back from the clock to Tomas")
		sequence.sync(51.6)
		var pose: Transform3D = tomas.head.global_transform
		var shot := camera.transform
		var lens := camera.fov
		_expect(absf(camera.basis.x.y) > 0.1 and tomas.right.position.y > 1.55 and not tomas._eyes.visible,
			"Keep the Dutch angle, closed eyes and raised arm in both versions of Tomas's lament")
		sequence.sync(52.65)
		_expect(shot.is_equal_approx(camera.transform) == reduced
			and pose.is_equal_approx(tomas.head.global_transform) == reduced,
			"Hold the expressive pose between cuts only in Reduced Motion")
		sequence.sync(117.0)
		var opening_lens := camera.fov
		sequence.sync(121.5)
		_expect(camera.fov > opening_lens + 20.0 and stage.shop.sun.light_energy < 0.4,
			"Widen the lens and dim the bakery on the blackout lyric")
		sequence.sync(156.6)
		var phone: Transform3D = camera.transform
		sequence.sync(TeaCueSheet.PHONE_STATIC_AT)
		_expect(stage._poses.stations["ben"]._stock["snow"].visible and not phone.is_equal_approx(camera.transform),
			"Reframe the phone as the static appears")
		sequence.sync(388.72)
		_expect(stage.shop.actor("slender").right.position.y > 2.2, "Keep the final outstretched pose")
		sequence.sync(51.6)
		_expect(shot.is_equal_approx(camera.transform) and is_equal_approx(lens, camera.fov)
			and pose.is_equal_approx(tomas.head.global_transform) and not stage._poses.stations["ben"]._stock["snow"].visible,
			"Restore the same pose, lens and props after seeking")
	GamePrefs.reduced_motion = saved


func _check_solo_and_choir() -> void:
	var original_motion := GamePrefs.reduced_motion
	GamePrefs.reduced_motion = false
	var game := preload("res://scenes/gameplay/rhythm_game.tscn").instantiate() as RhythmGameController
	game.morning_rush = true
	game.recording = preload("res://resources/audio/morning_rush.tres")
	game.chart_path = RhythmDifficulty.MORNING_RUSH_CHARTS[RhythmDifficulty.Level.NORMAL]
	add_child(game)
	var director := (game._sequence as BakerySequence)._director
	_check_bakery_stage(director, MorningRushScreenplay.OPENING, MorningRushScreenplay.CODA)
	_check_market_work(game, director)
	var shot := director._eli_flow
	var start := MorningRushScreenplay.GUITAR_SOLO + MorningRushScreenplay.MP3_LEAD
	var finish := MorningRushScreenplay.QUIET_CHOIR + MorningRushScreenplay.MP3_LEAD
	var shop := director.shop
	for time: float in MorningRushScreenplay.SHOTS:
		if time > 0 and time < start:
			_check_camera_turn(game._sequence, shop.camera, time + MorningRushScreenplay.MP3_LEAD)
	director.sync(172.8)
	var turn := shop.camera.transform
	director.sync(start - 0.1)
	_expect(not shot.visible, "Eli's push-in waits for the guitar solo")
	var entrance := shop.camera.transform
	director.sync(start)
	_expect(not turn.is_equal_approx(entrance) and entrance.origin.distance_to(shop.camera.position) < 0.05,
		"Follow Eli to the solo without jumping to another camera")
	_expect(shot.visible and is_zero_approx(shot.progress), "Start the solo wide on Eli")
	var late := lerpf(start, finish, 0.78)
	director.sync(late)
	game._render(late)
	_expect(
		shot.visible and is_equal_approx(shot.progress, 0.78) and game._highway._renderer._slot_count > 0,
		"Keep chart notes visible through the same continuous solo shot"
	)
	director.sync(finish)
	_expect(not shot.visible and game._sequence._shot == "r12-knead", "Cut to the crew at the end of Eli's solo")
	for cue in MorningRushScreenplay.CHOIR_SHOTS:
		var time := float(cue["time"]) + MorningRushScreenplay.MP3_LEAD + 1.0
		director.sync(time)
		game._render(time)
		var material := director._artwork.material as ShaderMaterial
		_expect(
			game._sequence._shot == cue["id"] and is_zero_approx(game._highway.modulate.a)
			and not game._sequence._order.visible
			and material != null and float(material.get_shader_parameter("progress")) > 0.0,
			"Animate %s with the highway faded during the choir" % cue["id"]
		)
	GamePrefs.reduced_motion = true
	director.sync(director.song_time)
	_expect(director._artwork.material == null, "Reduced motion holds the current choir artwork still")
	GamePrefs.reduced_motion = false
	var march := MorningRushScreenplay.FINAL_BATCH + MorningRushScreenplay.MP3_LEAD
	director.sync(march + RhythmGameController.HIGHWAY_FADE_SECONDS)
	game._render(director.song_time)
	_expect(
		game._sequence._shot == "r13" and director._artwork.material == null
		and is_equal_approx(game._highway.modulate.a, 1.0) and game._sequence._order.visible,
		"The choir montage releases when the march and highway return"
	)
	director.reset()
	director.sync(late)
	_expect(shot.visible and is_equal_approx(shot.progress, 0.78), "Reconstruct the push-in after a seek")
	GamePrefs.reduced_motion = true
	director.sync(late)
	_expect(shot._effect.get_shader_parameter("progress") == 0.0, "Reduced motion keeps the solo artwork still")
	var lamp: Transform3D = shop.props["orbit4"].transform
	var wide := shop.camera.transform
	director.sync(late + 1.0)
	_expect(shop.props["orbit4"].visible and lamp.is_equal_approx(shop.props["orbit4"].transform)
		and wide.is_equal_approx(shop.camera.transform), "Keep the floating lamp in the held solo")
	GamePrefs.reduced_motion = original_motion
	game.stop_gameplay()
	game.free()


func _check_market_work(game: RhythmGameController, director: CinematicDirector) -> void:
	var shop := director.shop
	var rush := director._action as CinematicDirector.Rush
	var door := rush.entrance.position
	var lead := MorningRushScreenplay.MP3_LEAD
	for time: float in [25.25, 27.25, 34.25, 111.5, 250.0, 254.0]:
		_check_camera_turn(game._sequence, shop.camera, time + lead)
	for reduced in [false, true]:
		GamePrefs.reduced_motion = reduced
		director.reset()
		director.show_shot("rt05", 0.0)
		director.dialogue(3.2, "Slenderman", 17, 3.2, 3.4)
		_expect(is_zero_approx(rush.entrance.door.rotation.y), "Reveal the queue through the closed door")
		for time in [0.0, 8.6, 26.0, 46.0, 96.8, 149.0]:
			if time > 0.0:
				director.sync(time)
			var waiting := 0
			for guest in rush.customers:
				if guest.visible:
					waiting += 1
					_expect(guest.position.x > door.x, "Market customers stay on the pavement at %.2f" % time)
			_expect(waiting >= 3, "Keep a line outside the bakery at %.2f" % time)
			if time == 26.0:
				var order := shop.props["order"]
				_expect(rush.entrance.door.rotation.y > 1.5 and order.visible
					and absf(order.position.x - door.x) < 0.47, "Take the first ticket at the open door")
		director.reset()
		var singles := {8.6: "slender", 12.94: "eli", 34.94: "ruth", 57.85: "tomas",
			64.42: "nora", 83.92: "ben", 148.44: "june"}
		for time: float in singles:
			director.sync(time)
			var worker := shop.actor(singles[time])
			var face := worker.head.to_global(Vector3(0, 0.2, 0.18))
			var screen := shop.camera.unproject_position(face)
			var height := screen.distance_to(shop.camera.unproject_position(face + Vector3.UP * 0.5))
			_expect(worker.visible and height > 115 and Rect2(265, 93, 826, 339).has_point(screen),
				"Frame %s above the notes during their close-up" % singles[time])
		director.sync(180.0)
		for guest in rush.customers:
			_expect(not guest.visible, "Clear the line for Eli's solo")
		director.sync(251.81)
		_expect(shop.actor("customer").visible and shop.actor("customer").position.x > door.x
			and shop.actor("ruth").position.x < door.x and absf(shop.props["parcel"].position.x - door.x) < 0.26,
			"Pass the last bag across the threshold")
		director.reset()
		var strike := game._chart.markers[25]
		director.sync(strike - 0.16)
		var eli := shop.actor("eli")
		var hand := eli.right.position.y
		var height := eli.chest.position.y
		var dough := shop.props["pupil"].scale.y
		director.sync(strike)
		if reduced:
			_expect(is_equal_approx(hand, eli.right.position.y) and is_equal_approx(height, eli.chest.position.y),
				"Hold the same work pose in Reduced Motion")
		else:
			_expect(hand > eli.right.position.y + 0.2 and height > eli.chest.position.y + 0.06
				and dough > shop.props["pupil"].scale.y + 0.25, "Land the hands, knees and dough on the chart beat")
	GamePrefs.reduced_motion = false
	director.reset()


func _check_bakery_stage(director: CinematicDirector, opening: Array, coda: Array) -> void:
	_expect(director._artwork.texture is ViewportTexture and director._viewport.get_camera_3d() == director.shop.camera,
		"Project a live bakery camera in the shot layer")
	for lines in [opening, coda]:
		for i in lines.size():
			var row: Array = lines[i]
			director.show_shot(row[0], 0.0)
			director.dialogue(1.05, row[2], i + 1, 0.78, 1.56)
			_expect(director.shop.camera.transform.is_finite() and director._action.shot == row[0]
				and ResourceLoader.exists(BakerySequence.ART % row[0]), "Frame the dialogue for " + row[0])
	director.reset()


func _check_chart_during_cutaway() -> void:
	var game := preload("res://scenes/gameplay/rhythm_game.tscn").instantiate() as RhythmGameController
	add_child(game)
	var authored := BeatmapLoader.new().load_file(game.chart_path, game.recording.audio.get_length())
	_expect(
		game._chart != null and authored != null and game._chart.times == authored.times
		and game._chart.ends == authored.ends and game._chart.lanes == authored.lanes,
		"Keep every authored note and sustain in the chart played by the gameplay scene"
	)
	var director := (game._sequence as BakerySequence)._director
	_check_bakery_stage(director, BakeryScreenplay.OPENING, BakeryScreenplay.CODA)
	for time: float in BakeryScreenplay.SHOTS:
		if time >= BakeryScreenplay.ACCIDENT_START:
			break
		game._sequence.sync(time)
		var id: String = BakeryScreenplay.SHOTS[time]
		_expect(director._shot == id and director._inset.visible == (id in BakeryScreenplay.MEMORIES),
			"Use a second camera only for memories in " + id)
		if director._inset.visible:
			_expect(director._bench.camera.current and director._bench.actors["eli"].visible, "Keep baking in " + id)
		if id == "s04":
			var hand := director.shop.actors["slender"].right.position
			game._sequence.sync(time + 0.29)
			_expect(not hand.is_equal_approx(director.shop.actors["slender"].right.position),
				"Move Slenderman's fingers toward the dough as the song advances")
	var cutaway_midpoint := (BakeryScreenplay.ACCIDENT_START + BakeryScreenplay.ACCIDENT_END) * 0.5
	game._sequence.sync(cutaway_midpoint)
	game._render(cutaway_midpoint)
	_expect(
		game._sequence._shot == "s19" and game._highway._renderer._slot_count > 0,
		"Project upcoming notes while the dropped-roll shot is on screen"
	)
	_check_first_day_acting(game._sequence)
	game.stop_gameplay()
	game.free()


func _check_first_day_acting(sequence: BakerySequence) -> void:
	var saved := GamePrefs.reduced_motion
	var shop := sequence._director.shop
	GamePrefs.reduced_motion = false
	sequence.reset()
	for at: float in BakeryScreenplay.SHOTS:
		if at in [10.0, 34.1, 43.7] or at >= 95.88:
			_check_camera_turn(sequence, shop.camera, at)
	for reduced in [false, true]:
		GamePrefs.reduced_motion = reduced
		sequence.reset()
		sequence.sync(96.58)
		var eli := shop.actor("eli")
		_expect(shop.actor("slender").right.position.y > 2.25 and eli._mouth.visible
			and eli._mouth.scale.y == 1.0, "Cue the first chorus with Eli reacting silently")
		var cue := shop.camera.transform
		sequence.sync(97.04)
		_expect(cue.is_equal_approx(shop.camera.transform) == reduced, "Hold the first chorus only in Reduced Motion")
		sequence.sync(144.75)
		var roll := shop.props["dropped"]
		var point := shop.camera.unproject_position(roll.global_position)
		_expect(roll.visible and point.y < 430 and point.x > 285 and point.x < 1200,
			"Keep the fallen roll above the lanes and outside the order panel")
		sequence.sync(147.3)
		_expect(not roll.visible and not shop.props["roll11"].visible, "Leave only eleven rolls after the accident")
		sequence.sync(173.2)
		var spare := shop.props["tea_roll"]
		_expect(spare.visible and spare.position.y > 1.2, "Offer the spare on its plate")
		sequence.sync(176.2)
		_expect(spare.visible and spare.position.y < 1.0 and shop.props["plate"].position.x < -0.7,
			"Leave the saucer empty when the spare fills the last slot")
	GamePrefs.reduced_motion = saved


func _check_windows_and_chords() -> void:
	var chart := Beatmap.new()
	chart.add_note(1.0, 1.0, 0)
	chart.add_note(1.0, 1.0, 1)
	chart.add_note(2.0, 2.0, 0)
	chart.add_note(3.0, 3.0, 2)
	var score := ScoreManager.new()
	var judge := _judge(chart, score)
	judge.press(0, 0.95)
	judge.press(0, 0.951)
	judge.press(1, 0.95)
	judge.release(0, 1.03)
	judge.release(1, 1.03)
	judge.press(0, 2.11)
	judge.release(0, 2.17)
	judge.advance(3.111)
	judge.press(2, 3.0)
	_expect(score.perfect == 2 and score.good == 1 and score.misses == 1, "Include exact timing windows, resolve chords, ignore repeat and expired hits")
	_expect(score.combo == 0 and score.highest_combo == 3 and score.score == 2700, "Misses reset combo and committed hits award points once")


func _check_controller_chord() -> void:
	var chart := Beatmap.new()
	for lane in Beatmap.LANE_COUNT:
		chart.add_note(1.0, 1.0, lane)
	for lane in Beatmap.LANE_COUNT:
		chart.add_note(2.0, 2.5, lane)

	var game := preload("res://scenes/gameplay/rhythm_game.tscn").instantiate() as RhythmGameController
	add_child(game)
	var original_clock := game._clock
	var transport := ClockTransport.new()
	game._clock = SongClock.new(transport)
	game._clock.start()
	game._judge.setup(chart)
	game._started = true

	var offset := GamePrefs.input_offset_ms * 0.001
	transport.recorded_position = 1.0 + offset
	_send_controller_chord(true)
	_expect(game._score.perfect == 4 and game._held_mask == 15, "Accept all four note buttons on the same beat and controller")
	_send_controller_chord(false)
	_expect(game._held_mask == 0, "Release all four rhythm lanes")

	transport.recorded_position = 2.0 + offset
	_send_controller_chord(true)
	_expect(game._judge.states.count(InputJudge.NoteState.HOLDING) == 4, "Start four simultaneous controller sustains")
	transport.recorded_position = 2.5 + offset
	_send_controller_chord(false)
	_expect(game._score.perfect == 8 and game._held_mask == 0, "Score all four sustains and clear the held buttons")

	game._clock = original_clock
	game.stop_gameplay()
	game.free()
	transport.free()


func _send_controller_chord(pressed: bool) -> void:
	for button in ControllerInput.LANE_BUTTONS:
		var event := ControllerInput.button_event(button, 2)
		event.pressed = pressed
		get_viewport().push_input(event)


func _check_pointer_chord() -> void:
	var chart := Beatmap.new()
	for lane in Beatmap.LANE_COUNT:
		chart.add_note(1.0, 1.5, lane)

	var game := preload("res://scenes/gameplay/rhythm_game.tscn").instantiate() as RhythmGameController
	game.practice = true
	add_child(game)
	var original_clock := game._clock
	var transport := ClockTransport.new()
	game._clock = SongClock.new(transport)
	game._chart = chart
	game._judge.setup(chart)
	game._highway.setup(chart, game._judge)
	game.reveal_finished()

	var offset := GamePrefs.input_offset_ms * 0.001
	transport.recorded_position = 1.0 + offset
	var outside := Vector2(60, 620)
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.position = outside
	mouse.pressed = true
	get_viewport().push_input(mouse, true)
	mouse.position = NoteRenderer.project(NoteRenderer.lane_x(0), 0.0)
	mouse.device = InputEvent.DEVICE_ID_EMULATION
	get_viewport().push_input(mouse, true)
	_expect(game._held_mask == 0, "Ignore clicks outside the bands and emulated mouse presses")
	mouse.device = InputEvent.DEVICE_ID_MOUSE
	get_viewport().push_input(mouse, true)

	var touches: Array[InputEventScreenTouch] = []
	for lane in range(1, Beatmap.LANE_COUNT):
		var touch := InputEventScreenTouch.new()
		touch.index = lane - 1
		touch.position = NoteRenderer.project(NoteRenderer.lane_x(lane), 0.9)
		touch.pressed = true
		get_viewport().push_input(touch, true)
		touches.append(touch)
	_expect(game._judge.states.count(InputJudge.NoteState.HOLDING) == 4, "Start a hold in each band with a click and three touches")

	transport.recorded_position = 1.5 + offset
	mouse.position = outside
	mouse.pressed = false
	get_viewport().push_input(mouse, true)
	for touch in touches:
		touch.position = outside
		touch.pressed = false
		get_viewport().push_input(touch, true)
	_expect(game._score.perfect == 4 and game._held_mask == 0, "Release each pointer's original lane outside the bands and score once")

	game._clock = original_clock
	game.stop_gameplay()
	game.free()
	transport.free()


func _check_practice_lesson() -> void:
	var game := preload("res://scenes/gameplay/rhythm_game.tscn").instantiate() as RhythmGameController
	game.practice = true
	game.teach_practice = true
	add_child(game)
	game.reveal_finished()
	var lesson := game._lesson
	_expect(lesson._voice.playing and not game._started, "Start Practice with Ruth's instruction before the song")
	lesson._finish_instruction()
	for lane in Beatmap.LANE_COUNT:
		lesson._finish_instruction()
		_expect(lesson._lane == lane and lesson._highway._guide_lane == lane, "Show each upcoming cue in its own highlighted lane")
		if lane == 0:
			_press_practice_lane(lane, true)
			_press_practice_lane(lane, false)
			_expect(lesson._early and lesson._phase == PracticeLesson.Phase.APPROACH, "Wait for a note to arrive before accepting a tap")
			game.pause_gameplay()
			lesson._process(2.0)
			_expect(is_zero_approx(lesson._time), "Freeze the lesson clock in Pause")
			game.resume_gameplay()
		lesson._process(PracticeLesson.HIT_TIME + 1.0)
		_press_practice_lane((lane + 1) % Beatmap.LANE_COUNT, true)
		_press_practice_lane((lane + 1) % Beatmap.LANE_COUNT, false)
		_expect(lesson._phase == PracticeLesson.Phase.APPROACH, "Keep the cue at the hit line after a wrong-lane press")
		_press_practice_lane(lane, true)
		_press_practice_lane(lane, false)
		_expect(lesson._phase == PracticeLesson.Phase.FEEDBACK and not lesson._retry, "Accept a correct controller tap")
		lesson._on_wait_finished()

	lesson._finish_instruction()
	lesson._process(PracticeLesson.HIT_TIME)
	_press_practice_lane(2, true)
	_press_practice_lane(2, false)
	_expect(lesson._retry, "Repeat a practice hold when released too soon")
	lesson._on_wait_finished()
	lesson._process(PracticeLesson.HIT_TIME)
	_press_practice_lane(2, true)
	lesson._process(2.0)
	_press_practice_lane(2, false)
	_expect(lesson._phase == PracticeLesson.Phase.FEEDBACK and not lesson._retry, "Complete a practice hold when its tail clears")
	lesson._on_wait_finished()

	lesson._finish_instruction()
	for lane in [3, 1, 0, 2]:
		lesson._process(PracticeLesson.HIT_TIME)
		_press_practice_lane(lane, true)
		_press_practice_lane(lane, false)
		lesson._on_wait_finished()
	lesson._finish_instruction()
	_expect(lesson._phase == PracticeLesson.Phase.COMPLETE and not game._started, "Finish the lesson before offering the song")
	lesson._play_song.pressed.emit()
	_expect(game._started and not lesson.visible, "Play the Normal practice song from the completed lesson")
	game.stop_gameplay()
	game.free()


func _press_practice_lane(lane: int, pressed: bool) -> void:
	var event := ControllerInput.button_event(ControllerInput.LANE_BUTTONS[lane], 2)
	event.pressed = pressed
	get_viewport().push_input(event)


func _check_sustains() -> void:
	var chart := Beatmap.new()
	chart.add_note(1.0, 1.7, 0)
	chart.add_note(2.0, 2.7, 0)
	chart.add_note(3.0, 4.0, 1)
	chart.add_note(5.0, 6.0, 1)
	var score := ScoreManager.new()
	var judge := _judge(chart, score)
	judge.press(0, 1.04)
	_expect(score.judged_notes() == 0, "A hold head does not award its completion points")
	judge.release(0, 1.651)
	judge.press(0, 2.06)
	judge.release(0, 2.4)
	judge.press(1, 3.03)
	judge.restore_held(3.4, 0)
	judge.press(1, 3.52)
	judge.advance(4.0)
	judge.release(1, 4.1)
	judge.press(1, 5.06)
	judge.advance(6.0)
	judge.release(1, 6.02)
	judge.finish(6.5)
	_expect(score.perfect == 2 and score.good == 1 and score.misses == 1, "Track hold timing, early release, regrip, and tail completion")


func _check_combo_and_zero_input() -> void:
	var chart := Beatmap.new()
	for index in 11:
		chart.add_note(index + 1.0, index + 1.0, index % Beatmap.LANE_COUNT)
	var score := ScoreManager.new()
	var judge := _judge(chart, score)
	for index in 10:
		judge.press(index % Beatmap.LANE_COUNT, index + 1.0)
		judge.release(index % Beatmap.LANE_COUNT, index + 1.05)
	_expect(score.combo == 10 and score.multiplier() == 2 and score.score == 11000, "Apply the multiplier at the ten-note combo")
	judge.finish(12.0)
	_expect(score.combo == 0 and score.highest_combo == 10, "Preserve highest combo when the last note is missed")

	score.reset()
	judge.setup(chart)
	judge.finish(12.0)
	_expect(score.misses == 11 and score.score == 0 and is_zero_approx(score.accuracy()), "Finish and report a zero-input playthrough")
	score.reset()
	judge.setup(chart, 10.0)
	judge.press(9 % Beatmap.LANE_COUNT, 10.0)
	judge.finish(12.0)
	_expect(score.perfect == 1 and score.misses == 1, "Score only the notes at or after a seek")


func _check_clock_and_cinematics() -> void:
	var transport := ClockTransport.new()
	var clock := SongClock.new(transport)
	clock.start()
	transport.recorded_position = 50.5
	_expect(is_equal_approx(clock.sample(), 50.5), "Read absolute audible playback time")
	clock.pause()
	transport.recorded_position = 95.0
	_expect(is_equal_approx(clock.sample(), 50.5), "Freeze song position while paused")
	clock.resume()
	_expect(is_equal_approx(clock.sample(), 95.0), "Resume from the transport without accumulating frame deltas")
	transport.recorded_position = 94.999
	_expect(is_equal_approx(clock.sample(), 95.0), "Reject small clock regressions")
	clock.seek(31.25)
	_expect(is_equal_approx(clock.sample(), 31.25), "Accept a deliberate backward seek")
	clock.pause()
	clock.seek(41.25)
	_expect(is_equal_approx(clock.sample(), 41.25), "Replace the held position when seeking during pause")
	clock.start()
	_expect(is_zero_approx(clock.sample()), "Reset the clock on restart")
	transport.free()

	var director := CinematicDirector.new()
	var first := CinematicCue.new()
	first.seconds = 1.0
	first.action = &"first"
	var second := CinematicCue.new()
	second.seconds = 91.0
	second.action = &"second"
	director.cues = [second, first]
	director.stage(null)
	var emitted: Array[StringName] = []
	director.cue_reached.connect(func(cue: CinematicCue) -> void: emitted.append(cue.action))
	director.sync(15.0)
	director.sync(15.0)
	director.sync(92.0)
	director.reset()
	director.sync(1.0)
	_expect(emitted == [&"first", &"second", &"first"], "Dispatch cinematic cues once in song order after each restart")
	director.free()


func _check_adaptive_music() -> void:
	_check_opening_forgiveness()
	var settings := AdaptiveMusicSettings.new()
	settings.opening_forgiveness_seconds = 0.0
	var music := AdaptiveMusic.new(settings)
	var miss := ScoreManager.Judgment.MISS
	var good := ScoreManager.Judgment.GOOD
	var perfect := ScoreManager.Judgment.PERFECT
	_expect(music.stage == AdaptiveMusic.Stage.PERFECT and music.mix == Vector4(1, 1, 0, 0), "Start in the clean full mix")
	_record_music(music, miss, 0.8, settings.misses_before_deterioration - 1)
	music.advance(0.9)
	_expect(music.stage == AdaptiveMusic.Stage.PERFECT and music.mix == Vector4(1, 1, 0, 0), "Hold the clean mix during the opening grace period")
	music.record(perfect, 0.92)
	music.record(miss, 0.95)
	_expect(music.stage == AdaptiveMusic.Stage.PERFECT, "A hit can offset a miss during the grace period")
	music.record(miss, 1.0)
	music.advance(1.2)
	_expect(music.stage == AdaptiveMusic.Stage.REDUCED_VOCALS and music.mix.x < 1.0 and music.mix.x > settings.reduced_vocal_volume, "Start the vocal fade when misses exhaust the grace period")
	_expect(is_equal_approx(music.mix.y, 1.0) and is_zero_approx(music.mix.z), "The first fade changes vocal gain only")
	_record_music(music, miss, 1.3, settings.misses_per_stage)
	_expect(music.stage == AdaptiveMusic.Stage.REDUCED_VOCALS, "Cooldown holds closely spaced misses for the next transition")
	music.advance(2.0)
	_expect(music.stage == AdaptiveMusic.Stage.VOCAL_DETERIORATION, "A run of misses adds vocal distortion after the first fade")
	_record_music(music, miss, 3.0, settings.misses_per_stage)
	music.advance(3.6)
	_expect(music.stage == AdaptiveMusic.Stage.MUSICAL_DETERIORATION and music.mix.w > 0.0 and music.mix.y == 1.0, "The next run distorts the accompaniment at normal volume")
	_record_music(music, miss, 4.0, settings.misses_per_stage)
	music.advance(4.2)
	_expect(music.stage == AdaptiveMusic.Stage.COLLAPSE and music.mix.y > 0.0 and music.mix.y < 1.0, "Collapse fades the accompaniment")
	music.advance(30.0)
	_expect(music.mix.y == 0.0 and music.mix.x > 0.0 and music.mix.z > 0.0, "The vocal remains audible and distorted through a rest in collapse")

	_record_music(music, good, 30.0, 5)
	_expect(music.stage == AdaptiveMusic.Stage.COLLAPSE, "Good judgments recover more slowly than Perfect judgments")
	music.record(good, 30.2)
	music.advance(31.5)
	_expect(music.stage == AdaptiveMusic.Stage.VOCAL_CLARITY and music.mix.y == 0.0 and music.mix.z == 0.0 and music.mix.w == 0.0, "Clear the vocal before returning the accompaniment")
	_record_music(music, perfect, 32.0, 3)
	music.advance(33.0)
	_expect(music.stage == AdaptiveMusic.Stage.INSTRUMENTAL_RETURN and is_equal_approx(music.mix.y, settings.reduced_instrumental_volume) and music.mix.w == 0.0, "Bring the accompaniment back clean at a reduced gain")
	_record_music(music, perfect, 34.0, 3)
	music.advance(34.5)
	_expect(music.stage == AdaptiveMusic.Stage.FULL_RESTORATION and music.mix.z == 0.0 and music.mix.w == 0.0, "Restore both gains through a clean fade")
	_record_music(music, miss, 34.75, settings.misses_per_stage)
	_record_music(music, miss, 35.0, settings.misses_before_deterioration - 1)
	_expect(music.stage == AdaptiveMusic.Stage.PERFECT and music.mix == Vector4(1, 1, 0, 0), "Successful play can fully restore the original mix")
	music.record(miss, 35.1)
	_expect(music.stage == AdaptiveMusic.Stage.REDUCED_VOCALS, "Restoring the clean mix gives a fresh grace period")


func _check_opening_forgiveness() -> void:
	var settings := AdaptiveMusicSettings.new()
	var music := AdaptiveMusic.new(settings)
	var miss := ScoreManager.Judgment.MISS
	for example: Vector2 in [Vector2(5.0, 8), Vector2(40.0, 8), Vector2(44.0, 6), Vector2(48.0, 4)]:
		music.reset()
		_record_music(music, miss, 0.0, settings.misses_before_deterioration)
		_record_music(music, miss, example.x, int(example.y) - 1)
		_expect(music.stage == AdaptiveMusic.Stage.REDUCED_VOCALS, "Stay below the miss threshold at %.0f song seconds" % example.x)
		music.record(miss, example.x)
		_expect(music.stage == AdaptiveMusic.Stage.VOCAL_DETERIORATION, "Advance after %.0f misses at %.0f song seconds" % [example.y, example.x])


func _check_intermediate_recovery() -> void:
	var settings := AdaptiveMusicSettings.new()
	settings.opening_forgiveness_seconds = 0.0
	var music := AdaptiveMusic.new(settings)
	var perfect := ScoreManager.Judgment.PERFECT
	var miss := ScoreManager.Judgment.MISS
	music.simulate(AdaptiveMusic.Stage.MUSICAL_DETERIORATION, 1.0)
	_record_music(music, perfect, 2.0, 12)
	_expect(music.stage == AdaptiveMusic.Stage.MUSICAL_DETERIORATION, "Manual previews hold over note judgments")
	music.use_judgments()
	_record_music(music, perfect, 2.0, 3)
	music.advance(2.35)
	_expect(music.stage == AdaptiveMusic.Stage.VOCAL_CLARITY and music.mix.w > 0.0 and music.mix.z < settings.vocal_distortion, "Begin by cleaning the voice while the accompaniment keeps its texture")
	music.advance(2.65)
	_expect(music.mix.z == 0.0 and music.mix.w < settings.instrumental_distortion and music.mix.y == 1.0, "Clear the accompaniment after the voice and hold its gain")
	_record_music(music, perfect, 3.2, 3)
	_expect(music.stage == AdaptiveMusic.Stage.FULL_RESTORATION, "Skip the instrumental return when it is already at full gain")
	music.advance(3.5)
	var before_seek := music.mix
	music.shift_time(15.0)
	music.advance(18.5)
	_expect(music.mix.is_equal_approx(before_seek), "Keep an in-progress fade at the same point during a seek")

	music.reset()
	_record_music(music, miss, 1.0, settings.misses_before_deterioration)
	_record_music(music, miss, 2.0, 2)
	music.record(perfect, 2.1)
	music.record(miss, 2.2)
	_expect(music.stage == AdaptiveMusic.Stage.REDUCED_VOCALS, "A hit offsets one recent miss")
	_record_music(music, perfect, 3.0, 5)
	_expect(music.stage == AdaptiveMusic.Stage.FULL_RESTORATION and music.mix.z == 0.0, "Recover from reduced vocals directly through a clean volume fade")

	music.reset()
	_record_music(music, miss, 0.0, settings.misses_before_deterioration)
	for index in settings.misses_per_stage * 2:
		music.record(ScoreManager.Judgment.GOOD, 1.0 + index)
		music.record(miss, 1.1 + index)
	_expect(music.stage == AdaptiveMusic.Stage.VOCAL_DETERIORATION, "An alternating run of Good judgments and misses trends downward")


func _check_stem_transport() -> void:
	var recording := preload("res://resources/audio/bakery_shift.tres")
	var transport := preload("res://scenes/components/song_transport.tscn").instantiate() as SongTransport
	add_child(transport)
	transport.set_recording(recording)
	_expect(transport.uses_stems() and absf(transport.duration() - recording.audio.get_length()) < 0.025, "Load the aligned two-stem recording")
	transport.set_stem_mix(Vector4(0.46, 0.0, 0.56, 0.67))
	transport.start()
	await get_tree().create_timer(0.15).timeout
	var positions := transport.stem_positions()
	_expect(positions.x > 0.0 and is_equal_approx(positions.x, positions.y), "The silent accompaniment advances with the vocal")
	_expect(transport.get_node("Instrumental").volume_linear == 0.0, "Collapse sets instrumental gain to zero")
	transport.pause()
	var held := transport.position()
	await get_tree().create_timer(0.12).timeout
	_expect(held == transport.position() and held > 0.0, "Pause freezes the shared transport position")
	transport.seek(60.0)
	_expect(transport.stem_positions() == Vector2(60.0, 60.0), "Seek both paused streams")
	transport.resume()
	await get_tree().create_timer(0.15).timeout
	positions = transport.stem_positions()
	_expect(positions.x > 60.0 and is_equal_approx(positions.x, positions.y), "Resume both streams from the seek position")
	transport.seek(30.0)
	await get_tree().create_timer(0.15).timeout
	positions = transport.stem_positions()
	_expect(positions.x > 30.0 and positions.x < 31.0 and is_equal_approx(positions.x, positions.y), "Seek backward during synchronized playback")
	transport.start()
	await get_tree().create_timer(0.12).timeout
	positions = transport.stem_positions()
	_expect(positions.x > 0.0 and positions.x < 1.0 and is_equal_approx(positions.x, positions.y), "Restart the stems together from the beginning")
	var fallback := recording.duplicate() as ShiftRecording
	fallback.instrumental = null
	transport.set_recording(fallback)
	_expect(transport.available() and not transport.uses_stems() and transport.duration() == fallback.audio.get_length(), "Fall back to the full recording if either stem is missing")
	transport.queue_free()
	# Godot processes the playback fade and releases its references on the mixer thread.
	await get_tree().create_timer(0.1).timeout


func _record_music(music: AdaptiveMusic, judgment: ScoreManager.Judgment, time: float, count: int) -> void:
	for _index in count:
		music.record(judgment, time)


func _judge(chart: Beatmap, score: ScoreManager) -> InputJudge:
	var judge := InputJudge.new()
	judge.setup(chart)
	judge.settled.connect(func(_note: int, rating: ScoreManager.Judgment) -> void: score.record(rating))
	return judge


func _expect(ok: bool, message: String) -> void:
	if not ok:
		_failures += 1
		push_error(message)
