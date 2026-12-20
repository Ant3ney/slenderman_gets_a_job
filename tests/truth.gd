extends Node

const Scene := preload("res://scenes/gameplay/truth.tscn")
const Sequence := preload("res://scripts/gameplay/truth/performance.gd")
const Score := preload("res://scripts/gameplay/truth/score.gd")
const Dialogue := preload("res://scripts/gameplay/truth/dialogue.gd")
const Timeline := preload("res://scripts/gameplay/truth/timeline.gd")
const Camera := preload("res://scripts/gameplay/truth/camera.gd")
const Pressure := preload("res://scripts/gameplay/truth/pressure.gd")
const Watchers := preload("res://scripts/gameplay/truth/watchers.gd")
const Router := preload("res://scripts/core/game.gd")
const MASTER := "c9c7903e5e2ab5df7c1fab6982567e5344600da80a5cf77cbdde350cf6c8bab1"
const STINGER := "709fe530ac7f91e6e6fb51fc274cbe30215646159f2bbc06fd14035c9001d137"

var _failed := 0
var _destination := &""
var _previous_counts := PackedInt32Array()


func _ready() -> void:
	_expect(FileAccess.get_sha256("res://assets/audio/music/truth.mp3") == MASTER, "Uncut recording")
	_expect(FileAccess.get_sha256("res://assets/audio/music/truth_entrance.mp3") == STINGER, "Entrance")
	_expect(Router.NEXT_SHIFT.get(&"courtroom") == &"truth", "Follow the trial")
	_expect(Router.SCREENS.get(&"truth") == Scene, "Direct selection")
	_expect(Score.IDS.size() == 40 and Score.TIMES.size() == 40, "Forty solo phrases")
	_expect(RhythmDifficulty.TRUTH_CHARTS.size() == 3, "Three difficulty settings")
	for i in range(1, Camera.SONG_SHOTS.size()):
		_expect(Camera.SONG_SHOTS[i][0] > Camera.SONG_SHOTS[i - 1][0]
			and Camera.SONG_SHOTS[i][1] != Camera.SONG_SHOTS[i - 1][1], "One continuous take per angle")
	_expect(Timeline.FRONTS.size() == 15, "Fifteen distinct waves")
	for i in range(1, Timeline.FRONTS.size()):
		_expect(Timeline.FRONTS[i].x - Timeline.FRONTS[i - 1].x > 5.0, "Room for each front to travel")
	for i in range(Pressure.CAPACITY, Timeline.FRONTS.size()):
		var older: Vector2 = Timeline.FRONTS[i - Pressure.CAPACITY]
		var extent := Pressure.MAJOR_MAX_AGE if older.y >= Pressure.MAJOR_STRENGTH else Pressure.MAX_AGE
		_expect(Timeline.FRONTS[i].x - older.x > extent,
			"The wave pool holds every overlapping wake")
	_previous_counts.resize(10)
	_staging()
	_play_charts()
	_practice()
	await get_tree().create_timer(0.5).timeout
	print("I Choose the Truth: %d failure(s)." % _failed)
	get_tree().quit(int(_failed > 0))


func _expect(ok: bool, label: String) -> void:
	if not ok:
		_failed += 1
		push_error(label)


func _game(level: RhythmDifficulty.Level, section := -1, speed := 1.0) -> RhythmGameController:
	var game := Scene.instantiate() as RhythmGameController
	game.chart_path = RhythmDifficulty.TRUTH_CHARTS[level]
	game.practice = section >= 0
	game.practice_movement = maxi(0, section)
	game.playback_rate = speed
	_destination = &""
	game.requested.connect(func(dest: StringName) -> void: _destination = dest)
	add_child(game)
	game.reveal_finished()
	return game


