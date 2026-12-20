# I Choose the Truth chart audit

Showtime asks for **58 presses in its busiest ten seconds**, beginning at 147.350 as the Accuser holds “town.” The Confrontation reaches 56 on Super Hard. Showtime puts a target on every one of the 250 marked word attacks. All three charts play all 40 phrases, including the quiet piano passage where the witness admits what he agreed to do.

## Recording and timing

The [supplied stereo master](../assets/audio/music/truth.mp3) decodes to 12,403,200 samples per channel at 48 kHz. Godot reads 258.400 seconds. The [entrance cue](../assets/audio/music/truth_entrance.mp3) decodes to 25.325 seconds at 44.1 kHz. Both files differ from the filenames in the screenplay. The recording specified with the level request takes precedence. The separate stinger plays during the approach only.

I listened through the recording, then checked clipped words and phrase boundaries against a locally isolated vocal track. The [score](../scripts/gameplay/truth/score.gd) gives absolute seconds from playback start. The [audio manifest](../assets/audio/dialogue/truth/audio_manifest.json) lists the pickup relative to the closest beat, vocal boundaries, word attacks, camera cuts and effect states for each phrase. Each ID maps to one occurrence, sung by the Accuser. I heard no missing line or repeated stanza. Several “He” pickups have a hiss, especially at T01.C, where the first word can sound like “She.” The captions keep the written pronoun. T06.D begins with a rolled pickup before the full “Freddy” syllable. Word attacks are listening estimates checked against the spectrogram.

I measured spectral changes in 5 ms steps on the mix and separated parts. Cello attacks, woodwind answers, string subdivisions and bass accents set the playable pulse. Beat markers interpolate between local anchors, including the slowing close. The [stage timeline](../scripts/gameplay/truth/timeline.gd) takes its pressure, folds and reactions from the same phrase and word times. No separated audio ships with this number.

| Cue | Seconds | What to listen for |
| --- | ---: | --- |
| IN00 | 2.195 | First scored cello figure, then the low accent at 2.935 |
| T01.A | 5.245 | First sung “I” after the oath |
| T04.D | 94.510 | “I'd give all I have” through “her” at 98.930 |
| T05.A | 101.195 | Quieter tenor with strings still moving underneath |
| T06.D | 142.015 | First sound of Freddy's name, then the full syllable near 142.455 |
| T08.A | 173.345 | “He wanted me to lie” over sparse accompaniment |
| T08.D | 191.865 | “Slenderman” and the return of the orchestra |
| T10.C | 239.005 | “Truth” after the long “choose” |
| T10.D | 240.775 | “Judge” as the backing drops away, then “did” at 246.675 |
| TAIL | 247.865 | The string run starts just before the final vowel fades |
| Final chord | 253.245 | Story taps the chord. The other charts hold until 256.905. |

## Targets by movement

Each cell gives scored presses and presses per second, from the cue to the next row. The tail includes the decay through the end of the file. Each chart records its source hash and revision `truth-full-1`. A hold scores once and a pair scores twice.

| Movement | Start (s) | [Story](../resources/charts/truth_easy.chart.json) | [Standard](../resources/charts/truth_normal.chart.json) | [Showtime](../resources/charts/truth_hard.chart.json) |
| --- | ---: | ---: | ---: | ---: |
| Intro | 0.000 | 4 (0.76/s) | 6 (1.14/s) | 9 (1.72/s) |
| T01 Testimony | 5.245 | 29 (1.22/s) | 42 (1.77/s) | 62 (2.61/s) |
| T02 Memories | 29.015 | 32 (1.31/s) | 56 (2.30/s) | 80 (3.28/s) |
| T03 Sorrow | 53.375 | 37 (1.56/s) | 57 (2.40/s) | 115 (4.84/s) |
| T04 Grief | 77.140 | 40 (1.66/s) | 69 (2.87/s) | 123 (5.11/s) |
| T05 Reflection | 101.195 | 36 (1.51/s) | 59 (2.47/s) | 93 (3.89/s) |
| T06 Revelation | 125.105 | 38 (1.58/s) | 68 (2.83/s) | 128 (5.33/s) |
| T07 Approach | 149.120 | 38 (1.57/s) | 68 (2.81/s) | 128 (5.28/s) |
| T08 Instructions | 173.345 | 30 (1.25/s) | 47 (1.96/s) | 69 (2.88/s) |
| T09 Conspiracy | 197.310 | 41 (1.64/s) | 69 (2.76/s) | 128 (5.11/s) |
| T10 Truth | 222.350 | 37 (1.45/s) | 64 (2.51/s) | 114 (4.47/s) |
| Tail | 247.865 | 10 (0.95/s) | 15 (1.42/s) | 28 (2.66/s) |

