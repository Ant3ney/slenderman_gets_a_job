extends "res://scripts/gameplay/duet_sequence.gd"

const Score := preload("res://scripts/gameplay/truth/score.gd")
const Stage := preload("res://scripts/gameplay/truth/staging.gd")
const Dialogue := preload("res://scripts/gameplay/truth/dialogue.gd")
const Timeline := preload("res://scripts/gameplay/truth/timeline.gd")
const Pressure := preload("res://scripts/gameplay/truth/pressure.gd")
const ROOM := preload("res://assets/audio/dialogue/tea/room.mp3")
const STEP := preload("res://assets/audio/dialogue/night/step.mp3")
const STREET := preload("res://assets/audio/dialogue/bakery_street.mp3")
const BELL := preload("res://assets/audio/dialogue/bakery_doorbell.mp3")
const GAVEL := preload("res://assets/audio/dialogue/courtroom/gavel.wav")
const STINGER := preload("res://assets/audio/music/truth_entrance.mp3")
const STEPS := preload("res://assets/audio/dialogue/truth/steps.mp3")
const RAIL_STEPS := preload("res://assets/audio/dialogue/truth/rail_steps.mp3")
const ENTRANCE_STEPS_DB := -2.5
const WAVE_TAIL_DB := -3.0
const WAVE_STRIKE_DB := -1.0
const WAVES := [
	preload("res://assets/audio/dialogue/truth/pressure_1.mp3"),
	preload("res://assets/audio/dialogue/truth/pressure_2.mp3"),
	preload("res://assets/audio/dialogue/truth/pressure_3.mp3"),
]
const MAJOR_WAVES := [
	preload("res://assets/audio/dialogue/truth/pressure_major_1.mp3"),
	preload("res://assets/audio/dialogue/truth/pressure_major_2.mp3"),
	preload("res://assets/audio/dialogue/truth/pressure_major_3.mp3"),
]
const PAPER := preload("res://assets/audio/dialogue/truth/record.mp3")
const CROWD := preload("res://assets/audio/dialogue/truth/crowd.mp3")
const BAKERY := preload("res://assets/audio/dialogue/truth/bakery.mp3")
const STARTS := [0.0, Score.TIMES[4], Score.TIMES[12], Score.TIMES[20], Score.TIMES[28], Score.TIMES[36]]

@onready var _stage: Stage = $Stage
@onready var _stinger: AudioStreamPlayer = $Stinger
@onready var _steps: AudioStreamPlayer = $Steps
@onready var _wave_players: Array[AudioStreamPlayer] = [$WaveA, $WaveB]

var _wave_indices := PackedInt32Array([-1, -1])
var _wave_time := -1.0
var _entrance_latency := 0.0


func setup(game: RhythmGameController) -> void:
	_stage.build()
	_setup_duet(game, STARTS[game.practice_movement] if game.practice else 0.0, RhythmDifficulty.TRUTH_CHARTS, ROOM)
	_highway.voice_labels = NoteHighway.LANE_ACTIONS
	_highway.solid_backing = true
	_highway.preview_seconds = 1.5
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.size.y = 100
	_line.add_theme_font_size_override(&"font_size", 33)
	_lyric.add_theme_font_size_override(&"font_size", 25)
	_lyric.size.y = 95
	_words.size.y = 149
	_stinger.stream = STINGER
	_stinger.volume_db = -10.75
	for player in _wave_players:
		player.pitch_scale = game.playback_rate


func warm_up() -> void:
	var samples := [Score.TIMES[4] + 0.23, Score.TIMES[13] + 0.23, Score.TIMES[14] + 1.87,
		Score.TIMES[15] + 0.23, Score.TIMES[20] + 1.87, Score.TIMES[23] + 0.23,
		Score.TIMES[25] + 0.23, Score.TIMES[31] + 4.5]
	for seconds: float in samples:
		_stage.perform(seconds)
		await RenderingServer.frame_post_draw
	for i in [20, 36]:
		_stage.dialogue(true, i, 0)
		await RenderingServer.frame_post_draw
	if _phase == Phase.OPENING:
		_stage.dialogue(false, 0, 0)
	else:
		_stage.perform(_entrance)


