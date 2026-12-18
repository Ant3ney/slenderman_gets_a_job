extends RefCounted

const TAKES := "res://assets/audio/dialogue/night/"
const ACTIONS := {
	-2: [2, "Walk to the lantern"],
	-10: [3, "Look at Freddy"],
	20: [2, "Walk to the street"],
}
const DURATIONS := {
	-1: 2.4, -2: 4.0, -3: 1.9, -4: 2.05, -5: 2.85, -6: 3.1, -7: 4.2,
	-8: 2.15, -9: 2.7, -10: 1.55, -11: 2.55, -12: 1.85, -13: 1.9,
	15: 2.6, 16: 2.35, 17: 4.4, 18: 2.75, 19: 2.4, 20: 10.4, 21: 3.6,
}
const LINES := {
	-4: ["Freddy", "Forgive me, sir.", preload(TAKES + "pre04_freddy.mp3"), 3.8],
	-5: ["Freddy", "I hope I'm not troubling you.", preload(TAKES + "pre05_freddy.mp3"), 2.0],
	-6: ["Accuser", "I'd rather be alone.", preload(TAKES + "pre06_accuser.mp3"), 4.8],
	-7: ["Freddy", "Of course. I only wished to express my sympathy.", preload(TAKES + "pre07_freddy.mp3"), 5.2],
	-8: ["Accuser", "Sympathy?", preload(TAKES + "pre08_accuser.mp3"), 5.1],
	-9: ["Freddy", "For what you've suffered.", preload(TAKES + "pre09_freddy.mp3"), 8.1],
	-11: ["Accuser", "You know him?", preload(TAKES + "pre11_accuser.mp3"), 3.1],
	-12: ["Freddy", "Quite well.", preload(TAKES + "pre12_freddy.mp3"), 3.2],
	16: ["Accuser", "What have I done?", preload(TAKES + "post16_accuser.mp3"), 7.7],
	18: ["Accuser", "I knew it was wrong.", preload(TAKES + "post18_accuser.mp3"), 5.4],
}
const LEVELS := {
	-4: "000000256469986677764100002333676420000000000",
	-5: "000014788764212233566436899999741123466455554455664200000000000",
	-6: "002578776654433346776568999999979999878999999887542100000000000",
	-7: "000012445667765322221110000000000000000037999999998789843224466333126654433343444444642111110000000",
	-8: "000000357788899889524898742100000000000",
	-9: "0000124799999999889865578777755666667421000000000",
	-11: "000002346899997777766689886410000000000",
	-12: "000013457986543577433210000000000",
	16: "000000012479876667788620025689998763210000000",
	18: "0000012566568999999973246776678888754210000000000",
}


static func mouth(cue: int, seconds: float) -> float:
	if not LEVELS.has(cue):
		return 0.0
	var samples: String = LEVELS[cue]
	var frame := seconds * 25.0
	var i := floori(frame)
	if i + 1 >= samples.length():
		return 0.0
	return (lerpf(samples.unicode_at(i), samples.unicode_at(i + 1), frame - i) - 48) / 9.0
