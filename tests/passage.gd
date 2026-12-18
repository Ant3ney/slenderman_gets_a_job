extends RefCounted

const Passage := preload("res://scenes/gameplay/weight_of_a_name.tscn")
const Sequence := preload("res://scripts/gameplay/passage/performance.gd")
const Dialogue := preload("res://scripts/gameplay/passage/dialogue.gd")
const Sheet := preload("res://scripts/gameplay/passage/cue_sheet.gd")
const Stage := preload("res://scripts/gameplay/passage/staging.gd")
const LYRICS_SHA256 := "8d1b9e7251af3d3d74688c2a8706a523dfa731aac7e00c3b005f3ba459cc31ca"


static func check(host: Node, expect: Callable) -> void:
	var game := Passage.instantiate() as RhythmGameController
	host.add_child(game)
	var scene := game._sequence as Sequence
	var duration := game._clock.duration()
	expect.call(absf(duration - 306.4) < 0.06 and not game._transport.uses_stems(),
		"Play the uncut master for The Weight of a Name")
	var lines := PackedStringArray()
	var previous := 0.0
	for row: Array in Sheet.LYRICS:
		expect.call(previous <= row[0] and row[0] < row[1] and row[1] <= duration,
			"Separate the lyric cues for " + row[2])
		expect.call(Sheet.lyric(row[0]) == row[2], "Caption " + row[2])
		lines.append(row[2])
		previous = row[1]
	expect.call("\n".join(lines).sha256_text() == LYRICS_SHA256, "Preserve all 55 lines in order")
	expect.call(Sheet.lyric(12).is_empty() and Sheet.lyric(302).is_empty(),
		"Leave wordless music and the closing silence uncaptioned")
	expect.call(Sheet.lyric(96).ends_with("home") and Sheet.lyric(118).ends_with("mind")
		and Sheet.lyric(298).ends_with("may"), "Keep captions through the sustained notes")

	_check_charts(duration, expect)
	game.reveal_finished()
	expect.call(not game._highway.visible and not game._hud.visible, "Keep the conversation unscored")
	scene._advance()
	scene._advance()
	expect.call(scene._voice.playing and not game._transport.is_playing(), "Speak before the aria")
	game.pause_gameplay()
	scene._advance()
	expect.call(scene._voice.stream_paused and scene._cue == 0, "Hold the opening at Eli's question")
	game.resume_gameplay()
	_walk_dialogue(scene, 0, Dialogue.FIRST_CODA, expect)
	expect.call(scene._cue == Dialogue.RISE and not game._transport.is_playing(), "Rise before the pickup")
	scene._advance()
	expect.call(game._transport.is_playing() and not scene._controls.visible and not scene._voice.playing
		and not scene._room.playing and not scene._effect.playing, "Stop speech, bakery sounds and dialogue controls for the song")
	expect.call(game._highway.visible and game._hud.visible and game._chart != null
		and not game.allow_collapse, "Score the whole aria without cutting the music short")
	var first := game._chart.times[0]
	game._judge.press(game._chart.lanes[0], first)
	game._judge.release(game._chart.lanes[0], first)
	expect.call(game._score.perfect == 1 and game._score.score == 1000, "Play the first note")
	var motion := GamePrefs.reduced_motion
	for reduced in [true, false]:
		GamePrefs.reduced_motion = reduced
		for i in scene._stage.Song.STILL.size():
			var seconds: float = scene._stage.Song.STILL[i]
			expect.call(Sheet.section(seconds) == i, "Reach AR%02d" % i)
			scene._stage.aria(seconds)
			expect.call(scene._stage.eli._mouth.scale.y == 1, "Eli stays silent in AR%02d" % i)
	_check_flashbacks(scene._stage, expect)
	GamePrefs.reduced_motion = motion
	game._clock.seek(253)
	game._process(0.01)
	expect.call(scene._words.visible and scene._lyric.text == Sheet.LYRICS[48][2], "Show the vow")
	scene._cc.button_pressed = false
	game._process(0.01)
	expect.call(not scene._words.visible, "Hide the aria lyrics on request")
	game.pause_gameplay()
	var held := game._clock.sample()
	game._process(1)
	expect.call(not game._transport.is_playing() and game._clock.sample() == held, "Hold the aria on pause")
	game.resume_gameplay()
	game._clock.seek(303)
	game._process(0.01)
	expect.call(game._rhythm_visible, "Keep the final hold visible")
	game._clock.seek(duration - 0.8)
	game._process(0.01)
	expect.call(scene._phase == scene.Phase.ARIA and not scene._voice.playing, "Wait through the musical tail")
	game._clock.seek(duration)
	expect.call(game.result.perfect == 1 and game.result.judged_notes() == game._chart.size()
		and not game._highway.visible and not game._hud.visible, "Keep the score through the coda")
	expect.call(scene._cue == Dialogue.SILENCE and not scene._voice.playing, "Hold a breath before the coda")
	scene._advance()
	_walk_dialogue(scene, Dialogue.FIRST_CODA, Dialogue.LINES.size(), expect)
	scene._stage.dialogue(Dialogue.EXIT, 1, 7.3, false)
	expect.call(not scene._stage.singer.visible and not scene._stage.eli.visible
		and is_zero_approx(scene._stage.alley.door.rotation.y), "Hold the empty bench after the door closes")
	var destinations: Array[StringName] = []
	game.requested.connect(func(to: StringName) -> void: destinations.append(to))
	scene._advance()
	expect.call(destinations == [&"results"], "Show Results after the closing scene")
	game.restart_gameplay()
	expect.call(scene._cue == Dialogue.TRAY and not game._transport.is_playing()
		and game._score.judged_notes() == 0, "Restart at the tray with a fresh score")
	scene._advance()
	scene._advance()
	scene._cc.button_pressed = true
	scene._skip.pressed.emit()
	game._clock.seek(60)
	game._process(0.01)
	expect.call(game._transport.is_playing() and not scene._voice.playing, "Skip directly into the aria")
	expect.call(scene._speaker.text.is_empty() and scene._line.text.is_empty()
		and not scene._lyric.text.is_empty(), "Drop the interrupted dialogue when lyrics appear")
	game.stop_gameplay()
	expect.call(not game._transport.is_playing() and not scene._room.playing, "Stop when leaving the shift")
	game.free()