func _staging() -> void:
	var motion := GamePrefs.reduced_motion
	var effects := GamePrefs.reduced_effects
	for reduced in [false, true]:
		GamePrefs.reduced_motion = reduced
		GamePrefs.reduced_effects = reduced
		var game := _game(RhythmDifficulty.Level.NORMAL)
		var seq := game._sequence as Sequence
		var stage := seq._stage
		var man := stage.cast.accuser
		var cuts: Array[String] = []
		for t in [0.0, 3.0, 5.55, 7.36, 8.94, 10.63, 11.5, 15.0, 19.0, Dialogue.WALK_START - 0.01]:
			stage.dialogue(false, 0, t)
			_expect(not man.visible, "No silhouette before the approach")
			if cuts.is_empty() or cuts[-1] != stage.lens.shot:
				cuts.append(stage.lens.shot)
		_expect(cuts == ["point", "bow", "listen", "officer", "bench", "doors", "threshold"],
			"One shot per reaction, then stay on the doorway")
		_check_doorway(seq, reduced)
		stage.dialogue(false, 12, 1.6)
		_expect(man.is_visible_in_tree() and man._limbs[0].palm.position.y > 1.4, "Raised oath hand")
		seq._skip_scene()
		game._clock.pause()
		for i in Score.TIMES.size():
			seq.sync((Score.TIMES[i] + Score.ENDS[i]) * 0.5)
			_expect(stage.cue.line == i and seq._lyric.text == Score.LYRICS[i]
				and seq._lyric.is_visible_in_tree(), Score.IDS[i] + " caption")
		_camera_holds(seq)
		_pressure_front(seq, reduced)
		_major_wake(seq, reduced)
		_collapse_order(seq, reduced)
		var panel := stage.vortex._room._bays[0]
		var restore := {15: Score.TIMES[18], 23: Score.TIMES[29], 38: Score.DURATION}
		for i in restore:
			var crest: float = Score.WORDS[i][-1]
			seq.sync(crest)
			var pose := panel.transform
			_expect(pose != Transform3D.IDENTITY and stage.cue.fold > 0.95, Score.IDS[i] + " crest")
			seq.sync(restore[i])
			_expect(panel.transform == Transform3D.IDENTITY, "Chamber restored after " + Score.IDS[i])
			seq.sync(crest)
			_expect(panel.transform.is_equal_approx(pose), "Rewind to " + Score.IDS[i])
		stage.dialogue(true, Dialogue.STREET, 0.6)
		var walker := stage.opening.street._party[0]
		_expect(walker._action == "walk" and not walker.apron.visible, "Walk out of court")
		_expect(stage.opening.neighbors.residents[0]._action == "point", "Crowd points")
		var shop := stage.opening.shop
		var lead := shop.actors["slender"]
		stage.dialogue(true, 31, 0.3)
		_expect(shop.props["hanging"].visible and not lead.apron.visible, "Reach for apron")
		stage.dialogue(true, 36, 3.0)
		_expect(lead.apron.is_visible_in_tree() and not shop.props["hanging"].visible, "Apron on")
		_expect(lead._action == "knead" and shop.actors["eli"]._action == "knead", "Knead with Eli")
		game.stop_gameplay()
		game.free()
	GamePrefs.reduced_motion = motion
	GamePrefs.reduced_effects = effects


func _check_doorway(seq: Sequence, reduced: bool) -> void:
	var stage := seq._stage
	var camera := stage.court.camera
	var held := camera.global_transform
	stage.dialogue(false, 1, 0.01)
	_expect(stage.lens.shot == "threshold" and held.origin.distance_to(camera.global_position) < 0.02,
		"Hold the doorway camera as the walk starts")
	var man := stage.cast.accuser
	var dawn := stage.court.chamber.dawn as MeshInstance3D
	for elapsed in [1.18, 2.45, 3.82]:
		stage.dialogue(false, 1, elapsed)
		_expect(stage.lens.shot == "threshold" and dawn.is_visible_in_tree() and man.is_visible_in_tree()
			and camera.is_position_in_frustum(man.head.global_position), "The Accuser walks into the lit doorway")
		_expect(stage.cue.time < Dialogue.STINGER_START + Sequence.STINGER.get_length(),
			"See the walk while the stinger plays")
		if elapsed == 1.18:
			var at := man.global_position
			var eye := camera.global_position
			var aperture := eye.lerp(at, inverse_lerp(eye.z, at.z, 14.0))
			_expect(at.z > 14.0 and at.z < dawn.to_global(dawn.get_aabb().position).z
				and absf(aperture.x) < 1.35, "Witness is behind the doorframe and in front of the glow")
	stage.dialogue(false, 1, 6.0)
	_expect(man.position.z < 9.0 and stage.lens.shot == ("approach" if reduced else "threshold"),
		"Continue the same walk down the aisle")


