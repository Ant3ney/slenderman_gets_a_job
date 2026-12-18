extends RefCounted

const Kit := preload("res://scripts/gameplay/passage/baker.gd")
const SEAT := Vector3(-2.06, 0, 0.66)
const NEAR := Vector3(-2.06, 0, 0.51)
const ELI := Vector3(-2.06, 0, -0.68)
const MARK := Vector3(-0.11, 0, 0.77)
const EDGE := Vector3(0.38, 0, 0.34)
const WINDOW := Vector3(-1.29, 0, 1.92)
const LISTEN := Vector3(-0.71, 0, 0.03)
const REST := Vector3.ZERO
const CLASP := Vector3(-1, 0, 0)
const OPEN := Vector3(0.84, 0.28, 0.86)
const VOW := Vector3(1, 0.62, 1)
const LAP := Vector3(0, 0.015, 0.95)
const RISE := Vector3(-1.53, 0, 0.66)

# Time, mark, facing, seated fraction, torso inclination, head turn, bow,
# hands (spread, height, palm rotation), mug. Shots and poses are independent.
const POSES := [
	[0.0, MARK, 7, 0, 5, -18, 23, REST, 0],
	[5.8, MARK, 7, 0, 4, -18, 22, REST, 0],
	[10.1, MARK, -8, 0, 2, -50, -2, REST, 0],
	[15.4, MARK, -8, 0, 2, -50, -2, REST, 0],
	[22.0, MARK, 1, 0, 6, -6, 19, REST, 0],
	[26.8, MARK, -6, 0, 3, -24, 4, REST, 0],
	[29.7, MARK, -6, 0, 4, -18, 12, REST, 0],
	[32.1, MARK, -6, 0, 9, 4, 26, CLASP, 0],
	[35.1, MARK, -6, 0, 9, 4, 26, CLASP, 0],
	[40.1, MARK, 28, 0, 0, 30, -6, REST, 0],
	[45.2, MARK, 28, 0, 0, 30, -6, REST, 0],
	[51.6, MARK, 7, 0, 2, 19, 2, REST, 0],
	[55.7, MARK, 7, 0, 2, 19, 2, REST, 0],
	[60.3, MARK, 8, 0, 5, 22, 24, OPEN, 0],
	[63.5, MARK, 8, 0, 5, 22, 24, OPEN, 0],
	[66.6, MARK, -10, 0, 9, 11, 31, REST, 0],
	[71.6, MARK, -16, 0, 12, -17, 31, REST, 0],
	[77.8, MARK, -16, 0, 17, -17, 29, REST, 0],
	[81.5, MARK, -16, 0, 15, 11, 16, REST, 0],
	[84.9, MARK, 24, 0, 10, 26, 5, REST, 0],
	[87.9, EDGE, 109, 0, 9, 29, 18, REST, 0],
	[94.3, EDGE, 109, 0, 9, 29, 18, REST, 0],
	[98.2, EDGE, 36, 0, 5, -9, 21, REST, 0],
	[103.6, EDGE, 26, 0, 4, -18, 24, CLASP, 0],
	[106.1, EDGE, 26, 0, 4, -18, 24, CLASP, 0],
	[107.8, EDGE, 26, 0, 7, -18, 24, Vector3(-0.55, 0, 0), 0],
	[109.0, EDGE, 26, 0, 7, -18, 24, Vector3(-0.78, 0, 0), 0],
	[111.6, EDGE, 18, 0, 8, -21, 26, REST, 0],
	[113.9, EDGE, -59, 0, 8, -14, 22, REST, 0],
	[116.5, RISE, -51, 0, 6, 14, 11, REST, 0],
	[117.1, RISE, 78, 0, 15, 12, 14, REST, 0],
	[118.4, SEAT, 90, 1, 8, -8, 16, REST, 0],
	[121.8, SEAT, 90, 1, 5, -6, 13, LAP, 0],
	[124.9, SEAT, 90, 1, 5, -6, 13, LAP, 0],
	[128.5, SEAT, 90, 1, 14, -2, 28, LAP, 0],
	[132.4, SEAT, 90, 1, 7, 36, 15, REST, 0],
	[135.8, SEAT, 90, 1, 6, 32, 18, Vector3(0, 0.126, 0.5), 0],
	[139.9, SEAT, 90, 1, 11, 5, 31, REST, 0],
	[142.8, SEAT, 90, 1, 6, -47, -4, REST, 0],
	[144.3, RISE, 41, 0, 4, -29, 6, REST, 0],
	[147.5, WINDOW, -33, 0, 2, -19, 8, REST, 0],
	[152.4, WINDOW, -46, 0, 6, -17, 13, REST, 0],
	[157.7, WINDOW, -51, 0, 4, -12, 18, Vector3(-0.52, 0.13, 0.46), 0],
	[160.8, WINDOW, -55, 0, 3, -7, 18, OPEN, 0],
	[163.8, WINDOW, -55, 0, 3, -7, 18, OPEN, 0],
	[167.8, WINDOW, -51, 0, 9, 4, 17, REST, 0],
	[170.1, WINDOW, 43, 0, 8, 19, 17, REST, 0],
	[174.9, MARK, 67, 0, 4, 14, 14, REST, 0],
	[181.4, MARK, 62, 0, 1, -8, -3, REST, 0],
	[188.1, MARK, 62, 0, 1, -8, -3, REST, 0],
	[193.9, MARK, 14, 0, 10, -14, 29, REST, 0],
	[198.5, MARK, -9, 0, 4, -35, 8, REST, 0],
	[204.3, MARK, -9, 0, 4, -35, 8, REST, 0],
	[207.5, MARK, 8, 0, 0, 0, 1, REST, 0],
	[212.1, MARK, 8, 0, 0, 0, 1, Vector3(0.64, -0.05, 0.56), 0],
	[214.5, MARK, 8, 0, 0, 0, 1, Vector3(0.64, -0.05, 0.56), 0],
	[216.1, MARK, -106, 0, 4, -17, 10, REST, 0],
	[218.5, LISTEN, -118, 0, 15, 0, 19, REST, 0],
	[222.9, LISTEN, -118, 0, 24, -3, 14, REST, 0],
	[231.6, LISTEN, -118, 0, 22, -4, 14, REST, 0],
	[238.2, LISTEN, -118, 0, 17, -3, 17, REST, 0],
	[242.4, LISTEN, -106, 0, 19, 0, 29, REST, 0],
	[244.2, LISTEN, -58, 0, 14, 7, 20, REST, 0],
	[247.0, MARK, 13, 0, 1, 5, 3, REST, 0],
	[250.2, MARK, 13, 0, 1, 5, 3, REST, 0],
	[254.4, MARK, 13, 0, 0, 3, -4, OPEN, 0],
	[260.6, MARK, 13, 0, 0, 3, -8, VOW, 0],
	[263.1, MARK, 13, 0, 0, 3, -8, VOW, 0],
	[266.1, MARK, -26, 0, 0, -23, 1, VOW, 0],
	[269.1, MARK, -26, 0, 0, -23, 1, REST, 0],
	[273.6, MARK, -26, 0, 0, -23, 1, REST, 0],
	[274.6, MARK, -84, 0, 4, -4, 8, REST, 0],
	[276.7, RISE, -93, 0, 7, 17, 21, REST, 0],
	[277.5, RISE, 78, 0, 13, 12, 18, REST, 0],
	[279.3, NEAR, 90, 1, 6, -9, 13, REST, 0],
	[280.9, NEAR, 90, 1, 9, 6, 21, REST, 0],
	[283.9, NEAR, 90, 1, 6, 4, 17, REST, 1],
	[289.6, NEAR, 90, 1, 11, 4, 24, Vector3(-0.68, 0, 0), 1],
	[302.0, NEAR, 90, 1, 11, 4, 24, Vector3(-0.68, 0, 0), 1],
	[306.4, NEAR, 90, 1, 8, 7, 20, REST, 1],
]

