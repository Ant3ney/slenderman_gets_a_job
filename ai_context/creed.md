# Freddy’s Creed

The [eighth shift](../scenes/gameplay/creed.tscn) uses the full [recording](../resources/audio/creed.tres). The [manifest](../assets/audio/dialogue/creed/audio_manifest.json) identifies the master by hash and lists the seven spoken takes. Keep the five [charts](../scripts/gameplay/rhythm_difficulty.gd) on the same master revision.

## Where to cut

The [cue sheet](../scripts/gameplay/creed/cue_sheet.gd) lists six vocal entrances per verse. Verses 1 through 16 follow the main screenplay. Verses 17 through 32 follow Appendix A. Use the line times for cuts and captions. The dancers follow the separate beat markers as the orchestra speeds up.

| Recording time in seconds | Cue |
| --- | --- |
| 11.610 | Freddy whispers the first scored line. |
| 46.565 | The first chorus takes the street. |
| 181.235 to 183.800 | Hold the full company through the first accusation. |
| 189.645 | Cut to the second whisper in another lane. |
| 342.470 to 350.035 | Keep the final words on screen. The last vocal tap falls at 349.680. |
| 366.000 | Score the final orchestral accent. Let the last laugh and the rest of the recording play before the coda. |

## Stage and rehearsal

Use the [storyboard](../docs/art-style/creed/storyboard.png) and [shot directions](../docs/art-style/creed/prompt.txt) for framing. The [stage](../scripts/gameplay/creed/staging.gd) samples the [town](../scripts/gameplay/creed/town.gd), [company](../scripts/gameplay/creed/company.gd) and [camera](../scripts/gameplay/creed/camera.gd) from the same song time. [Freddy’s steps](../scripts/gameplay/creed/showman.gd) and the [chorus](../scripts/gameplay/creed/waltz.gd) share the tribunal rig. The clown speaks the monster’s two lines. [Spoken cues](../scripts/gameplay/creed/dialogue.gd) run outside the music clock.

The [timeline](../scripts/gameplay/creed/timeline.gd) maps the eight practice choices to verse entrances. Except for Overture, each starts with three seconds of unscored music. The [sequence](../scripts/gameplay/creed/performance.gd) holds the opening pose until scoring starts. The [regression scene](../tests/creed.tscn) checks coverage, inputs, practice seeks, singer framing and the ending on perfect and all-miss runs.