func _camera_holds(seq: Sequence) -> void:
	var stage := seq._stage
	var camera := stage.court.camera
	var holds := {
		Score.TIMES[0]: "oath",
		Score.TIMES[4]: "memory",
		Score.TIMES[6]: "memory",
		Timeline.COLLAPSE_WAVES[0] + 2.45: "sweep",
		Score.TIMES[25]: "memory",
		Score.TIMES[34]: "fury",
		Score.TIMES[39]: "final",
	}
	for time: float in holds:
		seq.sync(time - 0.001)
		var before := camera.transform
		var fov := camera.fov
		var memory_camera := stage.memory.alley.camera if stage.memory.alley.visible else stage.memory.camera
		var behind: Transform3D = memory_camera.transform
		_expect(stage.lens.shot == holds[time], "Hold begins before %.3f" % time)
		seq.sync(time + 0.001)
		_expect(stage.lens.shot == holds[time] and _near_pose(before, camera.transform)
			and absf(camera.fov - fov) < 0.02, "Continuous camera at %.3f" % time)
		if stage.memory.visible:
			_expect(_near_pose(behind, memory_camera.transform), "Continuous memory camera at %.3f" % time)


func _near_pose(a: Transform3D, b: Transform3D) -> bool:
	var angle := a.basis.get_rotation_quaternion().angle_to(b.basis.get_rotation_quaternion())
	return a.origin.distance_to(b.origin) < 0.01 and angle < 0.003


func _pressure_front(seq: Sequence, reduced: bool) -> void:
	var pressure := seq._stage.vortex._pressure
	var front := pressure._fronts[0]
	var layer := pressure._layers[0]
	var attack: float = Score.TIMES[20]
	if not reduced:
		seq.sync(attack + 0.05)
		_expect(front.visible and front.position.distance_to(seq._stage.cast.torso()) < 0.02
			and front.position.y < seq._stage.cast.accuser._mouth.global_position.y - 0.23,
			"Shockwave starts at the witness's torso")
	seq.sync(attack + 0.20)
	var first_pose := front.transform
	var first_power: float = layer.get_shader_parameter(&"power")
	var first_age: float = layer.get_shader_parameter(&"age")
	_expect(front.visible and first_power > 0.0, "Pressure front on the vocal attack")
	seq.sync(attack + 0.96)
	var next_age: float = layer.get_shader_parameter(&"age")
	if reduced:
		_expect(front.transform.is_equal_approx(first_pose) and is_equal_approx(first_age, next_age),
			"Fade the wind in place")
	else:
		_expect(is_equal_approx(next_age - first_age, 0.76) and Pressure.SPEED < 5.0,
			"Front expands slowly down the aisle")
		seq.sync(attack + 5.0)
		_expect(front.visible, "Wind trails linger after the crest")
	var storm := seq._stage.vortex._storm
	var air := storm._fronts[0][0] as MultiMeshInstance3D
	var paper := storm._fronts[0][1] as MultiMeshInstance3D
	var wood := storm._fronts[0][2] as MultiMeshInstance3D
	_expect(air.visible and paper.visible and wood.visible
		and paper.multimesh.visible_instance_count > (15 if reduced else 80)
		and wood.multimesh.visible_instance_count > (20 if reduced else 100),
		"Keep room-scale wind, papers and debris in the wake")
	_check_brace(seq, attack)
	var lamp := seq._stage.vortex._room.lamps[0]
	seq.sync(attack + Pressure.arrival_time(lamp.position) + 1.62)
	_expect(lamp.rotation.length() > 0.05, "Hanging lamp sways after the wave reaches it")
	seq.sync(Score.TIMES[18])
	for wave in pressure._fronts:
		_expect(not wave.visible, "Clear pooled wind in the quiet passage")
	_expect(lamp.rotation.is_zero_approx(), "Hanging lamp settles after the wake")
	_expect(not air.visible and not paper.visible and not wood.visible and not storm._wind.visible,
		"Clear storm particles in the quiet passage")
	seq.sync(attack + 0.20)
	_expect(front.visible and front.transform.is_equal_approx(first_pose)
		and is_equal_approx(layer.get_shader_parameter(&"power"), first_power), "Restore the wind on rewind")


