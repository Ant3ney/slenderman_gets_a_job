# Slenderman Gets a Job

**Ultra Game Design Document**  
Version 1.0 · Narrative, gameplay, music, art, and production design

Eighteen-year-old Eli Turner shows up for his first job at a neighborhood bakery. The man training him is Slenderman. He wears an apron over his black suit, has a batch of bread due at seven, and would appreciate it if Eli stopped staring long enough to help.

When Eli asks how a man who used to kill people ended up baking bread, Slenderman answers with a joyful stage number. Eli plays along at the bench, then has to put the song's advice into practice when he marks an order complete before checking it.

## Contents

1. [Game at a glance](#1-game-at-a-glance)
2. [Player experience](#2-player-experience)
3. [The bakery](#3-the-bakery)
4. [Characters](#4-characters)
5. [Story and scene script](#5-story-and-scene-script)
6. [Count It True](#6-count-it-true)
7. [Rhythm gameplay](#7-rhythm-gameplay)
8. [Beat charts and difficulty](#8-beat-charts-and-difficulty)
9. [Music, voice, and sound](#9-music-voice-and-sound)
10. [Art, animation, and camera](#10-art-animation-and-camera)
11. [Interface and accessibility](#11-interface-and-accessibility)
12. [Progress, results, and replay](#12-progress-results-and-replay)
13. [Implementation specification](#13-implementation-specification)
14. [Production plan and acceptance checks](#14-production-plan-and-acceptance-checks)
15. [Development brief](#15-development-brief)

## 1. Game at a glance

| Design decision | Direction |
| --- | --- |
| Genre | Single-player musical rhythm comedy with a complete short story |
| Player character | Eli Turner, 18, a bakery assistant on his first paid shift |
| Setting | Morrow Street Bakery in a fictional small town with a 1930s look |
| Slenderman's job | Senior baker and bench lead. He trains Eli and checks the work. Ruth Bell owns and runs the shop. |
| Primary mechanic | Follow the music to press and fold dough, slide trays, and count or check the work. |
| Story structure | One morning shift, one original musical number, one order to put right |
| Flagship song | **Count It True**, a joyful 1920s–1930s-inspired stage number with piano, clarinet, and a strong work rhythm |
| Presentation | A stylized 2.5D bakery staged like a small theater set, with a readable rhythm interface |
| Initial platform | PC with keyboard and controller |
| Target duration | About 5–8 minutes for a first playthrough. The number runs 3:16 including its count-in. |
| Ending | Eli delivers the promised dozen and agrees to come back for his next shift. |

The title sounds like Slenderman is applying for a job. The opening reveals he has already earned a little responsibility. The story follows Eli's first morning with him and lets the player see what Slenderman does with that responsibility.

## 2. Player experience

### What the player gets to do

The player clocks in as Eli, sees the shop from his perspective, and works beside Slenderman through a live-feeling musical number. Slenderman demonstrates motions in rhythm. The player answers by hitting cues, and the work visibly moves from loose dough to a counted order. A short packing mistake gives the player a reason to slow down, check what is on the table, and make the handoff right.

The emotional curve is **apprehension, disbelief, delight, embarrassment, relief, and pride**. At first, putting one hand on the bench next to Slenderman feels like a terrible idea. By the final refrain, Eli is keeping time with him and calling the count himself.

### Design pillars

- **Play the work.** Every scored action belongs to a task Eli can physically perform. Each phrase leaves a visible result on the bench, tray, ledger, or counter.
- **Let the lesson cost somebody something small.** Eli has to say he checked a box before doing the work. Slenderman gives up the roll he saved for tea. The scene gives honesty a consequence and gives generosity a visible price.
- **Let Slenderman mean it.** He works steadily and believes the song. The comedy comes from seeing a man with that silhouette take pride in an even row of rolls.
- **Stage the music as dialogue.** Eli's question starts the number. Slenderman's melody makes a claim about work. Eli's mistake puts the claim to a test. His voice joins the refrain after he has acted on it.
- **Keep the first shift moving.** Timing feedback gives the player room to improve. The sound of the number responds to their playing while the song and story stay on schedule.

### Audience and tone

Aim for players who enjoy compact character comedy, approachable rhythm games, and highly staged musical scenes. Slenderman's past gives the reveal its edge. The script acknowledges it in one frank exchange and then makes the morning shift the focus. Play his courtesy straight, and let the warmth come from the characters' behavior. Use the familiar silhouette, the darkness under the loading door, and a short shadow of minor harmony to give the opening a little unease. The bakery fills with light and sound as Eli settles in.

## 3. The bakery

### Morrow Street Bakery

A narrow brick storefront opens onto a street that's still dark when Eli arrives. Inside, pendant lights illuminate a long oak bench. Flour sits in a line along the edge of a scale tray. The oven warms the back of the shop. Ruth's cash drawer and order rail sit at the front, within earshot of the bench. The place looks occupied and cared for. The floor has a worn path between the shelves and the oven. The red pencil stays tied to the ledger by a string.

This job suits the scene because the effort is physical, repetitive, and immediately useful to someone. A customer receives the bread she paid for. A coworker leaves a clean bench for the next shift. Small actions have distinct rhythms and sounds, which gives the score and the hands something to do together.

### Workstations

| Station | What happens here | What the player sees and hears |
| --- | --- | --- |
| Entry and apron hooks | Eli clocks in, hangs his coat, and gets his apron. | A little brass doorbell, a time card, three apron hooks, and one hook much too high for Eli |
| Prep bench | Slenderman weighs and portions the dough. Eli presses, folds, and lines up portions for shaping. | A scale needle settling, dough turning under hands, a bowl tapped against wood |
| Tray ledge and oven | Slenderman collects the shaped rolls and handles the oven. The crew moves through baking and cooling in a staged time cut. | A slide of metal, a glimpse of oven light, then the morning window and a cooled tray |
| Packing ledge and ledger | Eli counts the cooled rolls, corrects the packing tally, bags the order, and checks the name. | Two legible rows of rolls, the lead baker's spare on a side plate, and a paper bag under the ledger |
| Front counter | Ruth receives the customer. Eli hands over the finished order. | The opening sign turned, the front bell, and Mrs. Alvarez taking the bag in both hands |
| Cleanup bench | The crew clears paper scraps, puts the tray back, and folds the towel. | The same work surface from the opening, cleared for the next batch |

Keep the prep and packing surfaces near one another in the same set. A camera reframe can move the player's eye from the bench to the ledger without a loading transition. Ruth can see the packing ledge from the register, which makes it plausible for Eli to call out to her across the room. Slenderman works beside Eli and uses the back aisle when he handles the oven.

### The order

Mrs. Alvarez has paid for **twelve breakfast rolls** for the neighborhood breakfast at the hall. The order is due at opening. Ruth keeps the customer's quantity on the order ticket and a separate **packed** tally in the ledger. Establish both fields in a close view as Ruth sets the ticket down.

After baking, the order tray holds twelve cooled rolls. Slenderman has set aside a thirteenth roll from the same batch, untouched on the side plate for his tea. Eli prematurely checks off twelve packed, then knocks the end roll onto the floor while shifting the tray and grabbing the bag in the same motion. The two rows on the tray now show six and five. The spare roll is the available replacement. The packed tally visibly goes from an unverified entry of twelve, to a recorded eleven, to twelve confirmed after the spare is added and counted.

## 4. Characters

### Eli Turner

**Role.** The playable character. Eighteen, on his first paid shift, eager to look useful before he knows where anything goes.

**Want.** To make it through the morning and give Ruth a reason to schedule him again.

**Arc.** He starts the shift hoping to look like somebody who already knows the work. He finishes by checking his work in front of someone else and speaking up when something goes wrong. Let his first real confidence arrive when he says the correct count aloud.

**Performance.** Quick speech when nervous. A short pause before he asks about the woods. Unsteady pitch for the first sung pickup, followed by an assured answer in the final chorus. His sense of humor is candid and a little defensive.

**Animation.** Holds his elbows too close at first and watches Slenderman's hands. Reaches early when he feels rushed. In the reprise he sets his feet and works the full width of the bench.

### Slenderman

**Role.** Senior baker and bench lead. He opens the prep area, portions dough, shapes and bakes, checks orders with Ruth, and trains the newest person while doing his own share of the work.

**Want.** To get good bread out on time and help Eli become someone the rest of the crew can count on.

**Arc.** He once showed up at Ruth's back door looking for work. She gave him a broom and a place on the morning shift. After he kept showing up, she taught him to bake and eventually put him in charge of the bench. He tells the story in the verse, then puts the habits he learned into practice alongside his trainee.

**Performance.** A low, clear speaking voice and a joyful baritone that can carry a room. He sounds like someone who has sung while working for years. Crisp consonants so his words carry over the band. Keep his day-to-day speech dry. He is comfortable letting a pause do the work.

**Animation.** Tall, faceless, black suit, sleeves rolled beneath a flour-dusted apron. His hands make deliberate, economical movements. He leans down to speak at Eli's eye level and turns half a beat ahead when he is about to demonstrate. Give him precise footwork, an occasional heel tap, and a relaxed upper body when the chorus opens up. Singing reads through posture, breath, and straightening to full height.

### Ruth Bell

**Role.** The owner. She hires Eli, runs the register, schedules shifts, and takes responsibility for customer orders. She trusts Slenderman to train at the bench.

**Performance.** Warm and direct. She greets the new employee while sorting the morning orders and treats the dropped roll as a normal problem she expects the crew to solve. The quiet way she accepts Eli's admission does more for the scene than a speech about honesty.

**Animation.** Busy hands and an uncluttered silhouette. Early in the scene she looks where work is going. At the coda she looks at Eli before offering him the next shift.

### Mrs. Alvarez

**Role.** A regular picking up for the breakfast at the hall. She makes the order matter beyond the room.

**Performance.** A brief hello and a genuine thank-you. She knows the shop and already has her hands full getting breakfast ready.

**Appearance.** A practical coat, a tote with folded table linens visible at the top, and a scarf bright enough to read across the counter. Keep her scene brief and give her handoff a clean shot.

## 5. Story and scene script

### Scene 1 · First clock-in

**Setting.** Predawn. Street light through the glass, then warmth when the door opens. Eli stands outside long enough to check that he has the right address.

**Player action.** One interaction opens the bakery door. The camera follows him to the apron hooks. Ruth slides him a time card and points him toward the prep bench. On the way past, she places the breakfast order in its clip at the packing ledge.

> **Ruth.** Eli Turner?  
> **Eli.** Yes, ma'am. First job. I got here early.  
> **Ruth.** Good. You're on the clock. Apron's by the sink. Twelve rolls for the hall at seven. The man at the bench will show you how we do them.

A tall shadow runs across the bench. A pale hand slides a bowl across the wood. Eli sees the unfamiliar end of the prep bench first and Slenderman when he looks up. Slenderman is shaping a roll, the same way he will shape the next one.

### Scene 2 · The man at the bench

> **Slenderman.** Morning, Eli. You're going to want to turn that apron around.  
> **Eli.** You're Slenderman. You used to go around killing people.  
> **Slenderman.** I did terrible things. That was my old life. I've changed how I live.  
> **Eli.** How does that happen? How do you go from the woods to making bread?  
> **Slenderman.** First you get up before the bread.

Slenderman taps the bench in tempo and squares the dough to the center of it. The band enters under the sound of the bowl. Give Eli one held look at Slenderman as the rhythm interface fades in. The music starts here, while the question is still hanging in the room.

### Scene 3 · The bench lesson

Slenderman lays out portions and gives Eli an open space to use. The opening vamp demonstrates Press and Fold, one at a time. Eli answers on the next measure. Slenderman sings the verse while he shapes a continuous line of rolls. Ruth catches the line about sweeping and nudges the old broom beside the back door. It is still the broom he uses at the end of his shift.

Through the first chorus, Slenderman alternates between his own dough and looking down the bench at Eli's progress. Eli learns to slide a tray under the finished portions and check the batch against its tag. A wide shot follows the tray to Slenderman, who takes it to the oven. The window brightens in a matched cut while the band keeps time. The next shot returns to the same angle on the ledge, now with the finished rolls cooled and ready to pack. Show Slenderman setting his spare on the side plate before Eli reaches for the order bag.

### Scene 4 · Eleven on the tray

Mrs. Alvarez passes the window on her approach to the shop. Eli spots her and hurries. He sees the twelve on the ticket and checks **12 packed** before he looks at the tray. While reaching for the bag, he clips the end of the tray and one roll lands on the floor. Hold the view long enough to see the remaining two rows and the dropped roll. Slenderman clears the dropped one to the discard pail.

The music thins to piano and bass. The player checks the two rows on separate beats. The count shows **6 + 5 = 11**. Eli looks at the box he ticked, then across to Ruth. Leave a small space for him to speak before Slenderman takes the next sung pickup.

> **Eli.** Mrs. Bell, I checked the box before I counted. One rolled off. There are eleven.  
> **Ruth.** All right. Put eleven in the book.

Eli crosses out the preliminary packed count and writes eleven below it. Slenderman moves the side plate toward him and offers his roll. He makes the offer in song, with the same directness he had when he pointed out the apron. Eli adds the spare and counts both rows again. He records the final twelve after seeing them. Keep the original order ticket visible so the player can track what the customer was promised.

### Scene 5 · The handoff

Eli takes the first line of the chorus in the reprise while they finish the bag. His voice steadies as he counts with Slenderman. The arrangement opens into a larger sound, and Ruth turns the sign to **Open** at the front window. Mrs. Alvarez comes in on the bell.

At the counter, Eli calls the final count with Slenderman, then slides the bag over to Mrs. Alvarez. She thanks him on the next musical rest and heads for the hall. The camera returns to Eli and Slenderman at the bench. Eli folds the towel and Slenderman slides the empty tray back into its place. The phrase closes as their work settles.

### Scene 6 · Tomorrow morning

The final chord rings under a brief exchange at the bench. Ruth has the next day's time card in her hand.

> **Ruth.** You told me while we had time to fix it. Can you come back tomorrow?  
> **Eli.** What time?  
> **Slenderman.** A quarter to five.  
> **Eli.** I'll be here. Want me to put the kettle on?  
> **Slenderman.** I'd like that.

Slenderman lifts his cup and discovers a dusting of flour on the saucer. Eli sees it, wipes it away with the clean corner of the towel, and goes to hang his apron. Hold the empty bench and let the bakery bell carry into the results screen.

## 6. Count It True

**Number.** An original, joyful 1920s–1930s-inspired stage song in 4/4 at 120 BPM. Slenderman leads, Eli takes the first half of the reprise, and the two join for the close. Band and work sounds are present throughout the sung portions. Follow the timing from the first beat of the count-in.

| Time | Bars | Music and story | Playable work |
| --- | --- | --- | --- |
| 0:00–0:04 | Two-bar count-in | Bench taps establish the pulse. A short piano answer brings the room into time. | Show the Press symbol and binding. |
| 0:04–0:20 | 1–8 | Instrumental vamp. Brief minor color on the reveal gives way to bright F major. | Imitate the Press and Fold demonstrations. |
| 0:20–0:52 | 9–24 | Verse. Slenderman sings about the woods, asking Ruth for work, and how she taught him to bake. | Press and Fold on the main pulse. Learn the Slide tap and then a short Slide hold. |
| 0:52–1:24 | 25–40 | First refrain. Clarinet answers the hook and the oven shift enters the choreography. | Combine the earlier actions. Learn Check by verifying the batch tag. |
| 1:24–1:40 | 41–48 | Instrumental turnaround compresses baking and cooling. Eli rushes the packed tally. | Move the cooled tray into place. Eli's premature check and the dropped roll land in authored gaps. |
| 1:40–2:12 | 49–64 | Bridge. The band leaves space for Eli to speak and Slenderman offers his spare. | Check the rows, report the count during the dialogue, amend the ledger, and add the spare. |
| 2:12–2:44 | 65–80 | Reprise. Eli opens, Slenderman joins, and the harmony fills out. | Verify the dozen, fold the bag, and match the customer label. |
| 2:44–3:16 | 81–96 | Counter handoff, short cleanup phrase, and final cadence. | Slide the bag over, clear the empty tray, and fold the towel. |

### Verse · Bars 9–24

**Slenderman** takes one four-bar phrase for each line. He keeps the rolls moving as he sings. Give the end of each line enough room for the instrument that answers it.

> There was a time the woods went still the minute I came through.  
> I knocked on Ruth's back door and asked if there was work to do.  
> I swept the shop each morning till she showed me how to bake.  
> Now I turn out the breakfast rolls before the town's awake.

### First refrain · Bars 25–40

**Slenderman** sings the hook in four short phrases. The first two invite the player into the work. The second pair makes the count memorable.

> Put your shoulder to it, lad.  
> Give the dough its due.  
> When you hand a dozen over,  
> Count it true, count it true.

### Bridge · Bars 49–64

- **49–50.** Two Check cues establish eleven. Quiet backing gives the count its own moment.
- **51–54.** Eli tells Ruth what happened in plain speech.
- **55–56.** Ruth answers from the counter. The piano maintains the pulse through the exchange.
- **57–60.** Slenderman sings as Eli records the eleven. He reaches toward the side plate on the last beat of the phrase.
- **61–64.** Slenderman finishes the thought as Eli moves the spare to the order tray. The piano picks up the refrain into bar 65.

> **Slenderman.** Tell it straight and tell it early.  
> That's how trust is won.  
> Here's the roll I saved for tea.  
> Let's count every one.

The two final phrases are lightly sung over work sounds. Give **tea** a clear stress as Slenderman points to the side plate. Leave the last beat of the bridge open for the pickup.

### Reprise · Bars 65–80

> **Eli.** Put my shoulder to it now.  
> Give the dough its due.  
> **Eli and Slenderman.** When you hand a dozen over,  
> Count it true, count it true.

Eli starts in a direct, mostly unornamented voice. Slenderman enters on the third phrase, a lower harmony under Eli's melody. Eli checks six in one row and six in the other before the bag closes. He finishes the hook looking directly at the completed order.

### Counter and tag · Bars 81–96

> **Slenderman.** Six on this side.  
> **Eli.** Six on mine.  
> **Together.** Twelve for the hall and right on time.

The first two calls recall the count Eli just verified. The last line stretches through the pass to Mrs. Alvarez. Her spoken thanks lands in a rest during bars 85–88. Bars 89–92 use the hook's rhythm for the tray and towel cleanup. Bars 93–96 are the instrumental tag, ending with a chord on bar 96 beat 1. Let it ring through the end of the bar into the spoken coda.

## 7. Rhythm gameplay

### How a phrase plays

1. **Watch the demonstration.** Slenderman moves a moment before the first phrase of a new action. His hands and the matching symbol preview what Eli will do.
2. **Read the incoming cue.** The cue approaches a fixed hit line. The beat, its symbol, and its lane agree on which action is coming.
3. **Act on the beat.** Tap or hold the matching control. A prepared contact pose makes the action legible, and a short, recognizable sound confirms the input.
4. **See the work advance.** A folded section of dough holds its shape, a tray reaches its mark, or a number appears in the ledger. Eli has something new in front of him when the next phrase begins.

The playable view holds Eli at his current workstation. Scene direction moves him between stations at phrase breaks. Keep both hands available for rhythm input from the count-in through the final cleanup phrase.

### Controls

| Lane, left to right | Action | Default keyboard | Default controller | Shape | Work animation |
| --- | --- | --- | --- | --- | --- |
| 1 | Press | D | Left shoulder | Circle | Push dough down and forward with the heel of the hand. |
| 2 | Fold | F | D-pad Down | Chevron | Fold dough, then paper or a towel as the task changes. |
| 3 | Slide | J | South face button | Arrow | Guide a tray, plate, or bag across the bench. |
| 4 | Check | K | Right shoulder | Square | Verify a tag or count a row, then mark a number where the scene calls for it. |

The controller layout gives each lane its own finger so players can press or sustain all four together. All four keyboard bindings can be remapped. Active props change with the scene while each lane keeps its action and icon. In the example of the packing lesson, Check takes Eli's eyes and finger across a row, displays the count, and marks the ledger on a later authored Check cue.

### Cue types

- **Tap.** Press once as the center of the cue reaches the line. Release and press again for a repeated cue.
- **Hold.** Start a Slide when the head reaches the line and keep the control down through the marked tail. The tray or plate travels visibly toward its stop. The game accepts a release up to 70 ms before the target end. Holding past the tail completes the cue, and releasing afterward prepares the next press.
- **Pair.** On Showtime, an occasional two-lane tap shares a timestamp. Use two hands for pairs, and plan the staging so the motions read as one action. A Press and Slide pair can steady a board with one hand while the other moves the tray. Each lane earns its own judgment.

A lane previews cues three beats ahead at normal speed. The judgment line stays in the same place in every workstation view. Captions occupy their own band above the rhythm lanes. During the spoken bridge, the interface holds its position while the chart leaves room for the lines.

### Scoring and recovery

| Judgment | Standard and Showtime | Story | Credit |
| --- | --- | --- | --- |
| On Beat | Within 50 ms of the target | Within 85 ms | 100% of cue value |
| Close | More than 50 ms and within 110 ms | More than 85 ms and within 170 ms | 70% of cue value |
| Miss | Target window expires or a hold ends too early | Target window expires | 0% of cue value |

Use absolute timing error for the window. An Early or Late hint can show the direction on a Close. The hold's head selects its possible rating, and the sustain confirms it. A scored hit increases the combo, and a missed cue clears the current combo. Accuracy equals the weighted sum of these judgments divided by total cues. For 72 On Beat, 18 Close, and 10 Miss, accuracy is 84.6%. Extra presses outside a valid cue receive neutral input feedback so recovery feels responsive.

A hit gets the cleanest animation and the clearest foley. On a miss, Eli can settle his hands, catch up late, or accept a quick assist from Slenderman as the musical staging advances. Keep the chart and dialogue rolling. The authored knock to the tray happens in the same place on every playthrough. Eli's admission, the revised ledger, and the corrected handoff are fixed story events. A player who misses either counting cue still sees the right total and hears Eli report it. The results screen grades musical timing.

### First-time teaching

- Give the first Press and Fold a pronounced demonstration and one word of text each. Show the binding beside the symbol. Follow with the same free space in the music so the player can answer.
- Teach Slide with a tap before using the first hold. Let the travel distance show what the tail represents.
- Introduce Check on the batch tag in the first refrain. Reuse the symbol on the rows in the bridge so the emotionally important moment uses a familiar action.
- In Practice, Ruth introduces the four lanes one by one. Highlight the current lane, show its active binding, and wait for the matching input at the hit line. Follow the single taps with a Slide hold and a four-lane review in a mixed order.

## 8. Beat charts and difficulty

### Available charts

| Difficulty | Who it serves | Arrangement of cues | Density target |
| --- | --- | --- | --- |
| Story | First-time players and players who want more timing room | Strong beats, one lane at a time, tap versions of Slide holds | Up to two cues in a bar |
| Standard | The default first play | Quarter notes, selected swung offbeats, and short Slide holds | Up to four cues in a bar |
| Showtime | Players replaying for mastery | Alternating swung offbeats, occasional two-lane pairs, and more active work in the full chorus | Up to six cues in a bar, counting both cues in a pair |

All three charts use the same arrangement and script. The bridge gives up note density at every difficulty so the player can process the count and hear the reply. Add complexity to the chorus by following the band's accents. Preserve the tutorial's demonstrations and the staged silences around important dialogue.

### Standard chart anchors

| Bars | Cue plan |
| --- | --- |
| 1–8 | Slenderman demonstrates Press in bars 1–2. Eli answers on beats 1 and 3 in bars 3–4. Slenderman demonstrates Fold in bar 5, and Eli answers in bar 6. Combine the two near the end of the vamp. |
| 9–20 | Use Press and Fold in short quarter-note phrases. Leave the ends of Slenderman's sung lines open for band answers. |
| 21–24 | Introduce a Slide tap in bar 21. Start a two-beat Slide hold at bar 23 beat 3, ending on bar 24 beat 1. |
| 25–40 | Add the first charted swung accents as the band opens up. Introduce Check on the batch tag at bar 33 beat 1. |
| 41–48 | Put a Slide early in the turnaround to bring the cooled tray into packing position. Clear the action lanes during the premature check in bar 45 and the roll drop at bar 47 beat 4. |
| 49–56 | Check the two rows at bar 49 beats 1 and 3. Leave bars 51–56 open for Eli and Ruth. |
| 57–64 | Check at bar 57 beat 1 to amend the packed tally. A Slide from bar 61 beats 1 to 3 moves the side plate into reach and adds the spare at the tail. |
| 65–80 | Check both rows at bar 66 beats 1 and 3, then Check the final entry in bar 69. Fold the bag in the third phrase and Check the customer's label in the fourth. Fit optional rhythmic work between the essential actions. |
| 81–96 | Slide the bag to Mrs. Alvarez at bar 85 beat 1. Leave space for her thanks. Close the chart with the cleanup actions in bars 89–92. Let bars 93–96 play as an unscored tag. |

### Sample Standard phrase

Times are relative to the beginning of the two-bar count-in. The swung offbeat comes two-thirds of the way through the beat.

| Bar and beat | Song time | Cue | Physical outcome |
| --- | --- | --- | --- |
| 25 beat 1 | 0:52.000 | Press | Flatten the next portion against the board. |
| 25 beat 3 | 0:53.000 | Fold | Turn the edge of the portion in. |
| 26 beat 2 swung offbeat | 0:54.833 | Press | Press the fold in on the piano accent. |
| 27 beat 3 | 0:57.000 | Slide hold head | Start bringing the tray to the bench. |
| 28 beat 1 | 0:58.000 | Slide hold tail | Settle the tray on the mark. |
| 28 beat 3 | 0:59.000 | Fold | Finish the next portion in the row. |

Separate consecutive head targets on the same lane by at least 360 ms at full speed. Leave a quarter beat or more between the scheduled tail of a hold and the opening of the next target window on that lane. Use alternating lanes for close swinging figures. For simultaneous targets, check the animation and the input layout together.

## 9. Music, voice, and sound

### Composition and arrangement

Set the number in **F major** with a brief D minor color in the vamp and a touch of borrowed minor harmony at the bridge. Let the hook rise over the first part of the line, pause on a syllable with weight, and answer with a small descent. A two-short, one-held rhythmic figure gives the phrase a shape that the clarinet, bench taps, and Eli can all echo. Use four-bar sung phrases and a rhythm section that makes the downbeat easy to find.

| Role | Sound and performance |
| --- | --- |
| Piano | Upright piano as the rhythmic and harmonic lead. A buoyant bass-and-chord feel, small right-hand turns, and a light left hand under the spoken bridge. |
| Bass | Upright bass to mark the walking pulse as the number opens up. In the bridge, simplify to clear notes on the main beats. |
| Clarinet | A low curling answer near the opening, then a sprightlier echo of the hook in the refrain. Leave room around key words. |
| Trumpet | Muted responses on the second half of the first refrain and more open color in the finale. |
| Drums | Brushes, light rim clicks, and a subtle heel-tap feel. Carry the swing through the gaps in the vocals. |
| Bench percussion | Bowl tap, tray slide, scale click, paper fold, and pencil tick. Use lightly recorded objects with a clear transient as punctuation. |
| Voices | Slenderman's baritone up front. Eli sounds conversational and young, then finds a confident melody. Ruth and Mrs. Alvarez have short spoken appearances. |

The opening should feel as if a musician picked up a pulse already present in the room. The clarinet joins after the first clear Press pattern. Bring in trumpet and fuller bass during the refrain. Make the bridge intimate with piano, bass, and a light brush pulse. The full arrangement comes back when Eli leads the reprise. A clean cutoff after the final ringing chord leaves space for the room and the spoken coda.

### Vocal and mix direction

Play the scene as a number heard from a good seat in a small theater. The voice projects into the space and stays clear when the band plays behind it. The instruments can lean and breathe around the vocal phrasing while the gameplay pulse stays fixed. Use a short shared room sound. Keep consonants in **count**, **twelve**, and **true** intelligible on ordinary speakers. Let the answers to Eli's question sound sincere enough to carry the little turn from speech into singing.

Record the spoken bridge against the instrumental so it lands in its allotted bars. Give dialogue first claim on the mix during the order correction. Sustain the pulse quietly underneath it, then open the accompaniments on cue. Keep correct-hit foley short and let an optional beat guide have its own volume. The dropped roll gets one soft thud with a short space around it. The time-card click and front bell bookend the room outside the main number.

### Delivery for the game

- Deliver an isolated vocal and one accompaniment mix, led by piano. Both files share the same start, sample rate, and ending. Keep the full-song recording for reference and fallback playback.
- Deliver sync references for the first beat of bar 1, all section downbeats, the bar 47 drop, the spoken bridge lines, and the final cadence. A click export helps check the chart against the same master.
- Deliver one-shot props and the room loop separately. Use the song timeline for authored choreography and the one-shots for player feedback.
- Export a lyric and dialogue time sheet with speaker, start and end time, and text. Mark sung lyrics in the caption data so the display follows the performance during practice and at full speed.

### Performance-reactive mix

Every run starts with both tracks clean and at their intended levels. By default, the clean mix holds through three net misses. The fourth starts a vocal fade. Once it begins, further misses count half as much toward deterioration through 40 seconds of song time. Their weight returns to normal over eight seconds. At full weight, four net misses advance the deterioration by one stage.

| Deterioration stage | Vocal | Accompaniment |
| --- | --- | --- |
| Perfect | Normal and clean | Normal and clean |
| Reduced vocals | Quiet and clean | Normal and clean |
| Vocal deterioration | Quiet and heavily overdriven | Normal and clean |
| Musical deterioration | Quiet and heavily overdriven | Normal gain with heavy overdrive |
| Musical collapse | Quiet and heavily overdriven | Faded out |

Static and eerie room tone grow louder as the mix deteriorates. If the player recovers, clear the vocal first, then clear any accompaniment distortion and restore the affected gains. Fade out both sound effects as the clean mix returns.

Once the accompaniment has faded out in musical collapse, stop the run. Play the static sting and flash the close-up of Slenderman, then show **Shift Failed** with a retry option. Hold the scare image steady when reduced motion is enabled. A developer can preview collapse and its recovery with the manual stage controls.

Use recent settled note judgments for the mix. Perfect builds recovery faster than Good, and rests leave performance alone. Give track gains and distortion smooth fades with adjustable thresholds and cooldowns. Both recordings follow the same clock through inaudible passages, pause, resume, restart, and seek. The player hears the consequences of their timing through the music.

### Standalone music prompt

> Compose an original, joyful musical-theater work song called “Count It True.” Set it in a humble neighborhood bakery in the early 1930s. An earnest, deep baritone baker sings while shaping bread, with a bright, conversational melody in F major and a fleeting shadow of minor harmony at the opening. Keep 4/4 at 120 BPM with clear quarter-note work accents and a gentle swing. Use upright piano, upright bass, clarinet, muted trumpet, brushes, and occasional taps from a bench and tray. Give the lead voice the clarity and projection of a live stage actor, with the small band audible underneath. Build the refrain around “Put your shoulder to it, lad / Give the dough its due / When you hand a dozen over / Count it true, count it true.” Thin the accompaniment for a spoken admission about an order that's one roll short. Bring the band back as the young trainee leads the refrain, then have both voices sing it together and finish with a tidy instrumental tag.

## 10. Art, animation, and camera

### Visual direction

Build one bakery set with depth in the work areas and a clean side-on line of action through the bench. Use brushed paint textures on wood and plaster, cream tile near the oven, and a small hand-painted shop sign. The warm pendant lights catch flour on the bench and the young man's cuffs. Coal blue in the doorway gives Slenderman's black suit an outline even before the warm key light reaches him.

| Area | Color and materials | Function |
| --- | --- | --- |
| Street and entry | Coal blue, dark brick, cloudy glass, chipped paint | Gives the opening a quiet pre-dawn edge. |
| Prep bench | Oak, ivory flour, muted green bowl, warm brass | Keeps Eli's hands and the dough easy to follow. |
| Oven and cooling | Cream tile, charcoal iron, thin amber light | Makes the shift from raw work to baked bread immediately clear. |
| Packing counter | Tan bags, chalk cream, pencil red, daylight | Draws attention to the order slip and the two counted rows. |
| Wardrobe | Flour-streaked black and white for Slenderman, faded blue for Eli, rust or olive for Ruth | Helps each performer read at a distance. |

### Camera plan

| Beat | View | What must read |
| --- | --- | --- |
| Entry | Inside-facing wide, then Eli's eyeline up from the bench | Bakery as a real workplace. Slenderman's height revealed in one clear move. |
| Count-in and early verse | Fixed medium-wide with both sets of hands | Which action Slenderman demonstrates and which hands belong to Eli. |
| Refrain | Wider view of the bench and oven aisle | Slenderman working and singing, with Eli in a distinct playable position. |
| Baking time cut | Match the ledge framing before and after the transition | A deliberate passage of time, finished rolls, and the spare set aside. |
| Mistake and bridge | Tighter view of the tray and ledger, then stable medium framing at the packing ledge | A dropped roll, two rows of six and five, and Eli looking up to tell Ruth. |
| Handoff and coda | Counter two-shot, then return to the opening bench angle | Eli handling the order and then taking responsibility for tomorrow. |

Use camera cuts on rests or phrase boundaries. Anchor cue positions to the screen through every cut. Keep the active prop visible in scored phrases, with Slenderman's arms and tray paths staged behind Eli's line of action when they cross. For reduced motion, retain the medium-wide views and mark the baking time cut with a short dissolve and an updated lighting state.

### Animation priorities

- Slenderman's reveal, the bench demonstration, and the eye-level bend when he hears Eli's question give the character his physical vocabulary.
- Record or block Press, Fold, Slide, and Check with distinct key poses. Each action needs a readable anticipation, a contact pose, and a quick return to a ready position.
- Author fixed story beats for the premature ledger mark, the lost roll, the check of six and five, the offered spare, and the customer handoff. Give the paper and tray stable positions at these beats so the relevant count or label stays readable.
- Present confident input with sharper contact and looser recovery. Show missed work with a smaller motion, a quick correction, or Slenderman's helping hand. Use prop state at the phrase boundary to keep the station coherent.
- Give Eli's duet the same task animation timing as his chorus actions. His upper body and eyeline can carry the phrase without interfering with the cue hand.

## 11. Interface and accessibility

### Screens and gameplay display

| Screen | Action and information |
| --- | --- |
| Title | Start Shift, Practice, Settings, Credits, and Exit. Put the title over the quiet exterior, with light already on behind the bakery glass. |
| Opening and coda | Show one Interact binding when usable, along with speaker-labeled captions. |
| Gameplay | Show four lanes with their shape and current binding, a stable hit line, readable hold tails, and brief timing feedback. Use a low-key beat pulse during the count-in and rests. |
| Bridge | Keep the lyric and dialogue band clear of the ledger. Pair the visible rows with large row counts and the updated packed tally. |
| Pause | Resume, Restart Number, Restart Shift, and Settings. The song and animations stop together. |
| Results | Accuracy, longest combo, cue breakdown, and actions to replay, practice, or return to title. Keep the bakery bench and the final paid order as background context. |

### Access options

- Remap all four lanes and the interaction control. Show the new binding in the chart immediately and provide keyboard and controller navigation through every screen.
- Offer a timing calibration from Settings and a short first-run prompt. Allow manual timing adjustments and separate visual alignment so display lag can be addressed independently.
- Label lanes with shapes, names, and layout positions. Color supplements those indicators. Add a high-contrast display and a lane-scale option.
- Caption spoken and sung lines with the speaker identified. Include meaningful sounds such as the roll dropping. Preserve song-time alignment and provide a size option that keeps the active HUD legible.
- Provide sliders for band, voices, work sounds, and beat guide. The optional beat guide plays distinct ticks on the main pulse.
- Offer reduced camera motion and an alternate cue view using fixed cells with filling timing rings. Keep the same action symbols and timings.
- Make the Story chart available from the first launch. It uses taps, longer judgment windows, and plenty of space between actions.
- Give the player control of dialogue advance outside the number. Inside the number, keep time-critical speech at its scored location and preserve the full transcript in Practice.

For a musical resume, show a two-beat count-in over the paused frame. If a hold is active, show its binding so the player can re-engage it during that count. Restore the audio, cue clock, and scene together at the frozen song position.

## 12. Progress, results, and replay

Play includes the opening and coda. Practice starts with Ruth's lane lesson and offers the Normal chart at the end. Replay Song starts at the beginning of the recording. The planned free-practice menu adds section starts after the player completes the number.

Show **Shift Complete** when the coda ends. Beneath it, report weighted accuracy, longest combo, and counts for On Beat, Close, and Miss. If the player wants to improve something specific, the results can point to the chart section with the lowest accuracy and offer to start practice there. Use the real song section name, such as **Bridge** or **First Refrain**.

The planned section practice supports a preparatory count and playback at 75%, 90%, or full speed. Starting a section reconstructs the relevant station. At the bridge, the tray has six and five, the dropped roll is already out of play, and the ledger still shows the premature packed tally. Practice scores stay on that session's results. Save best full-number results separately for each difficulty and chart revision, along with settings and completed-story status.

## 13. Implementation specification

### Runtime responsibilities

| Component | Responsibility |
| --- | --- |
| Audio transport | Schedule the aligned vocal and accompaniment together. Expose song position and support count-in, pause, restart, and section practice. |
| Adaptive mix | Fade each track's gain and distortion from recent note judgments while the transport runs. |
| Chart scheduler | Read beat-chart timing and expose upcoming input targets, hold tails, tutorial events, and cue-ready states. |
| Input judge | Convert timestamped presses and releases to the transport's timing space, match an eligible cue, and settle its judgment once. |
| Scene timeline | Run dialogue, camera, props, light transitions, and assured story outcomes from authored cues and chapter states. |
| Performer feedback | Choose play or recovery poses and foley for player input while maintaining the station's authored changes. |
| Presentation and saves | Handle screen navigation, captions, access settings, results, and local records. |

### Time and chart data

- Use the audio playback clock as the source of music time. Schedule sounds and timeline events from that clock. The game renders cue positions from the current song time each frame.
- Author the charts at 480 ticks per quarter note. A downbeat uses offset tick 0. A 2:1 swung offbeat uses offset tick 320. At 120 BPM a beat lasts 0.5 seconds and a bar lasts 2 seconds.
- Bar 1 starts 4.000 seconds into the master. For numbered bars, target seconds are **4 + 2 × (bar − 1) + 0.5 × (beat − 1 + offset ticks ÷ 480)**. Hold length uses the same beat grid. At a practice speed, the transport maps these target times into playback time and judges the input window in real milliseconds.
- A chart entry needs a stable ID, bar, beat, offset ticks, lane, and action type. A hold also stores its length in ticks. A separate scene cue uses the same time grid and a named animation, prop change, dialogue line, or camera event. Keeping the two data tracks separate lets the same story scene play correctly with every chart.
- Treat a positive calibrated input delay as an offset to subtract from the recorded input timestamp before judging it. Apply visual alignment only to the display. Flush pending input on a restart, then use future key transitions to arm new cues.
- Validate chart data at import. Check bounds, duplicate IDs, same-lane spacing, holds, the playable area after the count-in, and the clear windows around packed tally and dialogue events. Use a practice snapshot for every section start. Test each snapshot against the same state reached during a full playthrough.
- Store only one final result per cue. Continuous holds resolve at the tail or on a premature release. A queued miss at window expiry uses the same cue ID as a successful hit, so a late event cannot award credit twice.

### Narrative state

| State | Key state change | What moves play forward |
| --- | --- | --- |
| Arrival | Eli is hired and the order is visible. | Interaction and Ruth's dialogue |
| Reveal | Eli recognizes Slenderman and asks how he changed. | Slenderman's last spoken line triggers the count-in. |
| Prep | Bench actions prepare the rolls for baking. | Section boundary leading into the first refrain and turnaround |
| Packing | Twelve are available, then Eli's accidental drop leaves eleven. | Authored packing and loss events |
| Admission | Eli reports eleven and records the corrected working count. | Bridge dialogue and timed ledger event |
| Repair | The spare joins the order and twelve are counted and packed. | Reprise timeline |
| Delivery | Mrs. Alvarez receives the promised order. | Counter event |
| Close | Eli is invited back and the shift completes. | Coda dialogue, then results |

Keep the order ticket's requested quantity and the scene's current packed quantity as separate values. During the mistake, aim for clarity with three representations. The tray shows eleven available, the order ticket shows twelve requested, and the ledger briefly shows a premature twelve packed. Then visibly strike the earlier entry, write eleven, and record the verified twelve after adding the spare. Update all views of the count from the same scene state. If the score chart is disabled for a practice demonstration, the timeline still renders those changes.

## 14. Production plan and acceptance checks

### Content to make

| Area | Deliverable |
| --- | --- |
| Environment | One bakery set with an exterior threshold, prep bench and sink, oven and cooling ledge, packing ledge, and front counter. Predawn and opening light states. |
| Characters | Four character models or equivalent layered sprites. Full bench performance for Eli and Slenderman, short performance coverage for Ruth and Mrs. Alvarez. |
| Props | Bowl, scale, portioned dough, cooled roll variants, order and spare trays, ledger, bag and label, shop sign, kettle and cup, time card, and towel. |
| Animation | Four action families, a viable Slide hold, scene transitions, the drop and recovery sequence, handoff, and the coda. |
| Music and dialogue | One original number with aligned audio stems and three timing charts. Opening, bridge, handoff, and coda dialogue with a caption sheet. |
| Game systems | Input judgment and calibration, chart loading, scene timeline, menus, access settings, practice and replay, and local results. |

### Build order

1. **Prototype one phrase.** Use eight bars, temporary percussion, a bench silhouette, and Press and Fold. Prove that the judgment clock holds steady on different frame rates and that the kitchen actions feel good when they land on the beat.
2. **Play the bridge end to end.** Build bars 41–64 with temporary acting and sound. See the drop, read the two rows, hear Eli own the mistake, and see Slenderman supply the spare. Confirm the scene reads the same when the player misses the count rhythm.
3. **Record and stage the full number.** Lock tempo and bar lengths with a guide take. Block all camera changes and essential props to that grid. Record the final parts against the guide and reconcile their exported timing against the approved chart.
4. **Complete the shift.** Add the entry, reveal, handoff, and next-day invitation. Finish the three charts, captions, settings, and replay. Play the entire shift with keyboard and controller.
5. **Polish player comprehension.** Watch first-time players and revise the earliest point at which someone loses the beat, confuses whose order is on the tray, or misses the significance of the spare. Check the mix on speakers and headphones.

### Acceptance checks

- **Opening and character.** A first-time player can identify whose first job this is, who owns the shop, what Slenderman does, and why Eli is startled. Slenderman's answer leads directly into a joyful sung number after the spoken exchange.
- **Theme and causality.** A viewer can describe the missing roll, Eli's early mark in the ledger, his admission, and the action that makes the order whole. Eli has a clear reason to accept another shift.
- **Music.** The bar-1 downbeat is at 0:04.000, the bridge downbeat is at 1:40.000, and the number ends at 3:16.000. Spoken lines fit their reserved bars. The melody is memorable and the dry humor reads as part of a live stage performance. Players can hear a reliable pulse during the softest section.
- **Sync.** Test the first and last playable phrases at multiple frame rates, after calibration, and at each practice speed. Trigger a pause during a hold and resume. Confirm proper window behavior just inside and outside every scoring boundary.
- **Recovery.** Complete the number with accurate inputs, frequent misses, and zero chart inputs. In all three runs, confirm that the corrected total reaches twelve, the order is delivered, and the coda and results appear.
- **Readability.** Verify that crops preserve the cue lanes, captions, and both rows of bread. With sound muted, follow the beat guide visually and understand the plot through captions and props. Verify high contrast and remapped controls throughout the menus.
- **Replay and progress.** Restart the shift, restart the number, and start at the bridge in Practice. Verify initial prop state each time. Check that best results persist by chart and that a practice score leaves the full-number record intact.

## 15. Development brief

Build **Slenderman Gets a Job** as a short, single-player musical rhythm game set during Eli Turner's first shift at Morrow Street Bakery. Use this document's scene order, spoken opening, song structure, and one-morning scope. Slenderman is the capable senior baker who works at the bench and trains Eli. Ruth Bell runs the shop.

Build the bench prototype around Press, Fold, Slide, and Check. Drive the music, scene, and cue timing from a common audio clock. Stage the drop and bridge early, then build the complete shift around them. Show Eli checking off a dozen before he has counted, losing a roll, and telling Ruth exactly what happened. Have Slenderman give up the roll he saved for tea and let Eli verify and deliver the full order. Keep the work visible during the singing, and let Eli lead the first part of the reprise once he has taken responsibility.

Produce **Count It True** as an original, joyful period-inspired stage number. Give Slenderman a clear baritone, an audible band behind him, and space for the two characters to speak during the bridge. The game is ready when a first-time player can follow the bench work, hear the story through the performance, and deliver the order on every difficulty.
