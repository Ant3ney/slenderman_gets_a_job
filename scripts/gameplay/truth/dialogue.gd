extends RefCounted

const TAKES := "res://assets/audio/dialogue/truth/"
const STREET := 20
const SHOP := 27
const STINGER_START := 3.0
const WALK_START := 19.6
const WALK_END := 28.6
const PRE_TIMES := [WALK_START, WALK_END - WALK_START, 1.7, 4.08, 1.58, 2.24, 2.4, 1.54, 6.64, 3.44, 3.9, 4.8, 1.94]
const PRE := {
	3: ["Judge", "You are the witness this gentleman has brought before the court?", preload(TAKES + "p03_judge.mp3"), -0.2,
		"00004678888876788699779701888777626877605887478887778876542887610663268757442777631100000000"],
	5: ["Accuser", "Yes, Your Honor.", preload(TAKES + "p05_accuser.mp3"), 5.1,
		"0000378988876777653226888888888886653100000000"],
	6: ["Judge", "And you know the defendant?", preload(TAKES + "p06_judge.mp3"), -0.1,
		"00016788776567787877777886787862498986654100000000"],
	8: ["Accuser", "I do. I knew him long before the bakery. I have come to tell the court what I know.", preload(TAKES + "p08_accuser.mp3"), 0.5,
		"000023357763776543320000000000000000000047899987788765788887654342105655526763123210000000000000000000000007896365998675356885724526876000255665566542000000"],
	9: ["Judge", "Very well. Take the witness stand, please.", preload(TAKES + "p09_judge.mp3"), 0.2,
		"0006799889888643310000000000003886508878425766771787666203787887663000000000"],
	11: ["Clerk", "Do you swear that the testimony you give before this court will be the truth?", preload(TAKES + "p11_clerk.mp3"), 1.8,
		"00578988998555543788776665570770568755078888888787527876410764368774775542457654152078648866726547776212210000"],
}