func _major_wake(seq: Sequence, reduced: bool) -> void:
	var stage := seq._stage
	var storm := stage.vortex._storm
	var air: MultiMeshInstance3D = storm._fronts[0][0]
	var material := air.material_override as ShaderMaterial
	var layer := stage.vortex._pressure._layers[0]
	var weak: Vector2 = Timeline.FRONTS[1]
	seq.sync(weak.x + 0.7)
	var weak_count := air.multimesh.visible_instance_count
	_expect(not material.get_shader_parameter(&"major") and material.render_priority == 0
		and layer.get_shader_parameter(&"major") == 0.0,
		"Keep the lighter wave on its original effects")
	_expect(Pressure.wind_at([Vector2(10.1, weak.y)], Pressure.CENTER) == 0.0,
		"Lighter waves finish before the extended wake")

	var attack: float = Timeline.COLLAPSE_WAVES[2]
	seq.sync(attack + 1.14)
	_expect(layer.get_shader_parameter(&"major") > 0.0 and air.multimesh.visible_instance_count > weak_count,
		"Major fronts have an expanded crest and denser gusts")
	seq.sync(attack + 10.65)
	_expect(air.is_visible_in_tree() and material.get_shader_parameter(&"major")
		and material.render_priority > 0 and material.get_shader_parameter(&"age") > 10.0
		and material.get_shader_parameter(&"still") == reduced,
		"The heavy gust is still in the courtroom at ten seconds")
	_expect(Pressure.wind_at(stage.cue.waves, Pressure.CENTER) > 0.82,
		"The major wake holds its force through ten seconds")
	seq.sync(Timeline.COLLAPSE_WAVES[1] + 10.65)
	var paper: MultiMeshInstance3D = storm._fronts[0][1]
	_expect(stage.lens.shot == "memory" and air.is_visible_in_tree() and not paper.is_visible_in_tree(),
		"Wind carries across the cut to memory")


func _collapse_order(seq: Sequence, reduced: bool) -> void:
	var stage := seq._stage
	var vortex := stage.vortex
	var bay := vortex._room._bays[0]
	for attack: float in Timeline.COLLAPSE_WAVES:
		seq.sync(attack + 0.29)
		_expect(stage.lens.shot == "burst" and vortex._pressure._fronts[0].visible
			and bay.transform == Transform3D.IDENTITY and not vortex._backdrop.visible,
			"Show the body shockwave while the courtroom is intact")
		seq.sync(attack + Timeline.COLLAPSE_LEAD - 0.04)
		_expect(stage.lens.shot == "sweep" and stage.cue.fold == 0.0 and not vortex._backdrop.visible,
			"Let the shockwave travel before the collapse")
		seq.sync(attack + 2.65)
		_expect(bay.transform != Transform3D.IDENTITY and vortex._backdrop.visible and vortex._storm._wind.visible,
			"Open the vortex after the shockwave has crossed the room")
		var storm_air := vortex._storm._wind.material_override as ShaderMaterial
		_expect(storm_air.get_shader_parameter(&"still") == reduced, "Respect Reduced Motion in the storm")


func _check_brace(seq: Sequence, attack: float) -> void:
	var eli := seq._stage.court.gallery.eli
	var reach := attack + Pressure.arrival_time(Watchers.ELI)
	seq.sync(reach - 0.04)
	var before := eli.left.position.y
	_expect(Watchers.force(seq._stage.cue, Watchers.ELI) == 0.0, "Eli waits for the wave")
	seq.sync(reach + 0.45)
	var rising := eli.left.position.y
	seq.sync(reach + 1.52)
	var braced := eli.left.position.y
	_expect(rising < before + 0.24 and braced > rising + 0.10, "Eli raises his hand gradually")
	seq.sync(reach + 3.32)
	_expect(eli.left.position.y > rising + 0.10, "Eli holds his brace in the wake")
	seq.sync(reach + 10.1)
	_expect(eli.left.position.y > rising + 0.10, "Eli stays braced in the longer major wake")


