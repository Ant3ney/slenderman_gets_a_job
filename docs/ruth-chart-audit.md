# We Shall Rise With Each New Dawn chart audit

The last word, “dawn,” starts at 226.025 seconds and trails off around 229.135. That leaves 53.065 seconds for the audience response and the lift. The coda alone has 62 presses on [Story](../resources/charts/ruth_easy.chart.json), 125 on [Standard](../resources/charts/ruth_normal.chart.json) and 215 on [Showtime](../resources/charts/ruth_hard.chart.json).

## Recording and cues

The [music](../assets/audio/music/ruth.mp3) decodes to the same audio as the supplied MP3, with 13,545,600 samples per channel at 48 kHz. Godot reads 282.200 seconds, 40 ms shorter than the duration in the handoff. Use the decoded seconds in the [score](../scripts/gameplay/ruth/ruth_score.gd) for lyrics, camera cuts and chart edits.

I listened to the mix and checked each line against the isolated singing voice. All 30 lines in the lyric tag occur once. The lead comes forward on “Let's tend the stove” and “We choose to do some good.” The two final stanzas keep their ensemble assignment throughout. The coda has a wordless choral sound around 258 to 271 seconds. There are no further words.

Word attacks are listening estimates checked against a spectrogram. I measured changes in the mix, strings, bass and percussion in 5 ms steps. The 389 beat markers interpolate between local accents. They follow a median pulse of about 86 beats per minute, slowing at the close. The mouth animation uses 50 ms samples of the vocal level, with silence between lines. Only the original stereo recording plays in the game.

| Cue | Time in seconds | Musical anchor |
| --- | ---: | --- |
| IN00 | 0.880 / 1.210 / 1.585 | First playable strings on Showtime, Standard and Story respectively |
| M01.A | 2.205 | First “This” |
| M03.D | 110.055 | Ruth acknowledges the harm. No paired taps during this line |
| M04.E | 152.875 | The sustained second syllable of “today” |
| M05.A | 157.930 | Ensemble pickup before the accent on “bread” at 159.100 |
| M06.A | 199.120 | Choir entry after the orchestral run |
| M06.E | 220.720 | “Rise” over four orchestral pulses |
| C01 | 229.135 | First orchestral answer after the last word |
| C02 | 237.495 | Cymbal and low accent as Ruth receives the applause |
| C03 | 244.470 | Faster strings under the first approach |
| C04 | 254.685 | Low brass and drums as the crowd gathers |
| C05 | 264.520 | The drum roll builds to a crash at 266.205 |
| C06 | 272.800 | The final climb leads to the last chord at 274.645 |

All three charts put a target at every vocal entry and each of the six coda cues. Story follows 165 of the 236 marked word attacks. Standard follows 205 and gives the player room to finish each sustain before the next press. Showtime covers all 236 and adds 250 presses during holds on other lanes. Every chart uses all 12 possible changes between different lanes. No passage requires more than two buttons down together.

## Presses by passage

Each row runs up to the next start. Instrumental answers count with the preceding stanza. C06 includes the decay through 282.200. Each cell gives presses and presses per second.

| Passage | Start (s) | Story | Standard | Showtime |
| --- | ---: | ---: | ---: | ---: |
| IN00 | 0.000 | 1 (0.45/s) | 2 (0.91/s) | 4 (1.81/s) |
| M01 | 2.205 | 55 (1.19/s) | 93 (2.01/s) | 140 (3.03/s) |
| M02 | 48.400 | 54 (1.37/s) | 88 (2.23/s) | 152 (3.85/s) |
| M03 | 87.885 | 53 (1.36/s) | 97 (2.49/s) | 166 (4.27/s) |
| M04 | 126.805 | 45 (1.45/s) | 79 (2.54/s) | 134 (4.31/s) |
| M05 | 157.930 | 63 (1.53/s) | 104 (2.52/s) | 178 (4.32/s) |
| M06 | 199.120 | 47 (1.57/s) | 77 (2.57/s) | 136 (4.53/s) |
| C01 | 229.135 | 12 (1.44/s) | 25 (2.99/s) | 42 (5.02/s) |
| C02 | 237.495 | 10 (1.43/s) | 21 (3.01/s) | 37 (5.30/s) |
| C03 | 244.470 | 13 (1.27/s) | 24 (2.35/s) | 51 (4.99/s) |
| C04 | 254.685 | 14 (1.42/s) | 30 (3.05/s) | 49 (4.98/s) |
| C05 | 264.520 | 10 (1.21/s) | 18 (2.17/s) | 28 (3.38/s) |
| C06 | 272.800 | 3 (0.32/s) | 7 (0.74/s) | 8 (0.85/s) |

## Comparison with The Confrontation

The [duet charts](../scripts/gameplay/rhythm_difficulty.gd) use taps throughout. Showtime has the same 210 ms median gap and 140 ms shortest gap as Super Hard in The Confrontation. Its busiest ten seconds start at 238.580, during the shift in applause from Ruth to Slenderman. Standard has 1.75 times as many presses as Story. Showtime has 1.69 times as many as Standard.

A pair counts as two presses at one timestamp. Active time runs from the first press to the last, excluding the release of the last chord. On Standard and Showtime the player holds that chord to 278.505. Story ends on the attack at 274.645.