Standard has 1.67 times the targets of Story. Showtime has 1.74 times the targets of Standard. I thinned the first Showtime pass from 1,174 to 1,077, leaving more space under quiet vowels and removing taps between the final orchestral blows. Story, Standard and Showtime match 178, 235 and 250 marked word attacks respectively. Standard leaves the other lanes clear during holds. Showtime adds 156 presses on other lanes while a note sustains.

The [controller map](../scripts/core/controller_input.gd) assigns the first two lanes to the left shoulder and D-pad down, then the bottom face button and right shoulder. Each simultaneous pair starts on opposite hands. Even counting held buttons, no chart needs three buttons down at once.

| Chart | Press + Slide | Press + Check | Fold + Slide | Fold + Check |
| --- | ---: | ---: | ---: | ---: |
| Standard | 6 | 6 | 8 | 3 |
| Showtime | 18 | 23 | 21 | 21 |

## Comparison with The Confrontation

Duet refers to [The Confrontation](../resources/charts/). Lane order is Press, Fold, Slide, Check. The active span runs between the first and last heads, from 2.980 to 204.645 in Duet and 2.195 to 253.245 in Truth.

| Chart | Targets | Taps | Holds | Pairs | By lane | Presses/s |
| --- | ---: | ---: | ---: | ---: | --- | ---: |
| Duet Super Easy | 171 | 171 | 0 | 0 | 97 / 0 / 74 / 0 | 0.85 |
| Duet Easy | 280 | 280 | 0 | 0 | 81 / 72 / 64 / 63 | 1.39 |
| Duet Normal | 430 | 430 | 0 | 16 | 117 / 114 / 106 / 93 | 2.13 |
| Duet Hard | 657 | 657 | 0 | 48 | 181 / 169 / 153 / 154 | 3.26 |
| Duet Super Hard | 844 | 844 | 0 | 73 | 223 / 211 / 204 / 206 | 4.19 |
| Story | 372 | 372 | 0 | 0 | 92 / 94 / 94 / 92 | 1.48 |
| Standard | 620 | 608 | 12 | 23 | 154 / 155 / 157 / 154 | 2.47 |
| Showtime | 1077 | 1043 | 34 | 83 | 270 / 269 / 269 / 269 | 4.29 |

Interval percentiles include the zero gap in a pair. Recovery is the shortest time from a tap or hold tail to the next head on that lane. Offbeats fall more than 90 ms from the nearest chart beat.

| Chart | 10th / 50th / 90th (ms) | Shortest positive interval (ms) | Recovery (ms) | Offbeats |
| --- | ---: | ---: | ---: | ---: |
| Duet Super Easy | 789 / 1012 / 1610 | 590 | 705 | 60.8% |
| Duet Easy | 400 / 735 / 875 | 375 | 375 | 60.4% |
| Duet Normal | 289 / 400 / 705 | 190 | 275 | 60.9% |
| Duet Hard | 165 / 285 / 458 | 140 | 265 | 66.8% |
| Duet Super Hard | 145 / 210 / 380 | 140 | 265 | 70.1% |
| Story | 495 / 655 / 865 | 435 | 1080 | 63.4% |
| Standard | 279 / 375 / 536 | 245 | 550 | 64.0% |
| Showtime | 150 / 200 / 375 | 145 | 325 | 73.2% |

Mean and median counts sample full windows every 100 ms. Peaks use every possible note start and exclude the window's end. The time after each peak gives the first start in seconds.