# The reduced-motion version holds one representative pose per setup.
const STILL := [3.0, 31.3, 41.0, 61.0, 89.0, 103.4, 118.4, 124.0, 133.0,
	159.9, 181.8, 198.5, 212.2, 222.0, 247.2, 259.0, 289.0, 305.9]


static func frame(singer: Kit, eli: Kit, t: float) -> void:
	var i := 1
	while i < POSES.size() - 1 and POSES[i][0] < t:
		i += 1
	var a: Array = POSES[i - 1]
	var b: Array = POSES[i]
	var u := smoothstep(a[0], b[0], t)
	var steps := Vector2.ZERO
	if a[1] != b[1] and a[3] == b[3]:
		steps = Kit.walk(u, roundf(a[1].distance_to(b[1]) / 0.78))
	singer.pose(a[1].lerp(b[1], u), lerpf(a[2], b[2], u), lerpf(a[3], b[3], u),
		lerpf(a[4], b[4], u), lerpf(a[5], b[5], u), lerpf(a[6], b[6], u),
		a[7].lerp(b[7], u), lerpf(a[8], b[8], u), steps, t, false, 0,
		(t > 55.7 and t < 66.6) or (t > 132.4 and t < 139.9))
	var together := smoothstep(112, 118, t) - smoothstep(141, 145, t) + smoothstep(273, 280, t)
	var glance := smoothstep(299.3, 301.2, t) - smoothstep(302.1, 304.6, t)
	var look_down := smoothstep(302.1, 305.6, t)
	eli.cup_rest.z = -0.08 * smoothstep(116.6, 118.1, t)
	var make_room := smoothstep(116.2, 116.8, t) - smoothstep(117.9, 118.4, t)
	eli.pose(ELI, 90, 1, 4, -29 - 9 * together - 5 * glance + 29 * look_down,
		-29 + 11 * together + 38 * look_down, REST,
		0.21 * make_room + smoothstep(280.0, 284.0, t), Vector2.ZERO, t)
