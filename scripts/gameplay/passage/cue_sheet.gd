extends RefCounted

# Seconds on the supplied stereo master. AR00 includes the wordless opening.
const RETURN_TO_BENCH := 117.05
const ORCHESTRAL_TAIL := 299.20
const LYRICS := [
	# AR01
	[23.77, 25.29, "How still the night"],
	[25.29, 27.60, "How soft the light"],
	[28.28, 29.69, "And yet I hear"],
	[29.69, 33.73, "The cries I thought I'd left behind"],
	# AR02
	[34.00, 36.61, "In those dark woods"],
	[37.05, 39.55, "They spoke my name"],
	[40.14, 41.61, "And at my step"],
	[41.61, 44.57, "The light would fail and hearts would quake"],
	# AR03
	[45.11, 49.84, "I watched the lamps go dark at once"],
	[50.62, 55.85, "Eight sheets of paper in the trees"],
	[56.45, 61.59, "Their voices died beneath the boughs"],
	[62.38, 66.78, "I mistook terror for respect"],
	# AR04
	[68.18, 73.40, "I took from them what was not mine"],
	[74.12, 79.03, "A life that could not be restored"],
	[79.95, 84.75, "And when the dawn broke through the mist"],
	[85.13, 97.77, "No one was there to call me home"],
	# AR05
	[97.77, 104.51, "The years went by and I grew still"],
	[105.18, 119.00, "Yet not one face would leave my mind"],
	# AR07
	[119.00, 120.49, "Those cries were real"],
	[120.49, 122.71, "Those lives were dear"],
	[123.43, 125.01, "Each had a name"],
	[125.01, 128.56, "Each left a place no one could fill"],
	# AR08
	[129.34, 131.89, "I cannot ask"],
	[132.29, 134.62, "That they forgive"],
	[135.36, 137.04, "Nor could I bear"],
	[137.04, 140.39, "To say that all my debts are paid"],
	# AR09
	[140.80, 146.08, "I see the folk who pass our door"],
	[146.66, 151.69, "Who come to buy their bread at dawn"],
	[152.41, 157.24, "The hands that once brought grief and pain"],
	[157.65, 163.13, "Now give a man his daily bread"],
	# AR10
	[163.75, 169.15, "But what is one small loaf of bread"],
	[169.91, 174.90, "Beside the lives I threw away"],
	[175.87, 180.89, "No act of mine can turn back time"],
	[181.82, 186.89, "Nor bring them home to those who wait"],
	# AR11
	[187.99, 193.06, "I know the past will not let go"],
	[194.05, 198.52, "And yet I must not turn from it"],
	# AR12
	[204.28, 205.80, "Look at me now"],
	[205.80, 207.85, "Still tall and gaunt"],
	[208.74, 210.38, "The same blank face"],
	[210.38, 213.85, "I shall not hide the things I've done"],
	# AR13
	[214.56, 216.84, "You sit with me"],
	[217.76, 220.17, "And do not run"],
	[220.92, 222.62, "Dear boy I hope"],
	[222.62, 226.05, "I never give you cause to fear"],
	# AR14
	[226.46, 231.66, "I will not ask you to forget"],
	[232.59, 237.27, "I will not claim the past is gone"],
	[238.42, 243.36, "The dead shall not come home again"],
	[244.01, 249.30, "Yet I can choose the path I take"],
	# AR15
	[250.22, 255.47, "THEN LET THESE HANDS THAT ONCE BROUGHT PAIN"],
	[256.69, 262.24, "GIVE BREAD TO THOSE WHO NEED IT MOST"],
	[263.08, 268.30, "AND LET ME MEET THE COMING DAWN"],
	[269.06, 273.52, "NOT AS THE BEAST I WAS BEFORE"],
	# AR16
	[277.58, 280.16, "No praise for me"],
	[281.03, 283.95, "No pardon sought"],
	[284.76, ORCHESTRAL_TAIL, "Just let me do what good I may"],
]

const STARTS := [0, 4, 8, 12, 16, 18, 22, 26, 30, 34, 36, 40, 44, 48, 52]


static func section(seconds: float) -> int:
	if seconds >= ORCHESTRAL_TAIL:
		return 17
	if seconds >= RETURN_TO_BENCH and seconds < LYRICS[18][0]:
		return 6
	for i in range(STARTS.size() - 1, -1, -1):
		if seconds >= LYRICS[STARTS[i]][0]:
			return i + 2 if i >= 5 else i + 1
	return 0


static func lyric(seconds: float) -> String:
	for line: Array in LYRICS:
		if seconds < line[0]:
			break
		if seconds < line[1]:
			return line[2]
	return ""