func _play_charts() -> void:
	var original := GamePrefs.physical_key(0)
	var dirty := GamePrefs._changed
	var key: int = KEY_Z
	while key in GamePrefs._keys:
		key -= 1
	_expect(GamePrefs.rebind(0, key).is_empty(), "Rebind Press")
	var offset := GamePrefs.input_offset_ms
	GamePrefs.input_offset_ms = 71
	for level in RhythmDifficulty.TRUTH_CHARTS:
		var game := _game(level)
		_expect(game._chart != null, game.chart_path)
		if game._chart:
			_check_chart(game, level)
			_transport(game)
			for run in ["perfect", "missed", "mixed", "15fps"]:
				_play(game, run)
		game.stop_gameplay()
		game.free()
	GamePrefs.input_offset_ms = offset
	_expect(GamePrefs.rebind(0, original).is_empty(), "Restore Press")
	if not dirty:
		GamePrefs._save_timer.stop()
		GamePrefs._changed = false


func _check_chart(game: RhythmGameController, level: RhythmDifficulty.Level) -> void:
	var chart := game._chart
	var story := level == RhythmDifficulty.Level.EASY
	_expect(chart.markers == PackedFloat64Array(Score.BEATS), "Shared beat markers")
	_expect(is_equal_approx(game._judge.good_window, 0.17 if story else 0.11), "Difficulty windows")
	_expect((chart.longest_hold == 0.0) == story, "Sustain difficulty")
	_expect(chart.times[0] < Score.TIMES[0], "Instrumental pickup")
	_expect(chart.times[-1] == Score.LAST_CHORD, "Final chord")
	_expect(chart.ends[-1] + game._judge.good_window < Score.DURATION, "Final judgment window")
	for lane in chart.lane_indices:
		_expect(not lane.is_empty(), "Use all four controls")
	for i in Score.TIMES.size():
		var id: String = Score.IDS[i]
		_expect(Score.WORDS[i].size() == Score.LYRICS[i].split(" ").size(), id + " words")
		_expect(chart.times.has(Score.TIMES[i]), id + " entrance")
		if level == RhythmDifficulty.Level.HARD:
			for word: float in Score.WORDS[i]:
				_expect(chart.times.has(word), id + " word attack at %s" % word)
	for stanza in 10:
		var start: float = Score.TIMES[stanza * 4]
		var end: float = Score.TIMES[stanza * 4 + 4] if stanza < 9 else Score.TAIL_START
		var count := chart.times.bsearch(end) - chart.times.bsearch(start)
		_expect(count > _previous_counts[stanza] * 1.25, "Density in stanza %d" % (stanza + 1))
		_previous_counts[stanza] = count
	print("%s: %d targets, stanzas %s" % [RhythmDifficulty.TITLES[level], chart.size(), _previous_counts])