func prepare_opening() -> void:
	stop()
	_phase = Phase.OPENING
	_stage.dialogue(false, 0, 0)


func reveal_opening() -> void:
	if _revealed or _paused:
		return
	_revealed = true
	_begin(0)


func play_coda() -> void:
	stop()
	_phase = Phase.CODA
	_revealed = true
	_begin(0)


func _ambience(clip: AudioStreamMP3, db: float) -> void:
	_room.stream = clip.duplicate()
	_room.stream.loop = true
	_room.volume_db = db
	_room.play()


func _foley(clip: AudioStreamMP3, db: float) -> void:
	_steps.stream = clip
	_steps.volume_db = db
	_steps.play()


func _begin(i: int, elapsed := 0.0) -> void:
	var out := _phase == Phase.CODA
	_show_dialogue(i, Dialogue.OUT if out else Dialogue.PRE, false)
	_elapsed = elapsed
	_stage.dialogue(out, i, _elapsed)
	if i == 0:
		_ambience(ROOM, 9)
	if not out:
		match i:
			0:
				_entrance_latency = AudioServer.get_output_latency()
				_foley(STEPS, ENTRANCE_STEPS_DB)
			3:
				_steps.stop()
				_stinger.stop()
			10: _foley(RAIL_STEPS, -3.2)
	else:
		match i:
			0, 6: _foley(PAPER, -13)
			1: _foley(CROWD, -26)
			2: _steps.stop()
			14: _foley(PAPER, -14)
			15: _foley(CROWD, -18)
			16: _steps.stop()
			Dialogue.STREET:
				_ambience(STREET, -7)
				_foley(CROWD, -14)
			23: _foley(CROWD, -21)
			Dialogue.SHOP:
				_steps.stop()
				_ambience(ROOM, 13)
				_sound(BELL, -7)
			31: _foley(BAKERY, -15)
			36: _foley(BAKERY, -11)
	_focus()
	set_process(true)


func _process(delta: float) -> void:
	var elapsed := _elapsed + delta
	if _phase == Phase.OPENING and _cue < 2 and _steps.playing:
		var position := _steps.get_playback_position()
		if position > 0.0:
			# Keep the reveal with the recorded steps when rendering falls behind the mixer.
			var start := Dialogue.WALK_START if _cue == 1 else 0.0
			elapsed = maxf(_elapsed, position + AudioServer.get_time_since_last_mix() - _entrance_latency - start)
	_advance(elapsed)


func _advance(elapsed: float) -> void:
	var out := _phase == Phase.CODA
	var before := _elapsed
	_elapsed = elapsed
	if not out and _cue == 0 and before < Dialogue.STINGER_START and _elapsed >= Dialogue.STINGER_START:
		var offset := _elapsed - Dialogue.STINGER_START
		if offset < STINGER.get_length():
			_stinger.play(offset)
	if not out and _cue < 2:
		_mix_entrance_steps()
	if out and _cue in [2, 14] and before < 0.5 and _elapsed >= 0.5:
		_sound(GAVEL, -8 if _cue == 14 else -15)
	if out and _cue in [17, 19]:
		if floori(before / 0.49) < floori(_elapsed / 0.49):
			_sound(STEP, 3, 0.92)
	if out and _cue >= Dialogue.STREET and _cue < Dialogue.SHOP:
		if floori(before / 0.57) < floori(_elapsed / 0.57):
			_sound(STEP, -1, 0.8)
		_steps.volume_db = -14 - 2.8 * (_cue - Dialogue.STREET + _elapsed * 0.32)
	var times := Dialogue.OUT_TIMES if out else Dialogue.PRE_TIMES
	if _elapsed >= times[_cue] and not _voice.playing:
		_next()
	else:
		_stage.dialogue(out, _cue, _elapsed)


