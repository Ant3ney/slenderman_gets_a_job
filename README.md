# Slenderman Gets a Job

A Godot 4 foundation for the musical rhythm comedy set at Morrow Street Bakery. The preview brings Eli Turner and Slenderman to the prep bench with four playable input lanes. This build is unscored.

## Launch

Open [project.godot](project.godot) in Godot **4.7.2 Stable** and press **F5**. The project uses GDScript, the Compatibility renderer, and a 1280 × 720 viewport that scales as a unit. Use landscape orientation on a phone for a larger view.

Run the complete flow from the project folder with Godot.

    godot --path .

Use the mouse, arrow keys, Tab, Enter, or a controller’s D-pad and south face button in menus. Escape or the east face button goes back. During the preview, press Escape, the controller Start button, or the on-screen Pause button. The preview stays paused after the app loses focus or the browser tab is hidden until you choose Resume.

| Bench action | Keyboard | Controller |
| --- | --- | --- |
| Press | D | Left shoulder |
| Fold | F | West face button |
| Slide | J | South face button |
| Check | K | Right shoulder |

The first keyboard press or click at the headphone screen enables browser audio. Settings use Godot’s local user data and are saved separately per browser origin. The browser shows physical key positions using US keyboard labels. A saved fullscreen preference takes effect at the next headphone-screen interaction when the browser supports it.

## Web export

Install the matching export templates in **Editor → Manage Export Templates**. The **Web** preset uses the single-threaded template and writes **builds/web/index.html**. Use the same preset from a terminal.

    godot --headless --path . --import
    godot --headless --path . --export-release Web builds/web/index.html
    python3 -m http.server 8000 --directory builds/web

Open **http://localhost:8000**. For a hosted build, publish the contents of **builds/web/** together on a static host with WebAssembly support. Serve the WASM file with the MIME type **application/wasm** and enable Brotli or gzip for the engine download. The preset works without cross-origin isolation headers. [Godot web export documentation](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html)

## Finished recording

The supplied master, *There’s More to Do*, is bundled unchanged. The recording runs 4:00. The design document calls the planned number *Count It True* and gives a proposed structure. Use the supplied recording when establishing the chart’s title and timing.

### Replace the master

1. Copy the approved, unmodified master into [assets/audio/music/](assets/audio/music/). Godot can import an existing MP3, Ogg Vorbis, or WAV. Keep looping, trimming, and normalization disabled.
2. Open [the shared recording resource](resources/audio/bakery_shift.tres) in the Inspector. Assign the imported stream to **Audio**. **Title** and **Credits** supply the names shown across the menus and HUD.
3. Run the game and choose **Play**. Playback starts after the scene fades in. At the end of the actual stream, the game opens **Shift Complete**. Re-export when the recording is assigned.

[SongTransport](scripts/audio/song_transport.gd) controls one music player. Its position and duration come from the audio stream and playback backend. The sound effects have a separate bus from the song. If the **Audio** slot is empty, the preview still lets players try the bench controls and reports that the recording is unavailable.

## Art and branding

The title, menu, bench, and secondary screen images are original illustrations made for this project. Replace an image at its existing path or assign a new **Backdrop** texture in its scene. Keep the title artwork open on the left and put the bakers’ hands above the gameplay HUD. Assign a studio image to **Studio Logo** in [LogoIntro](scenes/startup/logo_intro.tscn) to replace the temporary Anthony’s Games wordmark. The headphone image is set on [HeadphoneRecommendation](scenes/startup/headphones.tscn).

[Art inventory and generation prompts](docs/art-direction.md) records the source and role of each image. [The shared theme](resources/themes/bakery.tres) styles the menus and HUD. Font licenses are included in [assets/fonts/](assets/fonts/).

## Continue rhythm development

[The Ultra Game Design Document](docs/Slenderman_Gets_a_Job_Ultra_Game_Design_Document.md) defines the story, action order, and planned chart. Verify the approved recording’s actual downbeats, section boundaries, and ending before authoring cues in **resources/charts/**. Drive rendering and input judgments from **SongTransport.position()**. Keep scene cues, caption events, and scored cues as separate data over that position. Use [GamePrefs](scripts/core/game_prefs.gd) for timing-calibration persistence once a real calibration flow exists.

The preview reserves a caption band and timing-feedback area in [GameplayPreview](scripts/gameplay/gameplay_preview.gd) and a performance area on the [results screen](scripts/ui/playbill.gd). Practice currently runs the full unscored preview. Timing judgments, beat charts, calibration, story sequences, and section practice are future work.