func _transport(game: RhythmGameController) -> void:
	var seq := game._sequence as Sequence
	_expect(not game._started and seq._stage.cue.act == "pre", "Unscored opening")
	seq._advance(2.6)
	_expect(seq._steps.playing and not seq._stinger.playing, "Isolated heels")
	var isolated_db := seq._steps.volume_db
	seq._advance(3.1)
	_expect(seq._steps.playing and seq._stinger.playing, "Entrance cue after the heel")
	seq._advance(12.0)
	_expect(seq._steps.volume_db >= isolated_db + 7.0, "Bring the steps forward under the stinger")
	game.pause_gameplay()
	_expect(seq._steps.stream_paused and seq._stinger.stream_paused, "Freeze entrance audio")
	seq._skip_scene()
	_expect(not game._started, "Cannot skip while paused")
	game.resume_gameplay()
	seq._advance(Dialogue.WALK_START + 0.11)
	_expect(seq._cue == 1 and seq._steps.playing and seq._stinger.playing, "Carry sound over the reveal")
	_expect(is_equal_approx(seq._stage.cue.time, Dialogue.WALK_START + 0.11), "Carry a late frame into the walk")
	seq._advance(Dialogue.PRE_TIMES[1] + 0.01)
	_expect(seq._cue == 2 and seq._steps.playing, "Footstep decay before dialogue")
	seq.prepare_opening()
	seq.reveal_opening()
	seq._advance(3.1)
	seq._next()
	_expect(seq._cue == 1 and seq._steps.playing and not seq._stinger.playing and seq._stage.lens.shot == "threshold",
		"Next starts the walk at the doorway")
	_expect(is_equal_approx(seq._steps.volume_db, isolated_db), "Restore the step gain when skipping the stinger")
	seq._next()
	_expect(seq._cue == 2 and not seq._steps.playing, "Skipping the walk cuts its Foley")
	seq._skip_scene()
	_expect(game._started and game._highway.visible and game._highway.solid_backing, "Show lanes")
	_expect(not game.allow_collapse and game._horror == null, "No failure state")
	_expect(absf(game._clock.duration() - Score.DURATION) < 0.05, "Master duration")
	_expect(not seq._voice.playing and not seq._room.playing, "Clear speech and ambience")
	_expect(not seq._stinger.playing and not seq._steps.playing, "End entrance")
	game.pause_gameplay()
	var at := game._clock.sample()
	game.resume_gameplay()
	game._process(2.8)
	_expect(not game._accepting_notes() and game._clock.sample() == at, "Hold for count-in")
	game._process(0.21)
	_expect(game._accepting_notes(), "Resume input")
	game._clock.pause()
	_wave_audio(seq)
	for line in [23, 39, 0, 38]:
		game._seek_debug(Score.TIMES[line] + 0.2 - game._clock.sample())
		_expect(seq._stage.cue.line == line and seq._lyric.text == Score.LYRICS[line], "Seek to lyric")
	seq._cc.button_pressed = false
	_expect(not seq._words.visible, "Hide lyrics")
	var event := InputEventKey.new()
	event.keycode = KEY_C
	event.pressed = true
	seq._unhandled_input(event)
	_expect(seq._words.visible, "Show lyrics")
	game._seek_debug(Score.LAST_CHORD + 0.2 - game._clock.sample())
	_expect(_destination == &"" and not game._song_ended and game._rhythm_visible, "Play the tail")
	game.restart_gameplay()
	_expect(not game._started and game._score.judged_notes() == 0, "Restart at entrance")


func _wave_audio(seq: Sequence) -> void:
	var first: Vector2 = Timeline.FRONTS[2]
	var second: Vector2 = Timeline.FRONTS[3]
	var left := seq._wave_players[0]
	var right := seq._wave_players[1]
	seq.sync(first.x - 0.05)
	_expect(not left.playing and not right.playing, "Quiet before the wave")
	seq.sync(first.x + 0.15)
	_expect(left.playing and not right.playing and left.bus == &"SFX", "Pressure sound on its accent")
	_expect(left.stream.get_length() < 9.0, "Keep the shorter sound for lighter waves")
	seq.sync(second.x + 0.31)
	_expect(left.playing and right.playing, "Wind overlaps the next crest")
	_expect(left.stream != right.stream and left.volume_db < right.volume_db, "Accents vary in sound and weight")
	var strike_db := right.volume_db
	seq.set_paused(true)
	_expect(left.stream_paused and right.stream_paused, "Pause both wind tails")
	seq.sync(second.x + 4.5)
	_expect(not left.has_stream_playback() and right.has_stream_playback() and right.stream_paused
		and absf(right.get_playback_position() - 4.5) < 0.08, "Seek to a paused wind tail")
	_expect(is_equal_approx(strike_db - right.volume_db, 2.0), "Wind settles below the impact level")
	seq.set_paused(false)
	_expect(right.playing and not right.stream_paused, "Resume the wind tail")
	seq.sync(second.x + 10.5)
	_expect(right.playing and absf(right.get_playback_position() - 10.5) < 0.10,
		"The major wind still plays after ten seconds and survives the following crest")
	seq.sync(Score.TIMES[18])
	_expect(not left.playing and not right.playing, "Clear wind in the quiet passage")
	seq.sync(first.x + 3.5)
	_expect(left.playing and not right.playing, "Rewind into the wake")