func _mix_entrance_steps() -> void:
	var boost := 0.0
	if _stinger.playing:
		var at := _elapsed + (Dialogue.WALK_START if _cue == 1 else 0.0)
		var fade_in := smoothstep(Dialogue.STINGER_START, Dialogue.STINGER_START + 0.4, at)
		var fade_out := 1.0 - smoothstep(26.85, Dialogue.STINGER_START + STINGER.get_length(), at)
		var distant := 1.0 - smoothstep(13.7, 20.1, at)
		boost = (6.5 + 1.25 * distant) * fade_in * fade_out
	_steps.volume_db = ENTRANCE_STEPS_DB + boost


func _next() -> void:
	if not _revealed or _paused:
		return
	var times := Dialogue.OUT_TIMES if _phase == Phase.CODA else Dialogue.PRE_TIMES
	var carry := 0.0
	if _phase == Phase.OPENING:
		if _elapsed < times[_cue]:
			match _cue:
				0:
					_stinger.stop()
					_steps.volume_db = ENTRANCE_STEPS_DB
					_steps.play(Dialogue.WALK_START)
				1, 10:
					_stinger.stop()
					_steps.stop()
		elif _cue < 2:
			carry = clampf(_elapsed - times[_cue], 0, times[_cue + 1])
	if _cue + 1 < times.size():
		_begin(_cue + 1, carry)
	else:
		_finish_scene()


func _skip_scene() -> void:
	if _revealed and not _paused:
		_finish_scene()


func _perform() -> void:
	_next()


func _prompt() -> void:
	pass


func set_paused(paused: bool) -> void:
	super(paused)
	_stinger.stream_paused = paused
	_steps.stream_paused = paused
	for player in _wave_players:
		player.stream_paused = paused


func stop() -> void:
	super()
	for player: AudioStreamPlayer in [_stinger, _steps]:
		player.stop()
		player.stream_paused = false
	for player in _wave_players:
		player.stop()
		player.stream_paused = false
	_wave_indices.fill(-1)
	_wave_time = -1.0


func _sync_waves(seconds: float) -> void:
	var advancing := seconds >= _wave_time and seconds - _wave_time < 0.24
	_wave_time = seconds
	var latest := Timeline.FRONTS.size() - 1
	while latest >= 0 and Timeline.FRONTS[latest].x > seconds:
		latest -= 1
	for slot in _wave_players.size():
		# A new crest can pass while the previous wave is still audible.
		var i := latest - posmod(latest - slot, _wave_players.size())
		var player := _wave_players[slot]
		if i >= 0:
			var accent: Vector2 = Timeline.FRONTS[i]
			var takes := MAJOR_WAVES if accent.y >= Pressure.MAJOR_STRENGTH else WAVES
			var sample: AudioStreamMP3 = takes[i % takes.size()]
			var age := seconds - accent.x
			if age < sample.get_length():
				var decay := smoothstep(0.32, 1.10, age)
				player.volume_db = lerpf(WAVE_STRIKE_DB, WAVE_TAIL_DB, decay) + linear_to_db(accent.y)
				if not advancing or _wave_indices[slot] != i:
					player.stream = sample
					player.play(age)
					player.stream_paused = _paused
				_wave_indices[slot] = i
				continue
		if _wave_indices[slot] >= 0:
			player.stop()
			_wave_indices[slot] = -1


func sync(seconds: float) -> void:
	if _phase == Phase.SONG:
		_sync_waves(seconds)
	var i := _stage.perform(maxf(_entrance, seconds))
	_lyric.text = Score.LYRICS[i] if i >= 0 and seconds >= _entrance else ""
	_singer.text = Score.SINGER
	_words.visible = _cc.button_pressed and not _lyric.text.is_empty()
