extends RefCounted

const RECORDING: ShiftRecording = preload("res://resources/audio/take_it_easy.tres")
const SINGERS := {"T": "Tomas", "S": "Slenderman", "B": "Ben", "A": "All men"}
const STANZAS := "TSBTSBSTSA" + "TSBTSBTSBA" + "BSTBSTSBTA" + "TBSTBSSTSA"
# The screenplay and the master contain the same 120 lyric lines, joined here by LF.
const LYRICS_SHA256 := "ac9769dd9975096029253a088eaf16ce3d1a78223afe82b142b274fa8f951c17"
const BAR_LIMITS := [1, 2, 4, 6, 6]
const MAX_WORK_GAPS := [2.70, 2.35, 2.12, 2.00, 1.98]


static func check(expect: Callable) -> void:
	var duration := RECORDING.audio.get_length()
	expect.call(not RECORDING.has_stems() and absf(duration - 392.92) < 0.05,
		"Use the full tea shift master")
	_check_dialogue(expect)
	if TeaCueSheet.LINES.size() != 120 or TeaCueSheet.WORDS.size() != 120:
		expect.call(false, "Time all 120 lines of Take It Easy, Do It Well")
		return
	_check_lyrics(duration, expect)
	var previous_count := 0
	for level in RhythmDifficulty.LEVELS:
		var loader := BeatmapLoader.new()
		var chart := loader.load_file(RhythmDifficulty.TAKE_IT_EASY_CHARTS[level], duration)
		var label := "Take It Easy " + RhythmDifficulty.TITLES[level]
		expect.call(chart != null, "Load %s. %s" % [label, loader.error])
		if chart == null:
			continue
		expect.call(chart.size() > previous_count, label + " increases note count")
		previous_count = chart.size()
		_check_notes(chart, level, label, expect)
		_rehearse(chart, level, label, expect)


static func _check_dialogue(expect: Callable) -> void:
	var clips := {}
	var shots := {}
	var opening_silence := 0.0
	for row: Array in TeaDialogue.OPENING + TeaDialogue.CLOSING:
		shots[row[0]] = true
		if row[3] == "":
			expect.call(row[1] == "" and row[2] == "" and row[4] > 0.0, "Hold the reaction in " + row[0])
			continue
		var clip := load(row[3]) as AudioStreamMP3
		expect.call(clip != null and not clip.loop and clip.get_length() > 0.0, "Play " + row[3])
		clips[row[3]] = true
	expect.call(shots.size() == 10 and clips.size() == 52, "Play 52 lines in ten tea scenes")
	for row: Array in TeaDialogue.OPENING:
		if row[3] == "":
			opening_silence += row[4]
	expect.call(opening_silence < 6.5, "Keep opening reactions brief")


static func _check_lyrics(duration: float, expect: Callable) -> void:
	var end := 0.0
	var lyrics := PackedStringArray()
	for index in TeaCueSheet.LINES.size():
		var line: Array = TeaCueSheet.LINES[index]
		var words: Array = TeaCueSheet.WORDS[index]
		var singer: String = SINGERS[STANZAS[floori(index / 3.0)]]
		expect.call(line[2] == singer, "Show %s on tea lyric %d" % [singer, index + 1])
		expect.call(end <= line[0] and line[0] < line[1] and line[1] <= duration,
			"Time tea lyric %d within the master" % (index + 1))
		expect.call(words.size() == line[3].split(" ").size()
			and words[0][0] == line[0] and words[-1][1] == line[1],
			"Align all words of tea lyric %d" % (index + 1))
		lyrics.append(line[3])
		end = line[1]
	expect.call("\n".join(lyrics).sha256_text() == LYRICS_SHA256, "Keep the supplied lyrics in order")