| Chart | Mean in 5 / 10 / 30 s | 5 s peak | 10 s peak | 30 s peak | 30 s median |
| --- | ---: | ---: | ---: | ---: | ---: |
| Duet Super Easy | 4.3 / 8.6 / 26.3 | 6 at 4.475 | 12 at 76.410 | 32 at 57.810 | 27 |
| Duet Easy | 7.0 / 14.2 / 43.7 | 11 at 38.905 | 19 at 33.240 | 50 at 34.040 | 44 |
| Duet Normal | 10.8 / 21.9 / 67.9 | 15 at 119.805 | 28 at 110.970 | 81 at 159.580 | 69 |
| Duet Hard | 16.5 / 33.6 / 103.7 | 26 at 181.995 | 46 at 181.995 | 124 at 157.175 | 107 |
| Duet Super Hard | 21.3 / 43.2 / 133.6 | 30 at 181.810 | 56 at 176.800 | 157 at 161.175 | 133 |
| Story | 7.4 / 14.8 / 44.8 | 10 at 204.160 | 18 at 202.845 | 50 at 66.955 | 46 |
| Standard | 12.4 / 24.8 / 75.6 | 18 at 209.750 | 33 at 207.895 | 88 at 67.130 | 77 |
| Showtime | 21.5 / 43.1 / 132.1 | 30 at 131.140 | 58 at 147.350 | 165 at 129.200 | 137 |

## Verification

The [Truth](../tests/truth.gd) and [Confrontation](../tests/confrontation.gd) regression scenes passed in headless Godot 4.7.2. Truth sends touch, gamepad and remapped key events through the controller with a 71 ms calibration offset. Perfect and all-miss runs reach the same spoken verdict and bakery ending on every difficulty. Mixed runs also reach Results. The tests cover all six rehearsal starts, pause, count-in, seek and restart.

| Input dispatched on the next simulated 15 fps frame | Perfect | Good | Miss |
| --- | ---: | ---: | ---: |
| Story | 372 | 0 | 0 |
| Standard | 473 | 147 | 0 |
| Showtime | 844 | 233 | 0 |

I also replayed the charts through [InputJudge](../scripts/gameplay/input_judge.gd) with every button 40 ms early, on time, 47 ms late and 90 ms late. All presses scored Perfect in the first three passes. The last scored Good throughout. An isolated menu check carried Hard from Trial through Next Shift and Replay. Direct selection and rehearsal replay kept the last movement at 75% speed. Focus loss blocked resume until the game regained focus.

Two full-speed Showtime runs played without skips, from the first footstep through the bakery fade. Both logged all 32 spoken lines and reached the 258.400 second mark before the verdict. The first reached Results in 458.107 seconds with 1,076 Perfect and 1 Good. The second took 457.291 seconds with 1,077 Perfect. Neither missed a target.

Both runs used headless Godot with simulated controller events. Physical controller comfort and perceived difficulty still need player feedback.

## Staging and sound

The [shot board](art-style/truth/storyboard.jpg) shows the court before and after each storm with the live interface. The [stage checks](../tests/truth.gd) cover both motion settings, the hidden witness, all 40 captions, the two quiet returns, rewind, the walk and the last kneading pose. The first heel sounds at 1.70 seconds. The separate stinger starts at 3.00. Mixing the decoded steps, stinger and room tone at default bus gains gave an estimated peak of -8.32 dBFS.

On Intel integrated graphics at 1280 by 720, the native Compatibility renderer took 6.71 ms per frame at the 95th percentile during the first four seconds of the accusation. The closing wide shot took 8.12 ms at the same percentile, with up to 378 draw calls. Godot reported about 82 MiB of graphics allocations after sampling both motion settings.

In the Web export, Chromium registered keyboard hits, paused and resumed, and reached Timing after the verdict skip. I checked the interface at 1280 by 720, 844 by 390 and 390 by 844. Portrait fits the full width of the stage with black bars above and below.

During profiling, WebGL framebuffer checks sometimes blocked the main loop. The Web build now renders the two 3D sets at 960 by 540 and keeps the lanes and lyrics at 1280 by 720. On the same Intel GPU, headless Chromium averaged 57.3 animation frames per second over 14.6 seconds around the second storm and 58.3 over 17.3 seconds around the finale. At full 3D resolution those samples averaged 57.3 and 52.7. The median frame interval was 16.7 ms. Isolated delays still reached 200 ms and 250 ms in the two samples. The automated input runs above do not measure browser input during those delays.
