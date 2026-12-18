extends RefCounted

const Ensemble := preload("res://scripts/gameplay/bakery/ensemble.gd")
const Worker := preload("res://scripts/gameplay/bakery/worker.gd")
const Shop := preload("res://scripts/gameplay/bakery/bakery.gd")
const Kit := preload("res://scripts/gameplay/passage/facets.gd")

var shop: Shop
var beat: float
var hit: float
var lift: float
var rock: float
var drive: float


func _init(workplace: Shop) -> void:
	shop = workplace
	var whisk := Kit.new()
	whisk.box(Vector3(0, 0.337, 0), Vector3(0.048, 0.296, 0.045), Color("#883b24"), Kit.WOOD)
	for i in 5:
		var angle := TAU * i / 5
		var radial := Vector3(cos(angle), 0, sin(angle)) * 0.044
		for end: float in [-1, 1]:
			whisk.box(radial + Vector3.UP * (0.108 + 0.05 * end), Vector3(0.015, 0.14, 0.016),
				Color("#e7cf9f"), Kit.PLAIN, Vector3(0, -angle, 0.62 * end))
	shop.props["whisk"] = whisk.build(shop)
	var stamp := Kit.new()
	stamp.box(Vector3.ZERO, Vector3(0.11, 0.039, 0.076), Color("#812a21"), Kit.WOOD)
	stamp.lathe(Vector3.ZERO, [Vector3(0.02, 0.038, 0.038), Vector3(0.115, 0.019, 0.019),
		Vector3(0.181, 0.06, 0.06)], 8, Color("#4e2821"), Kit.WOOD)
	shop.props["stamp"] = stamp.build(shop)


func count(at: float) -> void:
	beat = at
	# Wind up for most of the beat. Strike in the last eighth of a second.
	var phase := fposmod(beat, 1.0)
	lift = smoothstep(0.07, 0.66, phase) - smoothstep(0.73, 1.0, phase)
	hit = 1.0 - smoothstep(0.06, 0.46, phase) + smoothstep(0.76, 1.0, phase)
	var side := 1.0 if floori(beat) % 2 == 0 else -1.0
	rock = side * (1.0 - 2.0 * smoothstep(0.16, 0.9, phase))
	drive = 0.83 + 0.2 * smoothstep(6, 228, beat) + 0.24 * smoothstep(437, 449, beat)
	drive += 0.18 * maxf(cos(PI * 0.5 * beat), 0.0) * hit


func perform(player: Ensemble, role: String, action: String) -> void:
	var actor := player.actor
	var mirror := -1.0 if role in ["eli", "tomas", "ruth"] else 1.0
	var twist := mirror * rock * drive
	var open := action in ["cheer", "present", "wave", "point"]
	var loading := action in ["knead", "fold", "roll", "pack", "stir", "pour", "check"]
	var bow := 6.0 + (12 * hit - 11 * lift) * drive
	if loading and actor.tall:
		bow += 12.0
	if open:
		bow = 7 * lift - 12 * hit
	_step(actor, mirror)
	actor.chest.rotation_degrees = Vector3(bow, (13 if loading else 19) * twist, -11 * twist)
	actor.head.rotation_degrees.x = (9 if loading else -5) + 5 * hit - 12 * lift
	actor.head.rotation_degrees.z = 8 * twist
	if not actor.tall:
		if role != "eli":
			player.close_eyes(lift > 0.86 and role != "ruth")
		actor._eyes.scale.y *= 1.0 - 0.44 * hit
	if open:
		_punch(actor, role, twist)
	elif action in ["knead", "roll", "fold"] or (role == "eli" and action == "pack"):
		_knead(actor, action, mirror)
	elif role == "june" and action == "pack":
		_pack(actor)
	elif role == "ruth" and action == "check":
		_stamp(actor)
	else:
		# The handoff replaces one or both targets once the tray is positioned.
		var a := actor.left.position - actor.left.basis.y * 0.067
		var b := actor.right.position - actor.right.basis.y * 0.067
		if action in ["hold", "tray", "check"]:
			a += Vector3(-0.12 * lift, 0.18 + 0.39 * maxf(-twist, 0), 0)
			b += Vector3(0.12 * lift, 0.18 + 0.39 * maxf(twist, 0), 0)
		actor.hands(a, b)


