extends RefCounted

const FIRST_CODA := 28

# Speaker, caption and playback gain in dB.
const LINES := [
	# PRE01
	["Eli", "Mind if I join you?", -0.2],
	["Slenderman", "Not at all, lad.", -0.8],
	["Eli", "It's nice out here.", 2.4],
	["Slenderman", "It is. Quite a bit cooler than the oven.", 0.0],
	# PRE02
	["Eli", "Can I ask you something?", 4.2],
	["Slenderman", "Certainly.", -0.3],
	["Eli", "When I first started here, you told me you used to live in the woods.", 3.1],
	["Slenderman", "Yes.", 9.0],
	["Eli", "And that you'd done terrible things.", 4.2],
	["Slenderman", "I had.", 1.4],
	["Eli", "I wanted to ask you about it then, but I didn't really know you.", 2.3],
	["Eli", "Was it really as bad as people say?", 6.7],
	["Slenderman", "Yes, Eli.", 0.9],
	["Slenderman", "Some of it worse.", 1.2],
	# PRE03
	["Eli", "Why did you do it?", 7.5],
	["Slenderman", "I liked being feared.", 0.1],
	["Slenderman", "I thought it made me something greater than the people who feared me. I took a great deal of pride in that.", 0.9],
	["Eli", "Even when you knew what you were doing?", 1.4],
	["Slenderman", "Especially then.", 2.1],
	["Slenderman", "That's the part I find hardest to tell you. I knew they were people.", 1.1],
	# PRE04
	["Eli", "What made you stop?", 7.0],
	["Slenderman", "There came a time when I could no longer pretend that what I'd done was something to be proud of.", 0.2],
	["Slenderman", "It was a long time before I had the courage to knock on Mrs. Bell's door.", 1.7],
	["Eli", "And she gave you a job.", 6.5],
	["Slenderman", "A broom, at first.", 5.6],
	["Eli", "Do you still think about those people?", 4.3],
	["Slenderman", "Every day.", 0.5],
	["Slenderman", "Quite often at night.", 2.2],
	# POST01
	["Eli", "I don't know what to say.", 3.4],
	["Slenderman", "There's no need to say anything, lad.", 0.2],
	["Eli", "I'm sorry for those people.", 3.4],
	["Slenderman", "So am I.", 2.3],
	["Eli", "I'm glad you told me.", 7.4],
	["Slenderman", "Thank you.", 8.9],
	# POST02
	["Slenderman", "We ought to get back.", 7.6],
	["Eli", "Yeah.", 9.0],
	["Eli", "Want me to check the next batch?", 1.3],
	["Slenderman", "I'd appreciate that.", 1.8],
]

enum { TRAY = -7, ARRIVAL, JOIN, RISE, SILENCE, CLATTER, EXIT }

const ACTION_TIME := {
	TRAY: 4.05, ARRIVAL: 6.4, JOIN: 2.9, RISE: 4.9,
	SILENCE: 1.8, CLATTER: 3.1, EXIT: 7.3,
}
const PAUSES := {3: 1.8, 8: 0.9, 11: 1.55, 14: 2.2, 15: 1.1, 19: 1.8, 25: 1.4, 26: 1.1, 31: 2.0}


static func following(cue: int) -> int:
	match cue:
		TRAY: return ARRIVAL
		ARRIVAL: return 0
		1: return JOIN
		JOIN: return 2
		27: return RISE
		SILENCE: return FIRST_CODA
		33: return CLATTER
		CLATTER: return 34
		37: return EXIT
	return cue + 1
