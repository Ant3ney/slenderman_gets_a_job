extends RefCounted

# Each entry is a shot with its lyric onsets and releases in decoded master seconds.
# Negative times are the separately timed bakery opening. The last shot runs to EOF.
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
		"shot_id": 4, "section": "Instrumental", "start": 0.00, "speaker": "",
		"camera_preset": "Facade", "cast_states": "Offscreen", "lighting_preset": "Marquee",
		"visual_event": "Start the master on the pizzeria", "notes": "Music zero",
	},
	{
		"shot_id": 5, "section": "Instrumental", "start": 6.30, "speaker": "",
		"camera_preset": "Dining room", "cast_states": "Offscreen", "lighting_preset": "Cold daylight",
		"visual_event": "Pass the abandoned party", "notes": "",
	},
	{
		"shot_id": 6, "section": "Instrumental", "start": 12.77, "speaker": "",
		"camera_preset": "Service alcove", "cast_states": "Offscreen", "lighting_preset": "Backstage",
		"visual_event": "Reveal the dead monitors and cables", "notes": "",
	},
	{
		"shot_id": 7, "section": "Instrumental", "start": 19.34, "speaker": "",
		"camera_preset": "Stage wide", "cast_states": "All asleep", "lighting_preset": "Dark stage",
		"visual_event": "Reveal the four dormant performers", "notes": "",
	},
	{
		"shot_id": 8, "section": "Instrumental", "start": 26.30, "speaker": "",
		"camera_preset": "Face", "cast_states": "Lead wakes", "lighting_preset": "Amber key",
		"visual_event": "Freddy wakes alone", "notes": "The lead wakes before Lights fade.",
	},
	{
		"shot_id": 9, "section": "Verse 1", "speaker": "Freddy",
		"camera_preset": "Profile to center", "cast_states": "Solo", "lighting_preset": "Amber key",
		"visual_event": "Claim the stage", "notes": "",
		"lines": [
			[1, 35.24, 36.44, "Lights fade"],
			[2, 36.81, 37.80, "Doors close"],
			[3, 38.25, 40.48, "Not a soul in sight"],
			[4, 41.02, 42.25, "My stage"],
			[5, 42.59, 43.76, "My throne"],
			[6, 44.25, 46.43, "All the world feels right"],
		],
	},
	{
		"shot_id": 10, "section": "Verse 2", "speaker": "Freddy",
		"camera_preset": "Forest memory", "cast_states": "Solo", "lighting_preset": "Cold woods",
		"visual_event": "Remember the old silhouette", "notes": "",
		"lines": [
			[1, 47.13, 48.25, "One name"],
			[2, 48.68, 49.65, "Once made"],
			[3, 50.14, 52.38, "All the woods grow still"],
			[4, 53.04, 54.12, "Tall, grim"],
			[5, 54.42, 55.49, "Black suit"],
			[6, 55.94, 58.21, "None could match his will"],
		],
	},
	{
		"shot_id": 11, "section": "Verse 3", "speaker": "Freddy",
		"camera_preset": "Counter to close", "cast_states": "Solo", "lighting_preset": "Bakery gold",
		"visual_event": "Mimic the bow with contempt", "notes": "",
		"lines": [
			[1, 58.86, 59.92, "Now he"],
			[2, 60.39, 61.53, "Bakes bread"],
			[3, 61.91, 64.20, "For the men he scared"],
			[4, 64.73, 65.91, "He bows"],
			[5, 66.08, 67.26, "He smiles"],
			[6, 67.69, 70.11, "Just to earn their praise"],
		],
	},
	{
		"shot_id": 12, "section": "Verse 4", "speaker": "Freddy",
		"camera_preset": "Oblique close", "cast_states": "Solo", "lighting_preset": "Cold side",
		"visual_event": "Withdraw the offered hand", "notes": "",
		"lines": [
			[1, 70.58, 71.70, "His name"],
			[2, 71.97, 73.06, "Once stood"],
			[3, 73.50, 75.76, "With the best of us"],
			[4, 76.39, 77.62, "No more"],
			[5, 77.82, 78.97, "No more"],
			[6, 79.17, 81.77, "He sold off his pride"],
		],
	},
	{
		"shot_id": 13, "section": "Verse 5", "speaker": "Freddy",
		"camera_preset": "Low push", "cast_states": "Solo", "lighting_preset": "Raking key",
		"visual_event": "Address the empty seats", "notes": "",
		"lines": [
			[1, 82.07, 83.28, "We are"],
			[2, 83.40, 84.64, "Not men"],
			[3, 84.97, 87.62, "We were made to rule"],
			[4, 87.68, 88.69, "They quake"],
			[5, 89.07, 90.34, "We stand"],
			[6, 90.50, 92.86, "Let the weaklings pray"],
		],
	},
	{
		"shot_id": 14, "section": "Verse 6", "speaker": "Freddy",
		"camera_preset": "Stage to bread", "cast_states": "Solo", "lighting_preset": "Memory",
		"visual_event": "Turn to the stair", "notes": "",
		"lines": [
			[1, 93.32, 94.42, "If one"],
			[2, 94.73, 95.76, "Can bow"],
			[3, 96.05, 98.35, "Who will be the next"],
			[4, 98.98, 100.12, "One smile"],
			[5, 100.38, 101.65, "One loaf"],
			[6, 101.86, 104.45, "Soon we'll all serve men"],
		],
	},
	{
		"shot_id": 15, "section": "Verse 7", "speaker": "Freddy",
		"camera_preset": "Follow the summons", "cast_states": "Visitors emerge", "lighting_preset": "Stair lamps",
		"visual_event": "Reveal the chamber", "notes": "",
		"lines": [
			[1, 104.91, 105.95, "Come forth"],
			[2, 106.43, 107.28, "My kin"],
			[3, 107.89, 110.35, "Have you heard the news"],
		],
	},
	{
		"shot_id": 16, "section": "Verse 7", "speaker": "Freddy",
		"camera_preset": "Landing to wide", "cast_states": "Visitors climb", "lighting_preset": "Stair lamps",
		"visual_event": "Take the floor from the right", "notes": "",
		"lines": [
			[4, 110.71, 111.85, "One beast"],
			[5, 112.31, 113.61, "Bows down"],
			[6, 113.92, 116.25, "Must we bear his shame"],
		],
	},
	{
		"shot_id": 17, "section": "Verse 8", "speaker": "Freddy",
		"camera_preset": "Two shot", "cast_states": "Visitors listen", "lighting_preset": "Amber key",
		"visual_event": "Single out Pennywise", "notes": "",
		"lines": [
			[1, 116.88, 117.48, "Tell me"],
			[2, 118.23, 119.37, "Old clown"],
			[3, 119.72, 121.93, "What good is a grin"],
			[4, 122.54, 123.80, "If they"],
			[5, 123.98, 125.28, "Don't fear"],
			[6, 125.58, 127.71, "What you hide within"],
		],
	},
	{
		"shot_id": 18, "section": "Verse 9", "speaker": "Pennywise",
		"camera_preset": "Floor close", "cast_states": "Pennywise answers", "lighting_preset": "Floor pool",
		"visual_event": "Laugh and shrug", "notes": "",
		"lines": [
			[1, 128.81, 129.61, "I laugh"],
			[2, 130.11, 131.14, "They scream"],
			[3, 131.47, 133.59, "What's so wrong with bread"],
		],
	},
	{
		"shot_id": 19, "section": "Verse 9", "speaker": "Freddy",
		"camera_preset": "Lead reverse", "cast_states": "Solo", "lighting_preset": "Amber key",
		"visual_event": "Challenge the answer", "notes": "",
		"lines": [
			[4, 134.66, 135.69, "He serves"],
			[5, 135.98, 137.06, "They smile"],
			[6, 137.19, 139.40, "Soon your tricks lie dead"],
		],
	},
	{
		"shot_id": 20, "section": "Verse 10", "speaker": "Freddy",
		"camera_preset": "Flanks to wide", "cast_states": "Visitors exchange looks", "lighting_preset": "Side light",
		"visual_event": "Settle before the awakening", "notes": "",
		"lines": [
			[1, 139.90, 141.23, "Steel jaws"],
			[2, 141.55, 142.65, "Sharp teeth"],
			[3, 143.24, 145.44, "Are these made to serve"],
			[4, 145.97, 146.99, "Will you"],
			[5, 147.28, 148.60, "Stand by"],
			[6, 148.91, 151.05, "While men cease to fear"],
		],
	},
	{
		"shot_id": 21, "section": "Verse 11", "speaker": "Company",
		"camera_preset": "Company wide", "cast_states": "Wings power up", "lighting_preset": "Wings",
		"visual_event": "Wake Bonnie, Chica and Foxy on His bread", "notes": "All three stay dormant through F20.",
		"lines": [
			[1, 151.72, 152.53, "His bread"],
			[2, 153.08, 154.05, "His choice"],
			[3, 154.40, 156.65, "Why should we take sides"],
			[4, 157.16, 158.30, "Our tricks"],
			[5, 158.63, 159.79, "Still work"],
			[6, 160.05, 162.74, "What has he to prove"],
		],
	},
	{
		"shot_id": 22, "section": "Verse 12", "speaker": "Freddy",
		"camera_preset": "Reaction cuts", "cast_states": "Solo", "lighting_preset": "Side light",
		"visual_event": "Point left and right", "notes": "",
		"lines": [
			[1, 163.03, 164.09, "He serves"],
			[2, 164.38, 165.50, "One man"],
			[3, 165.70, 168.16, "Soon they'll make you serve"],
			[4, 168.52, 169.87, "And you"],
			[5, 169.97, 171.16, "And you"],
			[6, 171.31, 174.19, "Will you bow in shame"],
		],
	},
	{
		"shot_id": 23, "section": "Verse 13", "speaker": "Company",
		"camera_preset": "Formation push", "cast_states": "United answer", "lighting_preset": "Apron lights",
		"visual_event": "Stand tall in unison", "notes": "",
		"lines": [
			[1, 174.51, 175.38, "We won't"],
			[2, 175.89, 176.95, "We won't"],
			[3, 177.21, 179.61, "Let the humans kneel"],
			[4, 179.88, 181.17, "Stand tall"],
			[5, 181.33, 182.46, "Show teeth"],
			[6, 182.81, 185.32, "We will not serve men"],
		],
	},
	{
		"shot_id": 24, "section": "Verse 14", "speaker": "Freddy",
		"camera_preset": "Judgment", "cast_states": "Solo", "lighting_preset": "Amber key",
		"visual_event": "Offer the ultimatum", "notes": "",
		"lines": [
			[1, 185.90, 186.71, "Tell him"],
			[2, 187.29, 188.16, "To quit"],
			[3, 188.72, 190.83, "That foolish new trade"],
			[4, 191.45, 192.53, "Come back"],
			[5, 193.08, 194.31, "Or fall"],
			[6, 195.12, 197.92, "Let him choose his fate"],
		],
	},
	{
		"shot_id": 25, "section": "Finale 1", "speaker": "Freddy and company",
		"camera_preset": "Chorus wide", "cast_states": "Full company", "lighting_preset": "Chorus I",
		"visual_event": "Rise in sequence", "notes": "",
		"lines": [
			[1, 198.67, 200.16, "STAND TALL"],
			[2, 200.57, 201.69, "SHOW TEETH"],
			[3, 202.12, 204.56, "LET THEM HEAR OUR ROAR"],
		],
	},
	{
		"shot_id": 26, "section": "Finale 1", "speaker": "Freddy and company",
		"camera_preset": "Low proscenium", "cast_states": "Full company", "lighting_preset": "Chorus I",
		"visual_event": "Close ranks", "notes": "",
		"lines": [
			[4, 204.96, 205.99, "NOT ONE"],
			[5, 206.30, 207.54, "SHALL BOW"],
			[6, 207.86, 210.31, "LET THEM QUAKE ONCE MORE"],
		],
	},
	{
		"shot_id": 27, "section": "Finale 2", "speaker": "Freddy and company",
		"camera_preset": "Rejection", "cast_states": "Full company", "lighting_preset": "Chorus II",
		"visual_event": "Reject the offer", "notes": "",
		"lines": [
			[1, 210.60, 211.63, "NO BREAD"],
			[2, 211.99, 213.06, "NO BOWS"],
			[3, 213.37, 215.78, "NOT A SMILE FOR MEN"],
		],
	},
	{
		"shot_id": 28, "section": "Finale 2", "speaker": "Freddy and company",
		"camera_preset": "High diagonal", "cast_states": "Full company", "lighting_preset": "Chorus II",
		"visual_event": "Turn as one", "notes": "",
		"lines": [
			[4, 216.10, 217.39, "LET HIM"],
			[5, 217.64, 218.93, "BE FEARED"],
			[6, 219.00, 221.98, "BY THE WORLD AGAIN"],
		],
	},
	{
		"shot_id": 29, "section": "Finale 3", "speaker": "Freddy and company",
		"camera_preset": "Head on", "cast_states": "Full company", "lighting_preset": "Crimson",
		"visual_event": "Lean forward", "notes": "",
		"lines": [
			[1, 222.02, 223.24, "STAND TALL"],
			[2, 223.48, 224.72, "SHOW TEETH"],
			[3, 225.08, 227.53, "LET THE WORLD HEAR THIS"],
		],
	},
	{
		"shot_id": 30, "section": "Finale 3", "speaker": "Freddy and company",
		"camera_preset": "Final tableau", "cast_states": "Full company", "lighting_preset": "Crimson",
		"visual_event": "Lock on the title", "notes": "Hold through the sustained final word.",
		"lines": [
			[4, 228.25, 229.57, "NO BEAST"],
			[5, 229.94, 233.94, "SHALL BOW"],
			[6, 234.13, 243.82, "SLENDERMAN MUST FALL"],
		],
	},
	{
		"shot_id": 31, "section": "Release", "start": 243.82, "speaker": "",
		"camera_preset": "Retreat", "cast_states": "Company holds", "lighting_preset": "Embers",
		"visual_event": "Leave the threat unresolved", "notes": "Transport finished controls the exit.",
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