const OUT_TIMES := [3.82, 2.47, 3.12, 3.2, 2.0, 5.53, 3.76, 3.25, 5.09, 5.36, 8.33, 3.65, 4.17, 3.6, 2.65, 2.74, 6.73, 4, 2.56, 3.69, 1.76, 2.56, 3.04, 2.48, 3.36, 3.45, 3.92, 3.05, 1.68, 1.6, 3.92, 4.1, 3.34, 3.32, 2.0, 2.89, 8.25]
const OUT := {
	2: ["Judge", "Order. We will have order.", preload(TAKES + "o02_judge.mp3"), -1.7,
		"00089887665220000000000056777555578777776237777553007888756641100000"],
	3: ["Judge", "Is what you have told this court the truth?", preload(TAKES + "o03_judge.mp3"), 0.3,
		"0000787766789615698896206638877654777780454876500053067667664432210000"],
	4: ["Accuser", "Yes, Your Honor.", preload(TAKES + "o04_accuser.mp3"), 7.9,
		"0000489977786641001278887767762100000000"],
	5: ["Accuser", "I agreed to say something that was not true. I cannot do that.", preload(TAKES + "o05_accuser.mp3"), 3.0,
		"00000245688998678999686788888787788632766686666656676740167687765320000000000000000000464078569787510677624433000000"],
	6: ["Judge", "Very well. Let it be entered in the record.", preload(TAKES + "o06_judge.mp3"), 0.5,
		"000056688889877766544321000000000000004788788608875078864677577777678640565422100000"],
	7: ["Judge", "The commander reported what the raiders claimed.", preload(TAKES + "o07_judge.mp3"), -0.5,
		"000477069888888888778740036887577656577207766877577667144487765544222000000000"],
	8: ["Judge", "The two bakery workers placed the defendant at the bakery throughout the attack.", preload(TAKES + "o08_judge.mp3"), 0.3,
		"0006872779986788872688776577761278877400368887750787873258877777667617765788614667777514478888887400077761658865530220000000"],
	9: ["Judge", "And this witness has now testified that those claims were part of a deception.", preload(TAKES + "o09_judge.mp3"), 0.4,
		"0047787998774788601766677577769888887065887727732487666468500688987733568887788607860001378786675777777786067766642000000000"],
	10: ["Judge", "This court has heard of terrible wrongs in the defendant's past. Those are not the charges before us today.", preload(TAKES + "o10_judge.mp3"), 0.8,
		"006689887056699885459877459888777520006435798887577765788776776667788776761378766665600677665567736000000000000000005888888777458888888887300063277887556662176338876655762675776543210000"],
	11: ["Judge", "On the charges arising from the attack upon this town,", preload(TAKES + "o11_judge.mp3"), 0.8,
		"0008888873879888888878986888876677677448777887166788623750577777767754498876555430000000"],
	12: ["Judge", "the court finds the defendant not guilty.", preload(TAKES + "o12_judge.mp3"), 0.8,
		"0006850769987332278888887248687435888777775530000000068888740037864064753100000000"],
	13: ["Judge", "The defendant is acquitted and is free to go.", preload(TAKES + "o13_judge.mp3"), 0.3,
		"00037878735989888885606877830638873675322000000047776867630178875776787552000000"],
	16: ["Judge", "The court will take the witness's further testimony into consideration. This proceeding is adjourned.", preload(TAKES + "o16_judge.mp3"), 0.7,
		"00771468887517986688740886982687778765000897778726787774787777778776854867778778787757665540000000000587700887778888888607878876888876454310000000"],
	18: ["Eli", "Come on. Let's go home.", preload(TAKES + "o18_eli.mp3"), 4.9,
		"000045424655554000000000000000058977678985776420100000"],
	20: ["Citizen 1", "They let him go?", preload(TAKES + "o20_citizen_1.mp3"), -3.1,
		"0004677767787988630487789866400000"],
	21: ["Citizen 2", "After everything that's happened?", preload(TAKES + "o21_citizen_2.mp3"), -2.2,
		"016764048740029875888218787873443358860787677600000000"],
	22: ["Citizen 3", "We don't want monsters here!", preload(TAKES + "o22_citizen_3.mp3"), -9.1,
		"000347774220178897400268886025668988710202565233556755310000000000"],
	23: ["Ben", "Keep walking. We're with you.", preload(TAKES + "o23_ben.mp3"), 11.8,
		"0123677546689958665322220012222210289867545534332100"],
	24: ["Tomas", "You don't have to explain yourself to them right now.", preload(TAKES + "o24_tomas.mp3"), 0.6,
		"00002868985355676205376277404888888768866520520566666553002343210000000000"],
	25: ["Slenderman", "I understand why they are afraid.", preload(TAKES + "o25_slenderman.mp3"), -1.1,
		"0000012445888999887766178888866666767766665464355655430000000000"],
	26: ["Eli", "Still. You shouldn't have to walk alone.", preload(TAKES + "o26_eli.mp3"), 4.6,
		"0000002566653678985662100000000000000000000367788887787989961688667886676678876555200000"],
	28: ["Ruth", "You're back.", preload(TAKES + "o28_ruth.mp3"), 4.1,
		"00004666739988765430653200000000"],
	29: ["Slenderman", "Yes, ma'am.", preload(TAKES + "o29_slenderman.mp3"), 4.9,
		"000001468899724655663000000000"],
	30: ["Ruth", "All right. Come in. You're home from court now.", preload(TAKES + "o30_ruth.mp3"), 0.9,
		"0000027777777651520000000000004688998877530000000000000388547997247872417751577765400000"],
	34: ["Eli", "There's room here.", preload(TAKES + "o34_eli.mp3"), 5.5,
		"0000057878986686665234566665432000000000"],
	35: ["Slenderman", "Then I had better get to work.", preload(TAKES + "o35_slenderman.mp3"), -0.7,
		"00000048988877669700666576456345254666530232000000"],
}
