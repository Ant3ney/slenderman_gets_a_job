extends RefCounted

# Each entry is a shot with its lyric onsets and releases in decoded master seconds.
# Negative times are the separately timed bakery opening. The last shot runs to EOF.
const LEAD_WAKES_SECONDS := 15.520
const FINAL_CHORD := 228.070

const SHOTS := [
	{
		"shot_id": 1, "section": "Opening", "start": -14.00, "speaker": "",
		"camera_preset": "Tea break", "cast_states": "Bakery team", "lighting_preset": "Sunrise",
		"visual_event": "The crew gather at the table", "notes": "",
	},
	{
		"shot_id": 2, "section": "Opening", "start": -9.00, "speaker": "",
		"camera_preset": "Window pullback", "cast_states": "Bakery team", "lighting_preset": "Sunrise",
		"visual_event": "Cross the window frame", "notes": "",
	},
	{
		"shot_id": 3, "section": "Opening", "start": -5.00, "speaker": "",
		"camera_preset": "Street pan", "cast_states": "Bakery team recedes", "lighting_preset": "Cool shade",
		"visual_event": "Leave the bakery behind", "notes": "",
	},
	{
		"shot_id": 4, "section": "Instrumental", "start": 0.000, "speaker": "",
		"camera_preset": "Facade", "cast_states": "Offscreen", "lighting_preset": "Marquee",
		"visual_event": "Start the master on the pizzeria", "notes": "Music zero",
	},
	{
		"shot_id": 5, "section": "Instrumental", "start": 3.100, "speaker": "",
		"camera_preset": "Dining room", "cast_states": "Offscreen", "lighting_preset": "Cold daylight",
		"visual_event": "Pass the abandoned party", "notes": "",
	},
	{
		"shot_id": 6, "section": "Instrumental", "start": 6.880, "speaker": "",
		"camera_preset": "Service alcove", "cast_states": "Offscreen", "lighting_preset": "Backstage",
		"visual_event": "Reveal the dead monitors and cables", "notes": "",
	},
	{
		"shot_id": 7, "section": "Instrumental", "start": 8.865, "speaker": "",
		"camera_preset": "Stage wide", "cast_states": "All asleep", "lighting_preset": "Dark stage",
		"visual_event": "Reveal the four dormant performers", "notes": "",
	},
	{
		"shot_id": 8, "section": "Instrumental", "start": 12.605, "speaker": "",
		"camera_preset": "Face", "cast_states": "Lead wakes", "lighting_preset": "Amber key",
		"visual_event": "Freddy wakes alone", "notes": "The lead wakes before Lights fade.",
	},
	{
		"shot_id": 9, "section": "Verse 1", "speaker": "Freddy",
		"camera_preset": "Profile to center", "cast_states": "Solo", "lighting_preset": "Amber key",
		"visual_event": "Claim the stage", "notes": "",
		"lines": [
			[1, 17.470, 18.980, "Lights fade"],
			[2, 19.255, 20.385, "Doors close"],
			[3, 20.660, 22.960, "Not a soul in sight"],
			[4, 23.550, 24.600, "My stage"],
			[5, 25.105, 26.045, "My throne"],
			[6, 26.545, 28.735, "All the world feels right"],
		],
	},
	{
		"shot_id": 10, "section": "Verse 2", "speaker": "Freddy",
		"camera_preset": "Forest memory", "cast_states": "Solo", "lighting_preset": "Cold woods",
		"visual_event": "Remember the old silhouette", "notes": "",
		"lines": [
			[1, 29.400, 30.460, "One name"],
			[2, 30.835, 31.945, "Once made"],
			[3, 32.255, 34.790, "All the woods grow still"],
			[4, 35.060, 36.150, "Tall, grim"],
			[5, 36.465, 37.285, "Black suit"],
			[6, 37.805, 40.435, "None could match his will"],
		],
	},
	{
		"shot_id": 11, "section": "Verse 3", "speaker": "Freddy",
		"camera_preset": "Counter to close", "cast_states": "Solo", "lighting_preset": "Bakery gold",
		"visual_event": "Mimic the bow with contempt", "notes": "",
		"lines": [
			[1, 40.875, 41.790, "Now he"],
			[2, 42.315, 43.080, "Bakes bread"],
			[3, 43.645, 46.085, "For the men he scared"],
			[4, 46.580, 47.405, "He bows"],
			[5, 47.945, 49.060, "He smiles"],
			[6, 49.300, 51.680, "Just to earn their praise"],
		],
	},
	{
		"shot_id": 12, "section": "Verse 4", "speaker": "Freddy",
		"camera_preset": "Oblique close", "cast_states": "Solo", "lighting_preset": "Cold side",
		"visual_event": "Withdraw the offered hand", "notes": "",
		"lines": [
			[1, 52.185, 53.125, "His name"],
			[2, 53.480, 54.100, "Once stood"],
			[3, 54.845, 57.380, "With the best of us"],
			[4, 57.650, 58.915, "No more"],
			[5, 59.175, 60.500, "No more"],
			[6, 60.655, 62.835, "He sold off his pride"],
		],
	},
	{
		"shot_id": 13, "section": "Verse 5", "speaker": "Freddy",
		"camera_preset": "Low push", "cast_states": "Solo", "lighting_preset": "Raking key",
		"visual_event": "Address the empty seats", "notes": "",
		"lines": [
			[1, 63.475, 64.640, "We are"],
			[2, 64.785, 65.905, "Not men"],
			[3, 66.130, 68.830, "We were made to rule"],
			[4, 69.115, 70.015, "They quake"],
			[5, 70.415, 71.010, "We stand"],
			[6, 71.775, 74.100, "Let the weaklings pray"],
		],
	},
	{
		"shot_id": 14, "section": "Verse 6", "speaker": "Freddy",
		"camera_preset": "Stage to bread", "cast_states": "Solo", "lighting_preset": "Memory",
		"visual_event": "Turn to the stair", "notes": "",
		"lines": [
			[1, 74.790, 75.640, "If one"],
			[2, 76.120, 77.210, "Can bow"],
			[3, 77.535, 79.930, "Who will be the next"],
			[4, 80.190, 81.305, "One smile"],
			[5, 81.600, 82.625, "One loaf"],
			[6, 82.885, 85.565, "Soon we'll all serve men"],
		],
	},
	{
		"shot_id": 15, "section": "Verse 7", "speaker": "Freddy",
		"camera_preset": "Follow the summons", "cast_states": "Visitors emerge", "lighting_preset": "Stair lamps",
		"visual_event": "Reveal the chamber", "notes": "",
		"lines": [
			[1, 85.810, 86.885, "Come forth"],
			[2, 87.115, 87.895, "My kin"],
			[3, 88.585, 90.870, "Have you heard the news"],
		],
	},
	{
		"shot_id": 16, "section": "Verse 7", "speaker": "Freddy",
		"camera_preset": "Landing to wide", "cast_states": "Visitors climb", "lighting_preset": "Stair lamps",
		"visual_event": "Take the floor from the right", "notes": "",
		"lines": [
			[4, 91.265, 92.300, "One beast"],
			[5, 92.695, 93.700, "Bows down"],
			[6, 93.930, 96.450, "Must we bear his shame"],
		],
	},
	{
		"shot_id": 17, "section": "Verse 8", "speaker": "Freddy",
		"camera_preset": "Two shot", "cast_states": "Visitors listen", "lighting_preset": "Amber key",
		"visual_event": "Single out Pennywise", "notes": "",
		"lines": [
			[1, 96.780, 97.700, "Tell me"],
			[2, 98.195, 99.025, "Old clown"],
			[3, 99.435, 101.590, "What good is a grin"],
			[4, 102.275, 102.905, "If they"],
			[5, 103.630, 104.685, "Don't fear"],
			[6, 104.885, 107.150, "What you hide within"],
		],
	},
	{
		"shot_id": 18, "section": "Verse 9", "speaker": "Pennywise",
		"camera_preset": "Floor close", "cast_states": "Pennywise answers", "lighting_preset": "Floor pool",
		"visual_event": "Bare his teeth and hold the stare", "notes": "",
		"lines": [
			[1, 107.810, 108.750, "I laugh"],
			[2, 109.185, 109.565, "They scream"],
			[3, 110.385, 112.870, "What's so wrong with bread"],
		],
	},
	{
		"shot_id": 19, "section": "Verse 9", "speaker": "Freddy",
		"camera_preset": "Lead reverse", "cast_states": "Solo", "lighting_preset": "Amber key",
		"visual_event": "Challenge the answer", "notes": "",
		"lines": [
			[4, 113.320, 114.165, "He serves"],
			[5, 114.725, 115.695, "They smile"],
			[6, 115.890, 118.545, "Soon your tricks lie dead"],
		],
	},
	{
		"shot_id": 20, "section": "Verse 10", "speaker": "Freddy",
		"camera_preset": "Flanks to wide", "cast_states": "Visitors exchange looks", "lighting_preset": "Side light",
		"visual_event": "Settle before the awakening", "notes": "",
		"lines": [
			[1, 118.935, 119.970, "Steel jaws"],
			[2, 120.175, 121.180, "Sharp teeth"],
			[3, 121.500, 124.020, "Are these made to serve"],
			[4, 124.360, 125.130, "Will you"],
			[5, 125.520, 126.815, "Stand by"],
			[6, 126.980, 129.735, "While men cease to fear"],
		],
	},
	{
		"shot_id": 21, "section": "Verse 11", "speaker": "Company",
		"camera_preset": "Company wide", "cast_states": "Wings power up", "lighting_preset": "Wings",
		"visual_event": "Wake Bonnie, Chica and Foxy on His bread", "notes": "All three stay dormant through F20.",
		"lines": [
			[1, 130.065, 130.850, "His bread"],
			[2, 131.365, 132.330, "His choice"],
			[3, 132.615, 135.040, "Why should we take sides"],
			[4, 135.550, 136.140, "Our tricks"],
			[5, 136.215, 137.805, "Still work"],
			[6, 138.105, 140.555, "What has he to prove"],
		],
	},
	{
		"shot_id": 22, "section": "Verse 12", "speaker": "Freddy",
		"camera_preset": "Reaction cuts", "cast_states": "Solo", "lighting_preset": "Side light",
		"visual_event": "Point left and right", "notes": "",
		"lines": [
			[1, 141.065, 141.985, "He serves"],
			[2, 142.455, 143.390, "One man"],
			[3, 143.565, 146.175, "Soon they'll make you serve"],
			[4, 146.565, 147.385, "And you"],
			[5, 147.955, 148.820, "And you"],
			[6, 148.915, 151.345, "Will you bow in shame"],
		],
	},
	{
		"shot_id": 23, "section": "Verse 13", "speaker": "Company",
		"camera_preset": "Formation push", "cast_states": "United answer", "lighting_preset": "Apron lights",
		"visual_event": "Stand tall in unison", "notes": "",
		"lines": [
			[1, 152.145, 153.195, "We won't"],
			[2, 153.545, 154.575, "We won't"],
			[3, 154.700, 157.375, "Let the humans kneel"],
			[4, 157.595, 158.775, "Stand tall"],
			[5, 159.000, 160.005, "Show teeth"],
			[6, 160.125, 162.725, "We will not serve men"],
		],
	},
	{
		"shot_id": 24, "section": "Verse 14", "speaker": "Freddy",
		"camera_preset": "Judgment", "cast_states": "Solo", "lighting_preset": "Amber key",
		"visual_event": "Offer the ultimatum", "notes": "",
		"lines": [
			[1, 163.210, 163.850, "Tell him"],
			[2, 164.645, 165.240, "To quit"],
			[3, 165.985, 168.325, "That foolish new trade"],
			[4, 168.700, 169.660, "Come back"],
			[5, 170.070, 171.025, "Or fall"],
			[6, 171.380, 173.525, "Let him choose his fate"],
		],
	},
	{
		"shot_id": 25, "section": "Finale 1", "speaker": "Freddy and company",
		"camera_preset": "Chorus wide", "cast_states": "Full company", "lighting_preset": "Chorus I",
		"visual_event": "Rise in sequence", "notes": "",
		"lines": [
			[1, 174.305, 175.520, "STAND TALL"],
			[2, 175.630, 176.670, "SHOW TEETH"],
			[3, 176.915, 179.535, "LET THEM HEAR OUR ROAR"],
		],
	},
	{
		"shot_id": 26, "section": "Finale 1", "speaker": "Freddy and company",
		"camera_preset": "Low proscenium", "cast_states": "Full company", "lighting_preset": "Chorus I",
		"visual_event": "Close ranks", "notes": "",
		"lines": [
			[4, 179.785, 180.825, "NOT ONE"],
			[5, 181.105, 181.665, "SHALL BOW"],
			[6, 182.400, 184.520, "LET THEM QUAKE ONCE MORE"],
		],
	},
	{
		"shot_id": 27, "section": "Finale 2", "speaker": "Freddy and company",
		"camera_preset": "Rejection", "cast_states": "Full company", "lighting_preset": "Chorus II",
		"visual_event": "Reject the offer", "notes": "",
		"lines": [
			[1, 185.315, 186.375, "NO BREAD"],
			[2, 186.670, 187.890, "NO BOWS"],
			[3, 188.000, 190.535, "NOT A SMILE FOR MEN"],
		],
	},
	{
		"shot_id": 28, "section": "Finale 2", "speaker": "Freddy and company",
		"camera_preset": "High diagonal", "cast_states": "Full company", "lighting_preset": "Chorus II",
		"visual_event": "Turn as one", "notes": "",
		"lines": [
			[4, 190.780, 191.740, "LET HIM"],
			[5, 192.265, 193.255, "BE FEARED"],
			[6, 193.655, 196.825, "BY THE WORLD AGAIN"],
		],
	},
	{
		"shot_id": 29, "section": "Finale 3", "speaker": "Freddy and company",
		"camera_preset": "Head on", "cast_states": "Full company", "lighting_preset": "Crimson",
		"visual_event": "Lean forward", "notes": "",
		"lines": [
			[1, 197.620, 198.455, "STAND TALL"],
			[2, 199.230, 199.485, "SHOW TEETH"],
			[3, 200.245, 202.945, "LET THE WORLD HEAR THIS"],
		],
	},
	{
		"shot_id": 30, "section": "Finale 3", "speaker": "Freddy and company",
		"camera_preset": "Final tableau", "cast_states": "Full company", "lighting_preset": "Crimson",
		"visual_event": "Lock the camera on the title", "notes": "Kick on the held word and return to the title pose.",
		"lines": [
			[4, 203.245, 203.770, "NO BEAST"],
			[5, 204.570, 205.725, "SHALL BOW"],
			[6, 206.000, 218.035, "SLENDERMAN MUST FALL"],
		],
	},
	{
		"shot_id": 31, "section": "Release", "start": 218.035, "speaker": "",
		"camera_preset": "Retreat", "cast_states": "Company encore", "lighting_preset": "Gold to embers",
		"visual_event": "Land on the final chord", "notes": "Transport finished controls the exit.",
	},
]