static func _check_notes(chart: Beatmap, level: int, label: String, expect: Callable) -> void:
	var last_end := [-1.0, -1.0, -1.0, -1.0]
	var covered_until := chart.times[0]
	var chord_limit := 2 if level >= RhythmDifficulty.Level.HARD else 1
	var chord := 0
	var bar := -1
	var count := 0
	expect.call(chart.markers.size() == 40 + 38 * 24,
		label + " marks the intro and each playable stanza")
	expect.call(is_equal_approx(chart.times[0], 3.220), label + " starts on the instrumental")
	var final_check := chart.times.bsearch(TeaCueSheet.WIND_DOWN_AT) == chart.size() - 1
	expect.call(final_check and is_equal_approx(chart.ends[-1], 361.290),
		label + " gives the finale room after the last check")
	for note in chart.size():
		var head := chart.times[note]
		var tail := chart.ends[note]
		var lane := chart.lanes[note]
		var where := "%s at %.3f" % [label, head]
		if head < TeaCueSheet.WIND_DOWN_AT:
			expect.call(head - covered_until <= MAX_WORK_GAPS[level] + InputJudge.EPSILON,
				where + " follows the preceding work cue")
		covered_until = maxf(covered_until, tail)
		expect.call(head - last_end[lane] >= 0.360 - InputJudge.EPSILON,
			where + " allows time to release")
		last_end[lane] = tail
		expect.call(head == tail or lane == 2, where + " uses holds only for Slide")
		chord = chord + 1 if note > 0 and chart.times[note - 1] == head else 1
		expect.call(chord <= chord_limit, where + " respects chord limits")
		var current := floori((chart.markers.bsearch(head, false) - 1) / 4.0)
		count = count + 1 if current == bar else 1
		bar = current
		expect.call(bar >= 0 and count <= BAR_LIMITS[level], where + " respects the bar limit")
		for rest: Array in TeaCueSheet.RESTS:
			if head < rest[1] and tail >= rest[0]:
				expect.call(false, where + " overlaps a scripted rest")
	for lane in Beatmap.LANE_COUNT:
		var required := level != RhythmDifficulty.Level.SUPER_EASY or lane in [1, 2]
		expect.call(required == (last_end[lane] >= 0.0), "%s covers the intended lanes" % label)
	expect.call((chart.longest_hold > 0.0) == (level >= RhythmDifficulty.Level.NORMAL),
		label + " respects hold rules")


static func _rehearse(chart: Beatmap, level: int, label: String, expect: Callable) -> void:
	var duration := RECORDING.audio.get_length()
	var events: Array[Array] = []
	for note in chart.size():
		events.append([chart.times[note], chart.lanes[note], true])
		events.append([chart.ends[note], chart.lanes[note], false])
	events.sort_custom(func(a: Array, b: Array) -> bool:
		if a[0] == b[0]:
			return a[2] and not b[2]
		return a[0] < b[0]
	)
	var score := ScoreManager.new()
	var judge := InputJudge.new()
	judge.settled.connect(func(_note: int, rating: ScoreManager.Judgment) -> void:
		score.record(rating)
	)
	var previous := 0
	for line in [0, 30, 60, 90]:
		var start: float = 0.0 if line == 0 else TeaCueSheet.LINES[line][0] - 0.2
		var first := chart.times.bsearch(start)
		expect.call(first == 0 if line == 0 else first > previous, label + " scores each movement")
		previous = first
		var total := chart.size() - first
		for speed: float in [0.75, 0.9, 1.0]:
			var run := "%s from %.3f at %d%%" % [label, start, roundi(speed * 100)]
			judge.configure_timing(speed, level <= RhythmDifficulty.Level.EASY)
			judge.setup(chart, start)
			score.reset()
			# Dispatch on the next 60 Hz frame in playback time, including simultaneous heads and tails.
			var step := speed / 60.0
			for event in events:
				if event[0] < start:
					continue
				var at := start + ceilf((event[0] - start) / step) * step
				if event[2]:
					judge.press(event[1], at)
				else:
					judge.release(event[1], at)
			judge.finish(duration)
			expect.call(total > 0 and score.perfect == total and score.combo == total,
				run + " plays perfectly")
			judge.setup(chart, start)
			score.reset()
			judge.finish(duration)
			expect.call(score.misses == total and score.judged_notes() == total,
				run + " settles each missed note once")