| Chart | Presses | Taps | Holds | Pairs | Lanes 1 / 2 / 3 / 4 | Presses/s active |
| --- | ---: | ---: | ---: | ---: | --- | ---: |
| Duet Super Easy | 171 | 171 | 0 | 0 | 97 / 0 / 74 / 0 | 0.85 |
| Duet Easy | 280 | 280 | 0 | 0 | 81 / 72 / 64 / 63 | 1.39 |
| Duet Normal | 430 | 430 | 0 | 16 | 117 / 114 / 106 / 93 | 2.13 |
| Duet Hard | 657 | 657 | 0 | 48 | 181 / 169 / 153 / 154 | 3.26 |
| Duet Super Hard | 844 | 844 | 0 | 73 | 223 / 211 / 204 / 206 | 4.19 |
| Story | 380 | 380 | 0 | 0 | 96 / 95 / 97 / 92 | 1.39 |
| Standard | 665 | 648 | 17 | 26 | 167 / 166 / 166 / 166 | 2.43 |
| Showtime | 1125 | 1078 | 47 | 62 | 278 / 283 / 282 / 282 | 4.11 |

Gaps include zero for the second note of a pair. Recovery measures the shortest time from a tap or hold release to the next press on the same lane. An offbeat press falls more than 90 ms from the nearest beat marker.

| Chart | 10th / 50th / 90th percentile gap (ms) | Shortest positive gap (ms) | Recovery (ms) | Offbeat |
| --- | ---: | ---: | ---: | ---: |
| Duet Super Easy | 789 / 1012 / 1610 | 590 | 705 | 60.8% |
| Duet Easy | 400 / 735 / 875 | 375 | 375 | 60.4% |
| Duet Normal | 289 / 400 / 705 | 190 | 275 | 60.9% |
| Duet Hard | 165 / 285 / 458 | 140 | 265 | 66.8% |
| Duet Super Hard | 145 / 210 / 380 | 140 | 265 | 70.1% |
| Story | 505 / 700 / 950 | 415 | 1050 | 39.2% |
| Standard | 285 / 355 / 550 | 235 | 475 | 53.1% |
| Showtime | 150 / 210 / 370 | 140 | 285 | 64.8% |

Peak counts use sliding windows starting at each note, with the end excluded. The time after each peak gives the first window that reaches it. Means and medians sample full windows every 100 ms.

| Chart | Mean in 5 / 10 / 30 s | 5 s peak | 10 s peak | 30 s peak | 30 s median |
| --- | ---: | ---: | ---: | ---: | ---: |
| Duet Super Easy | 4.3 / 8.6 / 26.3 | 6 at 4.475 | 12 at 76.410 | 32 at 57.810 | 27.0 |
| Duet Easy | 7.0 / 14.2 / 43.7 | 11 at 38.905 | 19 at 33.240 | 50 at 34.040 | 44.0 |
| Duet Normal | 10.8 / 21.9 / 67.9 | 15 at 119.805 | 28 at 110.970 | 81 at 159.580 | 69.0 |
| Duet Hard | 16.5 / 33.6 / 103.7 | 26 at 181.995 | 46 at 181.995 | 124 at 157.175 | 107.0 |
| Duet Super Hard | 21.3 / 43.2 / 133.6 | 30 at 181.810 | 56 at 176.800 | 157 at 161.175 | 133.0 |
| Story | 7.0 / 14.0 / 42.5 | 10 at 174.145 | 18 at 169.115 | 48 at 196.100 | 42.0 |
| Standard | 12.1 / 24.4 / 73.7 | 17 at 194.410 | 32 at 204.275 | 85 at 234.705 | 75.0 |
| Showtime | 20.6 / 41.5 / 126.4 | 31 at 122.455 | 58 at 238.580 | 155 at 234.550 | 129.0 |

## Timing checks

I replayed each chart through [InputJudge](../scripts/gameplay/input_judge.gd) in headless Godot 4.7.2. On all eight charts, presses at the target time, 40 ms early and 47 ms late scored Perfect. A 90 ms delay scored Good throughout. With no input, every note counted as a miss.

Rounding each press and release up to the next simulated 15 fps frame gave the following results. This checks judgment timing. It does not measure browser performance or physical controller comfort.

| Chart | Perfect | Good | Miss |
| --- | ---: | ---: | ---: |
| Story | 380 | 0 | 0 |
| Standard | 510 | 155 | 0 |
| Showtime | 867 | 258 | 0 |

## Full performances

Six automated runs played from the first tick through the customer's order using the native Godot transport at normal speed. Story used Reduced motion and Reduced effects. Story and Showtime used simulated controller buttons. Standard used keyboard events. Both runs of each chart reached Timing after the same closing scene.

| Chart | Perfect with timed input | Misses with no input | Score with no input |
| --- | ---: | ---: | ---: |
| Story | 380 | 380 | 0 |
| Standard | 665 | 665 | 0 |
| Showtime | 1,125 | 1,125 | 0 |

The [regression test](../tests/ruth.gd) also covers remapped keys, touch, input calibration, practice pickups, paused seeks, the handshake, the lift and the last spoken exchange. The [shot board](art-style/ruth/storyboard.jpg) shows the live stage with the gameplay display on.

In the Chromium Web export, I paused and resumed Standard, then jumped to the last vocal line and the lift. With the handheld camera and moving lights, all 17 keyboard targets in those two samples scored On Beat. Browser frame callbacks averaged 60.1 and 58.3 per second over 4.5 seconds each at 1280 by 720. These are short samples on one desktop. I checked phone layouts in the browser. Portrait letterboxes the scene. Landscape gives the controls more room.

One headless audio capture under load had 82 ms of quiet between the opening and the track. The score clock starts with the recording. The [audio manifest](../assets/audio/dialogue/ruth/audio_manifest.json) lists the six spoken clips, sound effects and voice assignments.