static func _check_flashbacks(stage: Stage, expect: Callable) -> void:
	var forest := stage.forest
	var camera := stage._camera
	GamePrefs.reduced_motion = false
	stage.aria(29)
	expect.call(stage.alley.visible and not forest.visible and not stage.lens.visible,
		"Leave the quiet opening clear of flashbacks and flare")
	stage.aria(46)
	var before := camera.transform
	stage.aria(49.6)
	expect.call(forest.operator.is_visible_in_tree() and stage.lens._finder.visible
		and not stage.alley.visible and camera.position.distance_to(before.origin) > 3,
		"Run up to the first page through the viewfinder")
	var held := forest.pages[0].transform
	expect.call(held.origin.distance_to(forest.PINS[0]) > 0.28, "Lift a page off the tree")
	stage.aria(70.8)
	for i in 2:
		var pin := forest.pages[2 - i].transform * Vector3(0, 0.17, 0.014)
		var tip := forest.past.transform * forest.arms._knots[6 + i * forest.arms.KNOTS]
		expect.call(pin.distance_to(tip) < 0.001, "Keep the posting arm on the paper")
	stage.aria(73.8)
	for i in [1, 2]:
		expect.call(forest.pages[i].position.is_equal_approx(forest.PINS[i]), "Replace each sheet")
	stage.aria(186.3)
	expect.call(forest._fires[3].is_visible_in_tree(), "Flames reach the lookout")
	stage.aria(49.6)
	expect.call(held.is_equal_approx(forest.pages[0].transform) and not forest._fires[3].visible,
		"Restore the same grip without fire when seeking backward")
	stage.aria(251.5)
	expect.call(stage.vow.arms.is_visible_in_tree() and not forest.visible and camera.environment == null,
		"Unfurl the arms in the alley")
	stage.aria(259.95)
	expect.call(stage.vow._fire.visible and stage.vow._loaves[0].visible
		and not stage.vow._pages[0].visible, "Give bread in place of the pages")
	stage.aria(265.3)
	expect.call(stage.vow._dawn.visible and stage.alley.bakery.rotation.z > 1,
		"Open the alley at dawn")
	stage.aria(270.8)
	expect.call(not stage.vow.arms.visible, "Retract the arms before the coda")
	stage.aria(281.0)
	expect.call(not stage.lens.visible and not stage.vow.visible
		and is_zero_approx(stage.alley.bakery.rotation.z)
		and is_equal_approx(stage.alley.env.ambient_light_energy, 0.5), "Restore the ordinary night")
	GamePrefs.reduced_motion = true
	for pair in [[34.1, 40.1], [233, 238], [263.2, 268.9]]:
		stage.aria(pair[0])
		var still := camera.transform
		var light := stage.alley.key.light_energy
		stage.aria(pair[1])
		expect.call(still == camera.transform and light == stage.alley.key.light_energy,
			"Hold the camera and lights within each reduced-motion shot")


