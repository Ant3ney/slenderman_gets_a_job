# Slenderman Gets a Job

A four-lane Godot rhythm game set at Morrow Street Bakery. Open the bakery door on Eli Turner's first day, meet the crew, and play Press, Fold, Slide, and Check through the musical number. Practice starts directly at the song.

## Launch

Open [project.godot](project.godot) in Godot **4.7.2 Stable** and press **F5**. The project uses GDScript, the Compatibility renderer, and a 1280 × 720 viewport that scales as a unit. Use landscape orientation on a phone for a larger view.

Run the complete flow from the project folder with Godot.

    godot --path .

Use the mouse, arrow keys, Tab, Enter, or a controller’s D-pad and south face button in menus. Escape or the east face button goes back. During a song, press Escape, the controller Start button, or the on-screen Pause button. The game stays paused after the app loses focus or the browser tab is hidden until you choose Resume.

| Lane | Keyboard | Controller |
| --- | --- | --- |
| 1 | D | Left shoulder |
| 2 | F | West face button |
| 3 | J | South face button |
| 4 | K | Right shoulder |

The first keyboard press or click at the headphone screen enables browser audio. Settings use Godot’s local user data and are saved separately per browser origin. The browser shows physical key positions using US keyboard labels. A saved fullscreen preference takes effect at the next headphone-screen interaction when the browser supports it.

Press each lane as its note crosses the receptor. Hold a sustain until its tail reaches the line. Perfect covers the first 50 ms on either side of the note, Good covers the remaining window through 110 ms, and a miss resets the combo. Sustains settle once, with a 50 ms early-release allowance. A paused sustain gives you 180 ms to pick up the hold again after resuming.

Perfect earns 1,000 points and Good earns 700. Every ten consecutive hits raises the multiplier up to x4. Accuracy uses those same weights across the judged notes. Open **Settings → Timing Calibration** for the input and visual offsets. Positive input values compensate for late key presses. Positive visual values bring notes to the line sooner.

## Web export

Install the matching export templates in **Editor → Manage Export Templates**. The **Web** preset uses the single-threaded template and writes **builds/web/index.html**. Use the same preset from a terminal.

    godot --headless --path . --import
    godot --headless --path . --export-release Web builds/web/index.html
    python3 -m http.server 8000 --directory builds/web

Open **http://localhost:8000**. For a hosted build, publish the contents of **builds/web/** together on a static host with WebAssembly support. Serve the WASM file with the MIME type **application/wasm** and enable Brotli or gzip for the engine download. The preset works without cross-origin isolation headers. [Godot web export documentation](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html)

## Music mix

*There’s More to Do* plays from the supplied [vocals](assets/audio/music/theres_more_to_do_vocals.mp3) and [instrumental](assets/audio/music/theres_more_to_do_instrumental.mp3). Each shift starts with both tracks at their normal gains. Misses quiet the vocal, add distortion, and bring in static and eerie ambience. Hits clear the distortion and fade the interference as the mix recovers.

When the accompaniment fades out completely during play, the music stops and the Slenderman scare leads to **Shift Failed**. The **Sound effects** slider controls the ambience, static, and scare cue. Turn on **Reduced motion** to see the scare as a still frame.

Open [RhythmGame](scenes/gameplay/rhythm_game.tscn) in Godot and expand **Music Settings** in the Inspector to adjust gain, distortion, fade times, judgment thresholds, and cooldowns. Normal and reduced gain values are relative to the imported tracks, with a shared output trim for peak headroom.

Press **F2** during a desktop editor run, or open the Web export with **`?music_debug`** in the URL, to see Music Debug. Choose a stage to hear it and inspect both tracks' live gain, distortion, and position. Manual collapse lets you audition the muted accompaniment and recovery. The vocal enters around 23 seconds. **Auto** hands the mix back to note judgments. The seek buttons move both tracks by 15 seconds and start scoring from the new position.

### Manage the recordings

Open [the shared recording resource](resources/audio/bakery_shift.tres) in the Inspector. **Vocals** and **Instrumental** accept non-looping MP3s with a shared start and length. Disable **Use Stems** to listen to the original full-song MP3. The same fallback plays if either stem is missing. **Title** and **Credits** supply the names shown across the menus and HUD.

Check chart timing against the replacement audio before exporting. The [song clock](scripts/audio/song_clock.gd) uses the Godot mixer on native builds and Web Audio’s output clock in browsers. The highway, judgments, and cinematic timeline all read that clock.

## Art and branding

The title, menu, bench, and secondary screen images are original illustrations made for this project. Replace an image at its existing path or assign a new **Backdrop** texture in its scene. Keep the title artwork open on the left and put the bakers’ hands above the gameplay HUD. Assign a studio image to **Studio Logo** in [LogoIntro](scenes/startup/logo_intro.tscn) to replace the temporary Anthony’s Games wordmark. The headphone image is set on [HeadphoneRecommendation](scenes/startup/headphones.tscn).

[Art inventory and generation prompts](docs/art-direction.md) records the source and role of each image. [The shared theme](resources/themes/bakery.tres) styles the menus and HUD. Font licenses are included in [assets/fonts/](assets/fonts/).

## Edit the chart

The [Standard chart](resources/charts/slenderman_standard_draft.chart.json) is a playable revision of the supplied 546-note draft. It uses the recording's measured attacks, with 22 holds and 13 chords among its 562 notes. Practice plays the same chart and displays a separate set of results for that run.

Every note has a timestamp in seconds and a zero-based lane from 0 through 3. Notes use `type` of `tap` or `hold`. Holds also include a positive `duration` in seconds. Give notes distinct IDs and give simultaneous notes on different lanes the same timestamp. The optional `beat_markers` array contains timestamps for visible guides. The [loader](scripts/gameplay/beatmap_loader.gd) checks the chart's time bounds and overlapping notes within each lane.

The [bakery sequence](scripts/gameplay/bakery_sequence.gd) plays the voiced opening and coda with captions. The bench tap starts the song and fades in the note highway. Use **Skip** beside **Pause** to jump from the opening to the song or from the coda to Results. The [cinematic director](scripts/gameplay/cinematic_director.gd) uses the song clock to advance the [artwork and order ledger cues](scripts/gameplay/bakery_screenplay.gd). Notes and sustains remain playable through the dropped-roll scene. The [screenplay](ai_context/bakery-screenplay.md) includes the dialogue, storyboard, and shot prompts.

Run the rhythm rules checks from the project folder after changing the chart, timing, or scoring.

    godot --headless --path . res://tests/rhythm_rules.tscn

## AI Context

Start at the [AI Context index](ai_context/index.md) and read the routes relevant to your task. Check documented claims against the current implementation. When durable project knowledge changes, update the narrowest relevant document and its parent route as needed. Keep secrets out of context documents. [Agent instructions](AGENTS.md)
