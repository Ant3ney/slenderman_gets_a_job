# The Trial of Slenderman chart audit

Showtime peaks at 58 presses in ten seconds during the commander's testimony. The Confrontation on Super Hard peaks at 56 during the final exchange. Over a typical 30 seconds, the two charts call for 135 and 133 presses respectively. Both comparisons use the playable span. A skilled player still needs to judge how those patterns feel on a physical controller.

## Recording and cue changes

The [unaltered stereo MP3](../assets/audio/music/courtroom_01.mp3) decodes to 364.400 seconds at 48 kHz. The screenplay gives 364.440 seconds. The [vocal map](../scripts/gameplay/courtroom/courtroom_vocal_map.gd) follows the file. Each chart records its SHA-256 and revision `courtroom-full-1`.

I checked the sung words against the mix and an isolated vocal track, then checked phrase boundaries against clipped vocal excerpts. I used changes in the spectrum at 5 ms intervals to locate the percussion, accompaniment and vocal attacks. The beat markers follow local tempo changes. They interpolate through rests for stage movement. Every note head matches a vocal anchor or an accompaniment accent. The backing voices stay in the master.

| Section | Music starts (s) | First lyric (s) | Recording detail |
| --- | ---: | ---: | --- |
| Opening | 0.000 | 6.940 | First charted instrumental hit at 1.695 |
| Testimony | 67.105 | 68.240 | The door cue precedes “Your Honour.” M.04 uses “man.” |
| Reprise | 150.860 | 161.690 | The judge adds “Yeah” at J2.00 before “Well” at 162.300. |
| Bakers | 214.400 | 216.610 | B.02A begins “And we all.” B.06A sounds like “Can I swear.” B.07A ends “for the raid.” |
| Confession | 288.880 | 288.880 | “Tell” starts at 352.245. “Saw” begins at 356.320. |
| Release | 363.080 | | The last orchestral hit leaves 1.320 seconds for the decay. |

The singers change register within the splice. The labels follow the screenplay where pitch alone cannot identify a character. The final bakery phrase belongs to both witnesses even as the harmony thins. All 96 written units and the extra pickup have an attack at their start on all three charts.

## Difficulty by act

Each cell gives scoring targets and targets per second of the act. The release at 363.080 adds one final tap on Story and a pair on each higher tier.

| Act | [Story, Easy](../resources/charts/courtroom_easy.chart.json) | [Standard, Normal](../resources/charts/courtroom_normal.chart.json) | [Showtime, Hard](../resources/charts/courtroom_hard.chart.json) |
| --- | ---: | ---: | ---: |
| Opening | 96 at 1.43 | 175 at 2.61 | 288 at 4.29 |
| Testimony | 123 at 1.47 | 229 at 2.73 | 428 at 5.11 |
| Reprise | 92 at 1.45 | 158 at 2.49 | 282 at 4.44 |
| Bakers | 107 at 1.44 | 194 at 2.60 | 335 at 4.50 |
| Confession | 91 at 1.23 | 153 at 2.06 | 242 at 3.26 |

Standard has 1.79 times as many targets as Story. Showtime adds another factor of 1.73. The military section grows fastest, about 1.86 times at each step, because the snare subdivisions continue between the commander's lines. In the last bakery phrase the counts rise from 22 to 34 to 59. During the sparse invitation to the witness, the charts leave room for each breath.

I revised the first pass to give Story more vocal pickups, added 17 paired accents to Standard and reduced Showtime from 199 pairs to 172. Standard leaves the other lanes clear during each sustain. Showtime adds 58 presses while Slide is held, including the orchestral run under “saw.”

## Counts and spacing

Duet means The Confrontation. Trial means The Trial of Slenderman. The counts come from the [chart files](../resources/charts/). A pair scores twice. A hold has one head and one tail and scores once. Lane order is Press, Fold, Slide, Check. Entropy measures lane distribution in bits, with 2 for equal use.

| Chart | Targets | Taps | Holds | Pairs | Targets by lane | Entropy |
| --- | ---: | ---: | ---: | ---: | --- | ---: |
| Duet Super Easy | 171 | 171 | 0 | 0 | 97 / 0 / 74 / 0 | 0.987 |
| Duet Easy | 280 | 280 | 0 | 0 | 81 / 72 / 64 / 63 | 1.992 |
| Duet Normal | 430 | 430 | 0 | 16 | 117 / 114 / 106 / 93 | 1.995 |
| Duet Hard | 657 | 657 | 0 | 48 | 181 / 169 / 153 / 154 | 1.996 |
| Duet Super Hard | 844 | 844 | 0 | 73 | 223 / 211 / 204 / 206 | 1.999 |
| Trial Easy | 510 | 510 | 0 | 0 | 128 / 128 / 127 / 127 | 2.000 |
| Trial Normal | 911 | 898 | 13 | 17 | 228 / 227 / 229 / 227 | 2.000 |
| Trial Hard | 1577 | 1551 | 26 | 172 | 395 / 395 / 392 / 395 | 2.000 |

