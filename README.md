# Slenderman Gets a Job

A four-lane Godot rhythm game set at Morrow Street Bakery. Meet the crew on Eli Turner's first day, then return for market day in The Morning Rush. Slender Must Fall takes the third shift to an abandoned party restaurant. For the fourth, return to the bench for Take It Easy, Do It Well. In The Weight of a Name, Eli joins Slenderman for a quiet break outside the bakery. In The Confrontation, a customer recognizes Slenderman at the counter. Let the Night Unfold follows him outside into the passage. In Freddy’s Creed, Freddy leads the monsters in a waltz through town. In We March Until It’s Done, the officer and his men arrive to get the townspeople home. The Trial of Slenderman opens at dawn, with another batch of bread on the bench and a crowd at the door. In I Choose the Truth, the Accuser takes the stand. Back at the bakery, Ruth breaks the silence in We Shall Rise With Each New Dawn.

## Launch

Open [project.godot](project.godot) in Godot **4.7.2 Stable** and press **F5**. The project uses GDScript, the Compatibility renderer, and a 1280 × 720 viewport that scales as a unit. The phone browser edition plays in landscape. A supported browser can lock the orientation after a tap. Turning a phone to portrait during a shift pauses the performance.

Run the complete flow from the project folder with Godot.

    godot --path .

Use the controller’s D-pad or left stick to move through menus. Select with **A** on Xbox and Switch or **×** on PlayStation. Go back with **B** or **○**. Gamepads with position labels use the bottom face button to select and the right face button to go back. The mouse, arrow keys, Tab, Enter, and Escape also work. During a song, press Escape, the controller’s Start, Menu, Options, or **+** button, or the on-screen Pause button. The game waits for Resume after it loses focus.

| Lane | Keyboard | Xbox | PlayStation | Switch | Other gamepads |
| --- | --- | --- | --- | --- | --- |
| Press | D | LB | L1 | L | Left shoulder |
| Fold | F | D-pad Down | D-pad Down | D-pad Down | D-pad Down |
| Slide | J | A | × | B | Bottom face |
| Check | K | RB | R1 | R | Right shoulder |

