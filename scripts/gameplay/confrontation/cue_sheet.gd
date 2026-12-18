extends RefCounted

# Stereo master seconds. Index 0 is IN00, then Q01 to Q28 in screenplay order.
# Odd phrases belong to the Accuser, even phrases to Slenderman.
const END := 247.52
const VOCAL_END := 214.85
# The orchestra continues after Q28 has reached the end of its pose.
const ACCUSER_REACTION := 224.615
const ELI_REACTION := 235.465
const STARTS := [
	0.0, 5.42, 17.92, 29.44, 41.765, 48.16, 60.245, 72.455,
	84.455, 90.615, 96.84, 103.725, 116.115, 120.92, 124.08, 127.38,
	130.57, 133.65, 137.025, 143.65, 157.175, 163.565, 169.84, 179.415,
	183.17, 186.21, 189.5, 193.3, 204.18,
]
const SECOND := [
	1.675, 11.655, 23.67, 36.38, 44.7, 54.18, 66.155, 78.78,
	87.64, 93.755, 100.025, 112.89, 119.34, 122.58, 125.71, 128.96,
	132.125, 135.35, 138.65, 150.8, 160.375, 166.79, 176.25, 181.47,
	184.79, 187.94, 191.15, 195.87, 211.3,
]
const ENDS := [
	[0.0, 0.0], [11.58, 16.77], [22.27, 27.94], [34.46, 40.15],
	[43.41, 46.58], [52.49, 58.32], [64.58, 70.93], [76.67, 83.2],
	[86.2, 89.24], [92.46, 95.94], [100.025, 101.86], [112.89, 114.97],
	[119.34, 120.92], [122.58, 124.08], [125.71, 127.38], [128.96, 130.57],
	[132.125, 133.6], [135.3, 137.025], [138.65, 140.59], [150.61, 154.34],
	[160.21, 163.43], [166.79, 169.48], [176.04, 179.415], [181.47, 183.17],
	[184.67, 186.21], [187.94, 189.5], [191.15, 193.14], [195.87, 200.82],
	[208.18, 214.85],
]
const LINES := [
	["", ""],
	["Do you know me", "From years ago?"],
	["I know your face", "I know that night."],
	["You left me there", "Out in the woods."],
	["I know I did", "I know I did."],
	["I lived that night", "No thanks to you."],
	["I'm glad you lived", "I'm glad you lived."],
	["But they did not", "The one I loved."],
	["I know that too", "I took their life."],
	["You heard me beg", "And heard them cry."],
	["I heard you beg", "I did not stop."],
	["Do you recall", "The one I loved?"],
	["I know their face", "I know their name."],
	["You took their life", "And left me there."],
	["I took their life", "I have no plea."],
	["Yet here you stand", "And sell your bread."],
	["I work each day", "To do some good."],
	["Some good for whom?", "What good for me?"],
	["I can't give back", "What you have lost."],
	["NOW LOOK AT ME", "AND RAISE YOUR HAND!"],
	["I will not strike", "I will not strike!"],
	["THEN SHOW ME RAGE", "LIKE ON THAT NIGHT!"],
	["I WILL NOT BE", "THAT MAN AGAIN!"],
	["YOU GET TO LIVE!", "YOU GET TO LIVE!"],
	["AND THEY DO NOT!", "AND THEY DO NOT!"],
	["I STILL GO HOME", "TO EMPTY ROOMS!"],
	["I WISH THAT I", "COULD BRING THEM HOME!"],
	["Then bring them home.", "Then bring them home."],
	["I wish I could.", "I am sorry."],
]


static func phrase(time: float) -> int:
	return maxi(0, STARTS.bsearch(time, false) - 1)


static func progress(time: float) -> float:
	var q := phrase(time)
	var middle: float = SECOND[q]
	if time < middle:
		return 0.5 * clampf(inverse_lerp(STARTS[q], middle, time), 0.0, 1.0)
	var finish: float = STARTS[q + 1] if q + 1 < STARTS.size() else VOCAL_END
	return 0.5 + 0.5 * clampf(inverse_lerp(middle, finish, time), 0.0, 1.0)