Intervals include the zero between paired heads. Recovery measures the smallest same-lane gap after a tap or hold tail. An offbeat falls more than 90 ms from the nearest chart beat marker. A run ends when the gap exceeds 800 ms.

| Chart | Interval percentiles 10/50/90 (ms) | Shortest positive gap (ms) | Recovery (ms) | Offbeats | Longest run |
| --- | ---: | ---: | ---: | ---: | ---: |
| Duet Super Easy | 789/1012/1610 | 590 | 705 | 60.8% | 3 in 1.57s |
| Duet Easy | 400/735/875 | 375 | 375 | 60.4% | 31 in 17.50s |
| Duet Normal | 289/400/705 | 190 | 275 | 60.9% | 99 in 38.37s |
| Duet Hard | 165/285/458 | 140 | 265 | 66.8% | 643 in 185.52s |
| Duet Super Hard | 145/210/380 | 140 | 265 | 70.1% | 842 in 190.99s |
| Trial Easy | 470/695/890 | 425 | 1030 | 34.5% | 27 in 16.06s |
| Trial Normal | 265/375/535 | 245 | 420 | 59.9% | 186 in 69.50s |
| Trial Hard | 0/205/395 | 145 | 320 | 66.6% | 775 in 160.60s |

## Input rate

Rates cover the first through last target, 2.980 to 204.645 seconds for Duet and 1.695 to 363.080 for Trial. This excludes the unscored apology and orchestral ending in Duet. Events count a press and release per target. Beats use the chart marker positions with fractional beats at the edges. Peak windows include their start and exclude their end. The 30-second median samples complete windows every 100 ms.

| Chart | Presses/s | Events/s | Presses/beat | 5s peak | 10s peak and first start | 30s peak | 30s median |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Duet Super Easy | 0.85 | 1.70 | 0.68 | 6 | 12 at 76.41s | 32 | 27 |
| Duet Easy | 1.39 | 2.78 | 1.11 | 11 | 19 at 33.24s | 50 | 44 |
| Duet Normal | 2.13 | 4.26 | 1.70 | 15 | 28 at 110.97s | 81 | 69 |
| Duet Hard | 3.26 | 6.52 | 2.60 | 26 | 46 at 181.995s | 124 | 107 |
| Duet Super Hard | 4.19 | 8.37 | 3.34 | 30 | 56 at 176.8s | 157 | 133 |
| Trial Easy | 1.41 | 2.82 | 1.10 | 10 | 19 at 15.63s | 49 | 43 |
| Trial Normal | 2.52 | 5.04 | 1.97 | 16 | 31 at 138.995s | 87 | 78 |
| Trial Hard | 4.36 | 8.73 | 3.41 | 31 | 58 at 121.08s | 162 | 135 |

## Verification

The [Confrontation](../tests/confrontation.gd) and [courtroom](../tests/courtroom.gd) regression scenes passed in headless Godot 4.7.2. The courtroom scene sends simulated touch, controller and remapped key events through the game for perfect, missed and mixed runs. I also replayed every chart through [InputJudge](../scripts/gameplay/input_judge.gd) at 42 ms early, on time, 40 ms late and 90 ms late. All targets settled once. The first three runs scored Perfect throughout. The fourth scored Good throughout.

## Full-speed controller simulation

I ran four game scenes concurrently in headless Godot with the Dummy audio driver. Each scene played its own recording at 1x. The test sampled each song clock every frame and sent gamepad button events through the gameplay controller. The Trial scenes reached Results at 364.400 song seconds, after 377.25 seconds of wall time. The Confrontation entered its coda at 247.520 song seconds, after 255.99 seconds of wall time. All four transports finished on their own.

The stress test failed its zero-miss check. The last column measures the longest delay from a scheduled press or release until the test dispatched it.

| Chart | Perfect | Good | Miss | Maximum delay |
| --- | ---: | ---: | ---: | ---: |
| Trial Easy | 508 | 2 | 0 | 108 ms |
| Trial Normal | 909 | 1 | 1 | 113 ms |
| Trial Hard | 1570 | 6 | 1 | 169 ms |
| Duet Super Hard | 840 | 3 | 1 | 124 ms |

Each chart with a miss had an event delay beyond its 110 ms window. The full run logged totals every 30 seconds, so those figures cannot identify the exact late buttons. I replayed the affected intervals at 1x with individual event timestamps. From 176.055 to 204.067 seconds, Trial Normal hit all 71 targets and Duet Super Hard hit all 92. Trial Hard hit all 122 targets between 260.813 and 289.289 seconds. The longest press delay in those intervals was 17.3 ms. These results point to scheduling under concurrent load. The charts and timing windows stayed unchanged.

No beginner or skilled player has rated these charts yet. The busiest passages to check on hardware are the 30 seconds starting at 120.035, the bakers' last phrase at 273.045 and the sustained Slide at 356.320.