static func _walk_dialogue(scene: Sequence, first: int, end: int, expect: Callable) -> void:
	for i in range(first, end):
		if scene._cue < 0:
			scene._advance()
		expect.call(scene._cue == i and scene._line.text == Dialogue.LINES[i][1]
			and scene._voice.playing, "Voice and caption dialogue line %d" % i)
		scene._advance()


static func _check_charts(duration: float, expect: Callable) -> void:
	var previous := 0
	for level in RhythmDifficulty.LEVELS:
		var label := "The Weight of a Name on " + RhythmDifficulty.TITLES[level]
		var loader := BeatmapLoader.new()
		var chart := loader.load_file(RhythmDifficulty.WEIGHT_OF_A_NAME_CHARTS[level], duration)
		expect.call(chart != null, label + " loads. " + loader.error)
		if chart == null:
			continue
		expect.call(chart.size() > previous, label + " increases the note count")
		previous = chart.size()
		expect.call(is_equal_approx(chart.times[0], 3.425) and chart.times[-1] >= 302.84
			and chart.markers.size() > 300, label + " covers the pickup through the last chord")
		var simple := level <= RhythmDifficulty.Level.EASY
		var events: Array[Array] = []
		var chord := false
		var overlap := false
		var last_end := [-1.0, -1.0, -1.0, -1.0]
		for i in chart.size():
			var lane := chart.lanes[i]
			var head := chart.times[i]
			var tail := chart.ends[i]
			expect.call(head - last_end[lane] >= 0.28, label + " allows time to release")
			chord = chord or (i > 0 and head == chart.times[i - 1])
			overlap = overlap or (tail > head and head < last_end.max())
			last_end[lane] = tail
			events.append([head, lane, true])
			events.append([tail, lane, false])
		for lane in Beatmap.LANE_COUNT:
			var used := level != RhythmDifficulty.Level.SUPER_EASY or lane in [1, 2]
			expect.call((last_end[lane] > 0) == used, label + " uses the intended lanes")
		expect.call(chord != simple and (chart.longest_hold > 0) != simple, label + " matches tap and hold rules")
		expect.call(overlap == (level == RhythmDifficulty.Level.SUPER_HARD), label + " matches overlapping holds")

		events.sort_custom(func(a: Array, b: Array) -> bool:
			return a[2] and not b[2] if a[0] == b[0] else a[0] < b[0]
		)
		var score := ScoreManager.new()
		var judge := InputJudge.new()
		judge.configure_timing(1, simple)
		judge.settled.connect(func(_note: int, rating: ScoreManager.Judgment) -> void: score.record(rating))
		judge.setup(chart)
		for event in events:
			var at := ceilf(event[0] * 60.0) / 60.0
			if event[2]:
				judge.press(event[1], at)
			else:
				judge.release(event[1], at)
		judge.finish(duration)
		expect.call(score.perfect == chart.size() and score.highest_combo == chart.size(), label + " is playable at 60 Hz")
		score.reset()
		judge.setup(chart)
		judge.finish(duration)
		expect.call(score.misses == chart.size(), label + " counts all misses with no input")