func _play(game: RhythmGameController, run: String) -> void:
	_destination = &""
	var seq := game._sequence as Sequence
	var chart := game._chart
	seq._skip_scene()
	game._clock.pause()
	var events: Array[Array] = []
	var skipped := 0
	for i in chart.size():
		if run == "missed" or (run == "mixed" and i % 5 == 1):
			skipped += 1
			continue
		events.append([chart.times[i], i, true])
		events.append([maxf(chart.ends[i], chart.times[i] + 0.04), i, false])
	events.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var last_frame := -1.0
	var frame := 0
	for event in events:
		var time: float = event[0]
		if run == "15fps":
			while frame < ceili(time * 15.0):
				frame += 1
				game._clock.seek(frame / 15.0 + GamePrefs.input_offset_ms * 0.001)
				game._process(1.0 / 15.0)
		else:
			game._clock.seek(time + GamePrefs.input_offset_ms * 0.001)
			if time >= last_frame + 0.35:
				last_frame = time
				game._process(0.0)
		var note: int = event[1]
		_send(game, chart.lanes[note], note % 3, event[2])
	game._transport.stop()
	game._song_finished()
	var result := game.result
	_expect(result.judged_notes() == chart.size() and result.misses == skipped, run + " judgments")
	if run != "15fps":
		_expect(result.perfect == chart.size() - skipped, run + " calibrated inputs")
	else:
		print("15 fps input: %d perfect, %d good, %d misses" % [result.perfect, result.good, result.misses])
	_expect(not game.lost and _destination == &"" and seq._stage.cue.act == "out", run + " coda")
	_expect(not game._accepting_notes() and not game._highway.visible, "Unscored verdict")
	if run in ["perfect", "missed"]:
		for i in Dialogue.OUT_TIMES.size():
			_expect(seq._cue == i, "Coda order")
			if Dialogue.OUT.has(i):
				_expect(seq._line.text == Dialogue.OUT[i][1] and seq._voice.playing, "Same line %d" % i)
			seq._next()
	else:
		seq._skip_scene()
	_expect(_destination == &"results", run + " results")
	game.restart_gameplay()


func _send(game: RhythmGameController, lane: int, source: int, pressed: bool) -> void:
	match source:
		0:
			var touch := InputEventScreenTouch.new()
			touch.index = lane
			touch.position = NoteRenderer.project(NoteRenderer.lane_x(lane), 0.0)
			touch.pressed = pressed
			game._input(touch)
		1:
			var pad := ControllerInput.button_event(ControllerInput.LANE_BUTTONS[lane], 0)
			pad.pressed = pressed
			game._input(pad)
		2:
			var key := InputEventKey.new()
			key.physical_keycode = GamePrefs.physical_key(lane)
			key.pressed = pressed
			game._input(key)


func _practice() -> void:
	for section in Sequence.STARTS.size():
		var rate: float = [0.75, 0.9, 1.0][section % 3]
		var game := _game(RhythmDifficulty.Level.NORMAL, section, rate)
		var seq := game._sequence as Sequence
		var start: float = Sequence.STARTS[section]
		var first := game._chart.times.bsearch(start)
		_expect(game._judge.states.count(InputJudge.NoteState.SKIPPED) == first, "Skip earlier notes")
		_expect(game._started and not seq._words.visible, "Rehearsal pickup")
		game.pause_gameplay()
		game._seek_debug(15.0)
		game._seek_debug(-30.0)
		_expect(game._clock.sample() == maxf(0, start - 3), "Practice seek limit")
		game.resume_gameplay()
		if section > 0:
			game._process(0.05)
			_expect(game._resume_in == 0.0, "Only one practice count")
		game.restart_gameplay()
		_expect(game._accepting_notes() and game._transport.start_offset == maxf(0, start - 3), "Restart pickup")
		_expect(is_equal_approx(game._judge.good_window, 0.11 * rate), "Practice speed")
		for player in seq._wave_players:
			_expect(is_equal_approx(player.pitch_scale, rate), "Wind follows the practice speed")
		game._transport.stop()
		game._song_finished()
		_expect(_destination == &"results" and game.result.misses == game._chart.size() - first, "Practice results")
		game.stop_gameplay()
		game.free()
