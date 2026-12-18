extends RefCounted

const RETURN := 13
const DEPARTURE := 23
const DURATIONS := [
	8.5, 3.3, 2.12, 1.82, 2.34, 1.52, 2.2, 2.23, 2.7, 2.13, 1.68, 2.12, 2.05,
	3.2, 2.9, 2.62, 2.2, 2.0, 2.03, 2.75, 1.74, 2.95, 2.07, 9.0,
]
const TAKES := "res://assets/audio/dialogue/march/"
const LINES := {
	1: ["Sergeant", "Sir. The town's in a bad way.", preload(TAKES + "pre01_sergeant.mp3"), 4.2],
	2: ["Officer", "I can see that.", preload(TAKES + "pre02_officer.mp3"), 5.4],
	3: ["Sergeant", "The people?", preload(TAKES + "pre03_sergeant.mp3"), 4.8],
	4: ["Officer", "Get them somewhere safe.", preload(TAKES + "pre04_officer.mp3"), -0.8],
	5: ["Sergeant", "Yes, sir.", preload(TAKES + "pre05_sergeant.mp3"), 0.7],
	6: ["Officer", "And the beasts?", preload(TAKES + "pre06_officer.mp3"), -1.4],
	7: ["Sergeant", "Still here, sir.", preload(TAKES + "pre07_sergeant.mp3"), 1.6],
	8: ["Officer", "Not for long.", preload(TAKES + "pre08_officer.mp3"), 6.2],
	9: ["Sergeant", "The men are ready.", preload(TAKES + "pre09_sergeant.mp3"), -2.7],
	10: ["Officer", "Good.", preload(TAKES + "pre10_officer.mp3"), 2.2],
	11: ["Officer", "Stay with me, men.", preload(TAKES + "pre11_officer.mp3"), 0.1],
	12: ["Ranks", "Yes, sir!", preload(TAKES + "pre12_ranks.mp3"), 1.0],
	14: ["Sergeant", "Sir. The street's clear.", preload(TAKES + "post14_sergeant.mp3"), 1.8],
	15: ["Officer", "Good.", preload(TAKES + "post15_officer.mp3"), 12.8],
	16: ["Shopkeeper", "Thank you.", preload(TAKES + "post16_shopkeeper.mp3"), -1.7],
	17: ["Officer", "You're welcome.", preload(TAKES + "post17_officer.mp3"), 12.0],
	18: ["Sergeant", "What now, sir?", preload(TAKES + "post18_sergeant.mp3"), 1.5],
	19: ["Officer", "There'll be work elsewhere.", preload(TAKES + "post19_officer.mp3"), -0.1],
	20: ["Sergeant", "Yes, sir.", preload(TAKES + "post20_sergeant.mp3"), 3.2],
	21: ["Officer", "Let the people get home.", preload(TAKES + "post21_officer.mp3"), 7.7],
	22: ["Officer", "Come on, men.", preload(TAKES + "post22_officer.mp3"), -2.5],
}
const LEVELS := {
	1: "001478699755644321111100003610868879997998731068898544678865443100",
	2: "0001335743656997798354343223221111000000",
	3: "001234741285796169975221110000",
	4: "01115992189653239756874333337541111000000000",
	5: "000289944448633211000000",
	6: "00033433632116999942212222100000",
	7: "0000245459999657996543355344443211000000",
	8: "0111237877998566356677568987666544465321100000",
	9: "00013323489876997875459842211111000000",
	10: "0000235899431211000000",
	11: "00122208998689822457434787643211000000",
	12: "0011257987432378998876544321100000000000",
	14: "0014599644432111000000166642698465347985334311000000",
	15: "00000758997656332211110000",
	16: "0012222899985356564332111110000000",
	17: "001124798659974195432211000000",
	18: "002233479615899987434549987421100000",
	19: "001247693455479951346643321222221110000000",
	20: "00038997766555443321100000",
	21: "00114899811881466972656246754555654433211211111000",
	22: "00037879997622368773332110000000",
}


static func clock(cue: int, seconds: float) -> float:
	for i in range(RETURN if cue >= RETURN else 0, cue):
		seconds += DURATIONS[i]
	return seconds


static func progress(cue: int, seconds: float) -> float:
	var last := DEPARTURE if cue >= RETURN else RETURN - 1
	return clock(cue, seconds) / clock(last, DURATIONS[last])


static func mouth(cue: int, seconds: float) -> float:
	if not LEVELS.has(cue):
		return 0.0
	var samples: String = LEVELS[cue]
	var frame := seconds * 25.0
	var i := floori(frame)
	if i + 1 >= samples.length():
		return 0.0
	return (lerpf(samples.unicode_at(i), samples.unicode_at(i + 1), frame - i) - 48) / 9.0
