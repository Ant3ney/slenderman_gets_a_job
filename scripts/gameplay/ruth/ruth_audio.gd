extends RefCounted

const Score := preload("res://scripts/gameplay/ruth/ruth_score.gd")
const LINES := "res://assets/audio/dialogue/ruth/"
const SFX := "res://assets/audio/sfx/ruth/"
const ROOM := preload(SFX + "opening.mp3")
const WINGS := preload(SFX + "wings.mp3")
const APPROACH := preload(SFX + "approach.mp3")
const AUDIENCE := preload(SFX + "audience.mp3")
const AFTER := preload(SFX + "after.mp3")

const PRE_TIMES := [12.0, 10.0, 17.0, 10.0, 8.0, 8.0]
const PRE := {
	1: ["Ruth", "Quiet in here today, isn't it?", preload(LINES + "quiet.mp3"), 3.0,
		"0122334777788898646885746888775310000046557867764300000000"],
	2: ["Ruth", "Well, at least the dough's rising to the occasion.",
		preload(LINES + "dough.mp3"), -1.0,
		"00000578886864321116762577650874388889667989666656676627776565763000000"],
	3: ["Ruth", "Come on, everyone. We can talk to each other.", preload(LINES + "talk.mp3"), 2.0,
		"000044377788989858988899987621000000765756557631748958687677540000"],
	5: ["Ruth", "Look at us.", preload(LINES + "look.mp3"), 5.0, "0000069767878746898600000000"],
}
const OUT_TIMES := [4.6, 2.4, 2.5, 2.2, 2.8]
const OUT := {
	2: ["Customer", "A loaf of bread, please.", preload(LINES + "loaf.mp3"), 1.0,
		"0006778983563008987421357655344200000"],
	3: ["Slenderman", "Of course.", preload(LINES + "course.mp3"), 1.0,
		"0000466196497656766400000000"],
}

var _room: AudioStreamPlayer
var _crowd: AudioStreamPlayer
var _rate: float
var paused := false
var _opening_length := 0.0
var _last_dialogue := -1.0


func setup(voice: AudioStreamPlayer, room: AudioStreamPlayer,
		crowd: AudioStreamPlayer, rate: float) -> void:
	_room = room
	_crowd = crowd
	_rate = rate
	voice.bus = &"Dialogue"
	_room.bus = &"Foley"
	_crowd.bus = &"Audience"
	_opening_length = 0.0
	for duration: float in PRE_TIMES:
		_opening_length += duration


func dialogue(out: bool, seconds: float) -> void:
	# Only a skipped cue should interrupt the room. Mixer latency can vary
	# enough to cause an audible break if we chase the frame clock here.
	if seconds < _last_dialogue or seconds - _last_dialogue > 0.35:
		_room.stop()
		_crowd.stop()
	_last_dialogue = seconds
	_play(_room, AFTER if out else ROOM, seconds, 1.0)
	if out:
		# The last claps continue over the cut to the unscored lowering.
		_play(_crowd, AUDIENCE, Score.DURATION + seconds - Score.LINES[23][0], 1.0)


func sync(seconds: float) -> void:
	_last_dialogue = -1.0
	if seconds >= Score.CODA[2]:
		_play(_room, APPROACH, seconds - Score.CODA[2], _rate, 5.0)
	elif seconds >= Score.LINES[15][0]:
		_play(_room, WINGS, seconds - Score.LINES[15][0], _rate, 4.0)
	else:
		_play(_room, ROOM, seconds + _opening_length, _rate)
	# Ease back as the orchestra dies away and individual claps come forward.
	var applause := 5.0 * (1.0 - smoothstep(275.0, 279.0, seconds))
	_play(_crowd, AUDIENCE, seconds - Score.LINES[23][0], _rate, applause)


func _play(player: AudioStreamPlayer, clip: AudioStreamMP3, at: float,
		rate: float, db := 0.0) -> void:
	if at < 0.0 or at >= clip.get_length():
		if player.playing:
			player.stop()
		return
	player.volume_db = db
	var restore := _last_dialogue < 0.0 and absf(player.get_playback_position() - at) > 0.18
	if player.stream != clip or not player.playing or restore:
		player.stream = clip
		player.pitch_scale = rate
		player.play(at)
		player.stream_paused = paused
