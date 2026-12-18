# We March Until It’s Done

The [ninth shift](../scenes/gameplay/march.tscn) follows Freddy’s Creed. The [manifest](../assets/audio/dialogue/march/audio_manifest.json) identifies the [recording](../resources/audio/march.tres) by SHA-256 and lists the spoken takes. Keep the chart revision `march-full-1` tied to that recording. The MP3 header reports 282.144 seconds. The decoded stereo audio runs 282.120 seconds.

## Cue times

Use the [vocal map](../scripts/gameplay/march/military_vocal_map.gd) for the 104 line intervals. Each exchange has an officer call (`O`) and a reply from the ranks (`R`). `ANCHORS` gives the attacks within each line. The [timeline](../scripts/gameplay/march/timeline.gd) advances the column 0.64 metres every two pulses in `BEATS`. A fixed tempo will drift.

| Practice choice | First call | Call time in seconds | Salute reply in seconds |
| --- | --- | ---: | ---: |
| Arrival | C1.01.O | 11.620 | 63.890 |
| Clearing town | C2.01.O | 95.200 | None |
| The officer | C3.01.O | 159.270 | 201.015 |
| Dawn | C4.01.O | 222.220 | 257.080 |

Arrival starts at zero. The other starts play three seconds of unscored music with the entrance pose held. The [controller](../scripts/gameplay/rhythm_game_controller.gd) counts any remaining pickup toward the pause countdown. The final reply runs from 274.560 to 277.285 seconds. Keep the tap on “done” at 276.685 and the drum at 280.880. The [sequence](../scripts/gameplay/march/performance.gd) waits for the recording to end before the [spoken return](../scripts/gameplay/march/dialogue.gd).

## Staging and tests

Use the [storyboard](../docs/art-style/march/storyboard.png) and [shot directions](../docs/art-style/march/prompt.txt) with the [camera](../scripts/gameplay/march/camera.gd). The [stage](../scripts/gameplay/march/staging.gd) samples the [street](../scripts/gameplay/march/town.gd), [company](../scripts/gameplay/march/company.gd) and camera from one cue. Check the [lift and release](../scripts/gameplay/march/intruder.gd) through exchanges 29 and 30, then seek back through both. The officer keeps the rifle in his other hand. Check the flag above the ranks in exchanges 9, 37 and 48 with captions visible.

Run the [regression scene](../tests/march.tscn) after changing timing or staging. Its [checks](../tests/march.gd) cover all five charts, remapped keys, controller and touch events, dialogue, practice restarts, reduced settings and the ending after both perfect and missed inputs.