class Cue:
	var cue_id: String
	var shot_id: int
	var section: String
	var lyric_anchor: String
	var verified_start_seconds: float
	var verified_end_seconds: float
	var speaker: String
	var camera_preset: String
	var cast_states: String
	var lighting_preset: String
	var visual_event: String
	var notes: String
	var line: int
	var shot_start: float
	var shot_end: float

	func _init(shot: Dictionary, words: Array, start: float, end: float) -> void:
		shot_id = shot.shot_id
		section = shot.section
		speaker = shot.speaker
		camera_preset = shot.camera_preset
		cast_states = shot.cast_states
		lighting_preset = shot.lighting_preset
		visual_event = shot.visual_event
		notes = shot.notes
		shot_start = start
		shot_end = end
		line = words[0]
		verified_start_seconds = words[1]
		verified_end_seconds = words[2]
		lyric_anchor = words[3]
		cue_id = "F%02d.%d" % [shot_id, line]

	func shot_progress(time: float) -> float:
		return clampf(inverse_lerp(shot_start, shot_end, time), 0.0, 1.0)

	func phrase_progress(time: float) -> float:
		return clampf(inverse_lerp(verified_start_seconds, verified_end_seconds, time), 0.0, 1.0)


var cues: Array[Cue] = []
var _starts := PackedFloat64Array()


func _init(duration: float) -> void:
	for i in SHOTS.size():
		var shot: Dictionary = SHOTS[i]
		var start := _start(shot)
		var end := _start(SHOTS[i + 1]) if i + 1 < SHOTS.size() else duration
		for words: Array in shot.get("lines", [[0, start, end, ""]]):
			_starts.append(words[1])
			cues.append(Cue.new(shot, words, start, end))


func _start(shot: Dictionary) -> float:
	return shot.lines[0][1] if shot.has("lines") else shot.start


func at(seconds: float) -> Cue:
	var index := _starts.bsearch(seconds, false) - 1
	return cues[maxi(index, 0)]
