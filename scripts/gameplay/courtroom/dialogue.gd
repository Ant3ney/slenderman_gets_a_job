extends RefCounted

const WINDOW := 11
const ACCUSATION := 16
const DEFENSE := 23
const POLICE := 30
const APRON := 41
const ESCORT := 42
const COURT := 43
const TAKES := "res://assets/audio/dialogue/courtroom/"
const DURATIONS := [
	4, 5.42, 2.7, 1.34, 2.54, 3.42, 3.66, 5.02, 2.22, 5.26,
	1.43, 1.7, 1.58, 6.06, 2.22, 3.02, 1.34, 3.42, 3.9, 4.06,
	3.66, 4.22, 2.22, 3.58, 1.9, 2.54, 2.62, 1.1, 3.1, 2.34,
	3.1, 1.58, 4.86, 2.46, 2.14, 5.58, 2.46, 2.22, 2.14, 1.26,
	1.62, 4.6, 7.8, 3.8, 5.1, 3.02, 2.49, 5.34, 5.82, 1.74,
	2.38, 1.25,
]
const LINES := {
	1: ["Tomas", "Slenderman? That's another batch done. Will you go home already?", preload(TAKES + "pre01_tomas.mp3"), 4.2],
	2: ["Ben", "You've been at this bench all night.", preload(TAKES + "pre02_ben.mp3"), 9.7],
	3: ["Slenderman", "One more.", preload(TAKES + "pre03_slenderman.mp3"), 9.0],
	4: ["Tomas", "You said that three batches ago!", preload(TAKES + "pre04_tomas.mp3"), 1.9],
	5: ["Ben", "We're all tired. Even the oven needs a rest.", preload(TAKES + "pre05_ben.mp3"), 5.1],
	6: ["Tomas", "Listen to us. There are monsters all over the streets.", preload(TAKES + "pre06_tomas.mp3"), -0.9],
	7: ["Ben", "We heard people screaming half the night. The soldiers have been out there clearing the town.", preload(TAKES + "pre07_ben.mp3"), 4.1],
	8: ["Tomas", "Forget the bread for once!", preload(TAKES + "pre08_tomas.mp3"), 0.2],
	9: ["Slenderman", "I have to do good. I have to bake this bread. I have to do good.", preload(TAKES + "pre09_slenderman.mp3"), 3.9],
	10: ["Eli", "Sir?", preload(TAKES + "pre10_eli.mp3"), 3.8],
	12: ["Slenderman", "What's going on?", preload(TAKES + "pre12_slenderman.mp3"), 2.2],
	13: ["Ruth", "The town was attacked last night. The soldiers have cleared most of it, but people are frightened.", preload(TAKES + "pre13_ruth.mp3"), 1.9],
	14: ["Tomas", "We've been trying to tell you!", preload(TAKES + "pre14_tomas.mp3"), 1.6],
	15: ["Ben", "Monsters. All over the town.", preload(TAKES + "pre15_ben.mp3"), 10.7],
	16: ["Citizen 1", "There he is!", preload(TAKES + "pre16_citizen_1.mp3"), -2.1],
	17: ["Citizen 2", "They said it was him! They said he led them!", preload(TAKES + "pre17_citizen_2.mp3"), 0.1],
	18: ["Citizen 3", "My brother's shop is gone. People are dead!", preload(TAKES + "pre18_citizen_3.mp3"), -1.1],
	19: ["Ruth", "Please. One at a time. You cannot come in here and...", preload(TAKES + "pre19_ruth.mp3"), -2.1],
	20: ["Citizen 1", "Don't tell us what we can do! Ask him what he's done!", preload(TAKES + "pre20_citizen_1.mp3"), -1.3],
	21: ["Slenderman", "I don't understand. I was here. I haven't left the bakery.", preload(TAKES + "pre21_slenderman.mp3"), 1.8],
	22: ["Citizen 2", "And we're meant to believe that?", preload(TAKES + "pre22_citizen_2.mp3"), 1.4],
	23: ["Eli", "Wait! He's been here the whole night. We saw him!", preload(TAKES + "pre23_eli.mp3"), -0.3],
	24: ["Citizen 1", "Stay out of it, boy.", preload(TAKES + "pre24_citizen_1.mp3"), -0.6],
	25: ["Eli", "No. You don't know him!", preload(TAKES + "pre25_eli.mp3"), -0.9],
	26: ["Slenderman", "Eli. Behind me, please.", preload(TAKES + "pre26_slenderman.mp3"), 1.4],
	27: ["Eli", "But...", preload(TAKES + "pre27_eli.mp3"), -0.7],
	28: ["Slenderman", "It's all right. You don't have to stand in front of me.", preload(TAKES + "pre28_slenderman.mp3"), 3.7],
	29: ["Slenderman", "I did not do this.", preload(TAKES + "pre29_slenderman.mp3"), 0.2],
	30: ["Police Officer", "Everybody, back from the door. Slenderman?", preload(TAKES + "pre30_police_officer.mp3"), -5.2],
	31: ["Slenderman", "Yes.", preload(TAKES + "pre31_slenderman.mp3"), 3.3],
	32: ["Police Officer", "We need you to come with us. The court is hearing evidence about last night's attacks.", preload(TAKES + "pre32_police_officer.mp3"), -1.7],
	33: ["Police Officer", "Your name has been given to us.", preload(TAKES + "pre33_police_officer.mp3"), -0.3],
	34: ["Slenderman", "Am I being accused of something?", preload(TAKES + "pre34_slenderman.mp3"), 1.0],
	35: ["Police Officer", "Yes. The proceedings will give you a chance to answer. For now, come along quietly.", preload(TAKES + "pre35_police_officer.mp3"), -2.6],
	36: ["Ruth", "Go. We'll take care of the bread.", preload(TAKES + "pre36_ruth.mp3"), -0.4],
	37: ["Ben", "And we'll tell them where you were.", preload(TAKES + "pre37_ben.mp3"), 1.9],
	38: ["Tomas", "They ought to hear us too!", preload(TAKES + "pre38_tomas.mp3"), -0.3],
	39: ["Eli", "I'm coming.", preload(TAKES + "pre39_eli.mp3"), -1.2],
	40: ["Slenderman", "Thank you.", preload(TAKES + "pre40_slenderman.mp3"), 11.1],
	43: ["Bailiff", "All rise.", preload(TAKES + "pre43_bailiff.mp3"), -3.7],
	44: ["Clerk", "The court is now hearing the allegations concerning the attacks upon this town last night.", preload(TAKES + "pre44_clerk.mp3"), 4.9],
	45: ["Clerk", "Witnesses will give their testimony under oath.", preload(TAKES + "pre45_clerk.mp3"), 5.1],
	46: ["Judge", "Thank you. Be seated.", preload(TAKES + "pre46_judge.mp3"), 3.3],
	47: ["Judge", "Before anybody gets carried away, we will hear what happened, what was seen,", preload(TAKES + "pre47_judge.mp3"), 2.4],
	48: ["Judge", "and what was merely said. Mr. Slenderman, you will have the opportunity to answer.", preload(TAKES + "pre48_judge.mp3"), 2.6],
	49: ["Slenderman", "Yes, Your Honour.", preload(TAKES + "pre49_slenderman.mp3"), 1.5],
	50: ["Judge", "Good. Then let's begin.", preload(TAKES + "pre50_judge.mp3"), 2.9],
}
const LEVELS := {
	1: "0000013454225789999999999999975332110000000000352366778999798743655426503655555321000000000000176696059655232789999998998788761000000",
	2: "00001223587412798998325886201589866530025556765555445432244210000",
	3: "0000000389744444444432110000000",
	4: "0013343332444224651000033478895438567235664566458765431000000",
	5: "00000379999997242433333332211100000000000246468887459944643333233322322223311000000",
	6: "00178973479747764433330000011104999999998752423875410577799974475564431389854022321000000",
	7: "003754377513350242344422224666553323446521004432332211210000000000000026333998647733632757750166203146555323031332210010000",
	8: "00005953006982029672188998621389766775223333100000000",
	9: "000047546985324612432003533434121000000000000000484346899431563278412577202455542100000000000002762257864315321465107454442210000",
	10: "000045555799998532110000000",
	12: "0002466983755989999978775432000000000",
	13: "00016317345666666446104434569204246653332555543331000000000000664349984465436311112679458799753354256421100000014101214204444311111465302443332000000",
	14: "00267512975345434677774692024239987966997753100000000",
	15: "0001388998974774644444796221110001111110158899999858628167476543222210000",
	16: "0014999988999889888621121000000",
	17: "00038643333399887447754311998965321000000008743333993632987543589833368532100000000",
	18: "00000002334000335225324544333330044342006634455443430000000000021280065698764014767887633310000",
	19: "00116876542111210000002336998555274540312554432210000000036212455679970024754665632577887785432200000",
	20: "00098731035597686326952683377524987997100000000176743043298777897686520058776431110000000",
	21: "0013467778777788655404667755431000000007986986533997566541000000000998986954793229539864226543210000000",
	22: "00053657437997666653148338656655322223555664022000000",
	23: "046998422300000000004743029877686394336987766877531231000017843226987643764322100000000",
	24: "002220299872089998963520005976874332000000000",
	25: "0002457998542100000000014775400029975202566432243200000000000",
	26: "000007999876543100000000000000019865698876654212156643220000000",
	27: "025349999624100000000000000",
	28: "000385459998778989963111100003499889588514776297788754266664467653000000000",
	29: "0005999649965999998783100469753432455542000000000",
	30: "000995995785320000000269970069779479976310000000000012799799798987520000000",
	31: "0002345567899999996466655532100000000",
	32: "0002899999864467245037766554012111233310000000003803799947644599897513994756555248587734787633257662044032375210034330000",
	33: "00003899999999886543343474303757214834431433323324554200000",
	34: "000026898785399999862235668886266554776236752000000",
	35: "00247975123433100000000029149435887788759953794468881459774142940576412433100000000000079798888775300000003876989997612289864400221000000",
	36: "00254997432100000000147970468402256762215114432311000000000",
	37: "00014334467962014249965375445653353324531100000000000",
	38: "045899732599910487544878874330142899975421000000000",
	39: "00279753699986743212110000000",
	40: "0000001359995796654332110000000",
	43: "0003566688544799876532211111100000000",
	44: "0003880569886348529999887437988877779768776268766444676531378722688898878983046685101325313667652113577665566553216555310310000",
	45: "0000099941895239863239954994079814478422368777776128986673277654222110000",
	46: "0000016999833358655320000000003988775986365311000000000",
	47: "0016853999975899997999977982742438988869767765455432100000000068868985334999987985222897104543320000000000068303967977698999998500000",
	48: "00287887999622698658999999998776477758543221000000000000029952886669999989899930000000058986989899867997872684378988736754499998664776643200000",
	49: "00002996346543100000257655443321000000000",
	50: "001889999986443200000000069999999482099999998854100000000",
}


static func speaker(index: int) -> String:
	return LINES[index][0] if LINES.has(index) else ""


static func clock(index: int, elapsed: float) -> float:
	for i in index:
		elapsed += DURATIONS[i]
	return elapsed


static func mouth(index: int, elapsed: float) -> float:
	if not LEVELS.has(index):
		return 0.0
	var samples: String = LEVELS[index]
	var frame := elapsed * 25.0
	var i := floori(frame)
	if i + 1 >= samples.length():
		return 0.0
	return (lerpf(samples.unicode_at(i), samples.unicode_at(i + 1), frame - i) - 48) / 9.0