func _step(actor: Worker, mirror: float) -> void:
	var hips := Vector3(0.105 * mirror * rock, -0.106 * hit * drive, -0.051 * hit)
	actor.chest.position += hips
	actor._skirt.position += hips
	for i in 2:
		var leg := actor._limbs[i]
		var side := i * 2.0 - 1.0
		var knee := lift if (floori(beat) + i) % 2 == 0 else 0.0
		var foot := Vector3(side * (0.208 + 0.099 * knee), 0.105 + knee * 0.181, 0.04 * side + 0.16 * knee)
		leg.shoe.position = foot
		leg.shoe.rotation.y = side * (0.18 + 0.34 * knee)
		actor._bend(leg.thigh, leg.shin, actor.chest.position + Vector3.RIGHT * side * 0.114,
			foot, Vector3(side * 0.44, 0, 1), 0.614 if actor.tall else 0.389)


func _punch(actor: Worker, role: String, twist: float) -> void:
	var up := Vector3(0, 0.43 * hit * drive, 0)
	var sweep := Vector3(0.13 * twist, 0.25 * twist, 0.11 * lift)
	var a := Vector3(-0.49, 1.33, 0.3)
	var b := Vector3(0.49, 1.33, 0.3)
	match role:
		"slender":
			a = Vector3(-0.92, 1.92, 0.43) + up * 1.26 - sweep * 1.55
			b = Vector3(0.89, 2.03, 0.44) + up * 1.31 + sweep * 1.55
		"nora":
			a += up - sweep
			b = Vector3(-0.05, 1.26, 0.37) + up * 0.39
		"ruth":
			a = Vector3(-0.41, 0.98, 0.18)
			b += up + sweep + Vector3(0.1, 0.1, 0.11)
		"tomas":
			a += Vector3(-0.17, 0.12, 0) + up - sweep
			b += Vector3(0.17, 0.12, 0) + up + sweep
		"ben":
			a += up - sweep
			b += Vector3(-0.22 * lift, -0.22, 0.04) + sweep
		_:
			a += up - sweep
			b += up + sweep
	actor.hands(a, b)


func _knead(actor: Worker, action: String, mirror: float) -> void:
	var spread := 0.115 + (0.106 if action == "roll" else 0.041) * lift
	var throw := 0.48 if actor.tall else 0.32
	var hand := Vector3(0.057 * rock, 1.051 + lift * throw, 0.57 - 0.23 * lift)
	var split := Vector3(spread, 0.14 * lift * mirror * rock, 0.037 * rock)
	if action == "fold":
		hand.y += 0.142 * lift
		hand.x -= 0.136 * lift
	actor.hands(hand - split, hand + split)


func _stamp(actor: Worker) -> void:
	var ticket := Vector3(-0.094, 1.17 + 0.08 * lift, 0.41)
	var tool := ticket + Vector3(0.06 + 0.28 * lift, 0.031 + 0.51 * lift, 0.031)
	shop.prop("slip_dance", "ticket", actor.to_global(ticket), Vector3(4, 9, 0), 1.62)
	shop.prop("stamp", "", actor.to_global(tool), Vector3(0, 0, -19 * lift))
	actor.hands(ticket - Vector3(0.11, 0.03, 0.02), tool + Vector3(0, 0.107, 0))


func _pack(actor: Worker) -> void:
	var bag := Vector3(-0.054, 0.89 + 0.067 * lift, 0.41)
	var loaf := bag + Vector3(0.41 * lift, 0.32 + 0.14 * lift, 0.035)
	shop.prop("open_bag", "bag", actor.to_global(bag), actor.rotation_degrees)
	shop.prop("packed_loaf", "loaf", actor.to_global(loaf), Vector3(6, 0, 64 - 49 * lift), 0.69)
	actor.hands(bag + Vector3(-0.12, 0.28, 0.02), loaf + Vector3(0.095, 0.07, 0.007))


func whisk(actor: Worker, bowl: Vector3) -> void:
	var spin := beat * TAU
	var tip := bowl + Vector3(0.078 * sin(spin), 0.184, 0.076 * cos(spin))
	var handle := shop.prop("whisk", "", tip, Vector3(17 * cos(spin), 0, -27 * sin(spin)))
	actor.hands(actor.to_local(bowl + Vector3(-0.177, 0.14, 0)), actor.to_local(handle.to_global(Vector3.UP * 0.33)))