Rest your index fingers on the shoulders and your thumbs on D-pad Down and the bottom face button. All four lanes can be pressed and held together. Button prompts appear on the moving notes and at the hit line, and follow the last input used. The game uses the controller mappings provided by Godot and the browser. [Godot controller support](https://docs.godotengine.org/en/4.7/tutorials/inputs/controllers_gamepads_joysticks.html)

The first keyboard press or click at the headphone screen enables browser audio. Settings use Godot’s local user data and are saved separately per browser origin. The browser shows physical key positions using US keyboard labels. A saved fullscreen preference takes effect at the next headphone-screen interaction when the browser supports it.

Press each lane as its note crosses the receptor. Hold a sustain until its tail reaches the line. Perfect covers the first 50 ms on either side of the note, Good covers the remaining window through 110 ms, and a miss resets the combo. Sustains settle once, with a 50 ms early-release allowance. A paused sustain gives you 180 ms to pick up the hold again after resuming.

Perfect earns 1,000 points and Good earns 700. Every ten consecutive hits raises the multiplier up to x4. Accuracy uses those same weights across the judged notes. Open **Settings → Timing Calibration** for the input and visual offsets. Positive input values compensate for late key presses. Positive visual values bring notes to the line sooner. On the Web, increase **Audio delay** if the notes or stage move before you hear the music.

## Theater Mode

Choose **Theater Mode** from the main menu and pick any shift. The opening, song and ending play automatically with the usual stage, captions and playback controls. The mode hides the note lanes and key prompts and returns to the shift list at the end.

## Practice with Ruth

Choose **Practice → Start Lesson**. Ruth explains each lane and the game highlights its band, labels the moving note with your current key or button, and waits for you at the hit line. Try Press, Fold, Slide, and Check in order, then practice holding Slide through its tail and playing the lanes in a mixed order. Choose **Play Song** at the end to play the Normal chart.

## Web export

Install the matching export templates in **Editor → Manage Export Templates**. The **Web** preset uses the single-threaded template and writes **builds/web/index.html**. Use the same preset from a terminal.

    godot --headless --path . --import
    godot --headless --path . --export-release Web builds/web/index.html
    python3 -m http.server 8000 --directory builds/web

Open **http://localhost:8000** for local play.

For a hosted build, pass the game's public URL to the [deployment export](scripts/export_web.py). Use the full path if the game is hosted in a subdirectory.

    python3 scripts/export_web.py https://games.example.com/slenderman/

The export writes Open Graph and X share card tags to `index.html` and places the [cover image](assets/branding/web/slenderman-gets-a-job-preview.png) beside it. Publish the contents of **builds/web/** together on a static host with WebAssembly support. Serve the WASM file with the MIME type **application/wasm** and enable Brotli or gzip for the engine download. The preset works without cross-origin isolation headers. [Godot web export documentation](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html)

### Vercel

Vercel builds the GitHub repository with [the Web build script](scripts/build_vercel.sh) and serves `builds/web/`. The script uses Godot 4.7.2 and its single-threaded Web template. On Linux, run `bash scripts/build_vercel.sh` with those installed to reproduce the static export locally.

### itch.io cover

Use the [itch.io thumbnail](assets/branding/web/slenderman-gets-a-job-itch-cover.png) for **Cover image** on the game's itch.io edit page. [itch.io creator guide](https://itch.io/docs/creators/getting-started#basic-information)

## Windows export

Use the **Windows Desktop** preset with the matching Godot release template.

    mkdir -p builds/windows
    godot --headless --path . --export-release "Windows Desktop" "builds/windows/Slenderman Gets a Job.exe"

Keep the executable and its PCK file in the same directory when distributing the build.

## Slender Must Fall

Choose **Play → Slender Must Fall** and pick a difficulty, or choose **Next Shift** after The Morning Rush to keep your difficulty. **Skip** jumps from the tea break to the instrumental intro. **CC** toggles the lyrics and speaker names.

The first note reaches the line on “Lights” at 17.47 seconds. Keep playing through the rests between singers and the orchestral ending. Super Easy ends with a tap on the last chord. On the other four difficulties, hold the chord as it fades. The [cue sheet](scripts/gameplay/tribunal/cue_sheet.gd) and [charts](resources/charts/) follow the same [stereo recording](resources/audio/slender_must_fall.tres).

## Take It Easy, Do It Well

Choose **Play → Take It Easy, Do It Well** or **Next Shift** after Slender Must Fall. **Next** advances one spoken line or reaction. **Skip** jumps to the song or from the tea break to Results. **CC** toggles the sung lyrics and speaker names.

Play your first note about three seconds into the instrumental. Press and fold the dough, slide the trays and check the tags. Eli's hands respond in the lower right. After three misses, the next lane lights up to help you get back in time. The crew finishes the order and sits down for tea at every score.

On the difficulty screen, choose **Practice**, cycle the movement and speed buttons, then pick a difficulty. Practice runs from that section through the end at 75%, 90%, or full speed. **Restart** and **Replay Song** keep your choices. Super Easy and Easy allow 85 ms for Perfect and 170 ms for Good on this shift.

## The Weight of a Name

Choose **Play → The Weight of a Name** and pick a difficulty. **Next Shift** after a full run of Take It Easy, Do It Well keeps your difficulty.

The first note lands 3.425 seconds into the [aria](resources/audio/weight_of_a_name.tres). Super Easy uses the two middle lanes. Easy adds the outer lanes. Both use single taps with 85 ms for Perfect and 170 ms for Good. Normal adds holds and chords. Hard follows more of the orchestral runs. On Super Hard, keep holding the long notes while you play the other lanes.

The conversation advances on its own. **Next** advances one line or action. **Skip** takes you from the opening to the song or from the coda to Results. Use **CC** or **C** during the song to toggle lyrics. The full recording and closing conversation play at any score.

The first forest recording starts 34 seconds into the song. Keep playing the lanes as the camera runs through the woods. The people holding the flashlights pick up the drawings automatically. **Reduced motion** keeps each shot still through the chase, the fire and the sunrise.

## The Confrontation

Choose **Play → The Confrontation** or **Next Shift** after The Weight of a Name. Check the last batch with **K**, then slide the rabbit roll to Ruth with **J**. After the bell, steady the tray with **D**, slide it onto the ledge with **J**, then check the counter with **K**. The prompts follow your bindings. **Assist** appears after six seconds if you need it.

Follow the Accuser on the left pair of lanes and Slenderman on the right. Super Easy uses one key per voice. Easy uses all four lanes. Normal adds paired taps, Hard adds faster runs, and Super Hard combines rapid exchanges and two-hand chords. Your timing affects your score. The apology and closing scene play at any score. Look toward the door with **Check** or wait four seconds, then choose **Continue**.

Choose **Practice** on the difficulty screen to start at Recognition, Testimony, Provocation or Apology. Try the last exchange at 75%, 90% or full speed. **Reduced motion** steadies the camera. **Reduced effects** softens the storm.

Run the [duet checks](tests/confrontation.gd) from the project folder.

    godot --headless --path . res://tests/confrontation.tscn

## Let the Night Unfold

Choose **Play → Let the Night Unfold** or **Next Shift** after The Confrontation. Press **J** to walk to the lantern, **K** to turn toward Freddy and **J** to leave at the end. You can also tap the prompt, confirm with a controller or wait. The prompts follow your bindings.

Watch the three dots for the first two bars. Freddy sings first on **J** and **K**. The Accuser answers on **D** and **F**. Super Easy uses one key per singer. Easy adds offbeats. From Normal up, the other hand joins in on orchestral accents. Play both notes together when they line up. Hard and Super Hard add short sixteenth-note runs as the crowd closes in.

**C** or **CC** toggles the lyrics. All five difficulties play the full recording. Timing changes your score while the monsters follow the music.

Choose **Practice** for Passage, The warning, Refusal, One word or Confession at 75%, 90% or full speed. **Reduced motion** steadies the camera and quiets the crowd. **Reduced effects** removes focus blur and the moving light on the monsters.

Run the [alley checks](tests/night.gd) from the project folder.

    godot --headless --path . res://tests/night.tscn

## Freddy’s Creed

Choose **Play → Freddy’s Creed** or **Next Shift** after Let the Night Unfold. The opening ends with a reminder of your lane bindings. Press Ready or wait for the music. The first tap comes with Freddy’s whisper about 12 seconds in.

Use **D F J K**, your remapped keys, the controller or the touch lanes. Tap both notes together when they line up. **C** or **CC** toggles lyrics. All five difficulties include both halves of the 6:10 recording. Your timing changes your score. The company finishes the number even if you miss every note.

**Practice** offers eight starts at 75%, 90% or full speed. Pick Reprise for the second half or One name for the final two verses. **Reduced motion** steadies the camera. **Reduced effects** removes the gold flare and dims the flames.

Run the [town checks](tests/creed.gd) from the project folder.

    godot --headless --path . res://tests/creed.tscn

## We March Until It’s Done

Choose **Play → We March Until It’s Done** or **Next Shift** after Freddy’s Creed. The drums give you the first taps before the officer sings. Follow the calls and replies with **D F J K**, your remapped keys, a controller or the touch lanes. Hold long notes to the end of their tails. Press **C** or tap **CC** to toggle lyrics.

All five difficulties cover the entire 4:42 song. Your timing changes your score. The rescue and the morning scene play even if you miss every note.

In **Practice**, choose **Arrival**, **Clearing town**, **The officer** or **Dawn** at 75%, 90% or full speed. Arrival starts with the drums. The later sections give you three seconds of music before scoring begins. Pause and resume for a count-in.

Run the [march checks](tests/march.gd) from the project folder.

    godot --headless --path . res://tests/march.tscn

## The Trial of Slenderman

Choose **Play → The Trial of Slenderman** or **Next Shift** after We March Until It’s Done. **Next** advances one spoken line or action. **Skip** goes straight to the song.

| Difficulty | What to play |
| --- | --- |
| Easy (Story) | Single taps on the strongest beats and words |
| Normal (Standard) | Offbeats, pairs and short holds |
| Hard (Showtime) | Fast runs, chords and other notes during holds |

Super Easy carries over to Easy. Super Hard carries over to Hard. Keep playing through the witnesses' memories and the final doorway shot. Press **C** or tap **CC** to toggle lyrics. The same testimony plays at every score.

Choose **Practice** to start at Opening, Commander, Reprise, Bakers or Confession. The last four starts give you a three-second pickup. Choose 75%, 90% or full speed, then a difficulty. Only a full performance marks the shift complete.

Run the [courtroom checks](tests/courtroom.gd) after editing the [vocal timings](scripts/gameplay/courtroom/courtroom_vocal_map.gd) or [charts](docs/courtroom-chart-audit.md).

    godot --headless --path . res://tests/courtroom.tscn

## I Choose the Truth

Choose **Play → I Choose the Truth** or **Next Shift** after The Trial of Slenderman. Listen for the footsteps. **Next** advances one action or line. **Skip** takes you straight to the music or from the ending to Timing.

Play the Accuser’s solo across all four lanes, from the cello pickup to the last chord. Easy (Story) has 372 taps. Normal (Standard) adds pairs and holds for 620 targets. Hard (Showtime) has 1,077 targets, including every sung word. **C** or **CC** toggles the lyrics. Your score leaves the verdict and the walk home unchanged.

Choose **Practice** for Oath, Memories, Grief, Revelation, The plan or Truth at 75%, 90% or full speed. **Reduced motion** steadies the camera. **Reduced effects** softens the entrance light and the storm.

Check the [chart audit](docs/truth-chart-audit.md) and [in-game shots](docs/art-style/truth/storyboard.jpg) when changing the [testimony](ai_context/truth.md). Run the [level checks](tests/truth.gd) from the project folder.

    godot --headless --path . res://tests/truth.tscn

## We Shall Rise With Each New Dawn

Choose **Play → We Shall Rise With Each New Dawn** or **Next Shift** after I Choose the Truth. The quiet opening lasts 65 seconds. **Next** advances one action or line. **Skip** takes you to the song or from the closing scene to Timing.

Play the strings before Ruth starts singing. **C** or **CC** toggles the lyrics. Keep playing through the applause and the lift. Easy (Story) has 380 taps. Normal (Standard) has 665 targets, including pairs and holds. Hard (Showtime) has 1,125 targets and covers every sung word. On Normal and Hard, hold the last chord as it fades.

Choose **Practice** for Opening, The broom, Eli, The bench, Ensemble, Finale or Applause at 75%, 90% or full speed. Every start after Opening gives you three seconds before scoring begins. **Reduced motion** turns off the handheld camera and sweeping lights. **Reduced effects** dims the stage lights.

Check the [chart audit](docs/ruth-chart-audit.md) and [in-game shots](docs/art-style/ruth/storyboard.jpg) when changing the [bakery staging](ai_context/ruth.md). Run the [level checks](tests/ruth.gd) from the project folder.

    godot --headless --path . res://tests/ruth.tscn

## Music mix

The first two songs play from separate vocal and instrumental stems. By default, the mix stays clean through three net misses. The fourth starts lowering the vocal. Further misses add distortion and bring up the static and eerie ambience. Hits offset misses and restore the mix.

After the first vocal fade starts, misses count half as much toward deterioration for the first 40 seconds of the song. They return to full weight over the next eight seconds. At full weight, advancing another stage takes four net misses.

Slender Must Fall uses one stereo track. Misses build static and ambience while the full mix plays. On the first three shifts, reaching musical collapse stops the song and triggers the scare before **Shift Failed**. The **Sound effects** slider controls the ambience, static, and scare cue. Turn on **Reduced motion** to see the scare as a still frame.

Open [RhythmGame](scenes/gameplay/rhythm_game.tscn) in Godot and expand **Music Settings** in the Inspector to adjust gain, distortion, fade times, judgment thresholds, and cooldowns. Normal and reduced gain values are relative to the imported tracks, with a shared output trim for peak headroom.

Press **F2** during a desktop editor run, or open the Web export with **`?music_debug`** in the URL, to see Music Debug. Choose a stage to hear it and inspect both tracks' live gain, distortion, and position. Manual collapse lets you audition the muted accompaniment and recovery. The vocal enters around 23 seconds. **Auto** hands the mix back to note judgments. The seek buttons move both tracks by 15 seconds and start scoring from the new position.

### Manage the recordings

Open the recording resource for [There’s More to Do](resources/audio/bakery_shift.tres) or [Knead and Shape](resources/audio/morning_rush.tres) in the Inspector. **Vocals** and **Instrumental** accept non-looping MP3s with a shared start and length. Disable **Use Stems** to listen to the original full-song MP3. The same fallback plays if either stem is missing. **Title** supplies the name shown on the HUD and Results.

Check chart timing against the replacement audio before exporting. The [song clock](scripts/audio/song_clock.gd) uses the Godot mixer on native builds and Web Audio’s output clock in browsers. The highway, judgments, and cinematic timeline all read that clock.

## Art and branding

The title, menus and secondary screens use original illustrations. All twelve shifts run in live 3D. The [shot images and screenplay](ai_context/presentation.md) set the composition, props and lighting for each scene. To change a performance, edit the corresponding staging script and check the result with the note lanes visible. Keep the title artwork open on the left and put the bakers’ hands above the gameplay HUD. Assign a studio image to **Studio Logo** in [LogoIntro](scenes/startup/logo_intro.tscn) to replace the temporary Anthony’s Games wordmark. The headphone image is set on [HeadphoneRecommendation](scenes/startup/headphones.tscn).

[Art inventory and generation prompts](docs/art-direction.md) records the source and role of each image. [The shared theme](resources/themes/bakery.tres) styles the menus and HUD. Font licenses are included in [assets/fonts/](assets/fonts/).

## Edit the chart

Choose **Play**, pick a shift, then select a difficulty. Normal is recommended and starts in focus. Super Easy uses two lanes for single taps, Easy leaves more space, and Hard and Super Hard add faster phrases and more chords. The [chart folder](resources/charts/) holds five difficulties for each of the first nine shifts and three for each of the last three shifts. Restart, retry, and replay keep the song and difficulty. **Next Shift** carries the difficulty into the next song.

Every note has a timestamp in seconds and a zero-based lane from 0 through 3. Notes use `type` of `tap` or `hold`. Holds also include a positive `duration` in seconds. Give notes distinct IDs and give simultaneous notes on different lanes the same timestamp. The optional `beat_markers` array contains timestamps for visible guides. The [loader](scripts/gameplay/beatmap_loader.gd) checks the chart's time bounds and overlapping notes within each lane.

The [bakery sequence](scripts/gameplay/bakery_sequence.gd) plays the voiced opening and coda with captions. The bench tap starts the song and fades in the note highway. Use **Skip** beside **Pause** to jump from the opening to the song or from the coda to Results. The [cinematic director](scripts/gameplay/cinematic_director.gd) uses the song clock to advance the [camera and order ledger cues](scripts/gameplay/bakery_screenplay.gd). Notes and sustains remain playable through the dropped-roll scene. The [screenplay](ai_context/bakery-screenplay.md) includes the dialogue, storyboard, and shot prompts.

The Morning Rush begins with a [voiced Tuesday cold open](scripts/gameplay/morning_rush_opening.gd). Catch up with the crew, discover the unexpected market crowd, and watch Slenderman coach Eli through the work before the song starts. The [song timeline](scripts/gameplay/morning_rush_screenplay.gd) handles market-day shots, pending orders, and unscored choir and finale passages.

Run the rhythm rules checks from the project folder after changing the chart, timing, or scoring.

    godot --headless --path . res://tests/rhythm_rules.tscn

## AI Context

Start at the [AI Context index](ai_context/index.md) and read the routes relevant to your task. Check documented claims against the current implementation. When durable project knowledge changes, update the narrowest relevant document and its parent route as needed. Keep secrets out of context documents. [Agent instructions](AGENTS.md)
