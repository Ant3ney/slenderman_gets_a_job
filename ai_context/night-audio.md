# Let the Night Unfold timing

Use the [cue sheet](../scripts/gameplay/night/cue_sheet.gd) when changing captions, practice starts or acting. The [recording](../resources/audio/night.tres) plays the supplied `mortif_01 (1).mp3` unchanged as [night.mp3](../assets/audio/music/night.mp3). Godot reads 192.16 seconds of 48 kHz stereo audio. The first pluck lands at 0.185 seconds. The 3/4 pulse starts near 120 BPM, reaches about 124 by M06 and slows to about 118 in the closing bars. Follow `BEATS` for the accompaniment and `TIMES` for the 78 sung lines. Both singers sometimes enter before the beat.

The screenplay assumed twelve seconds per stanza. These entrances use seconds from the start of the recording.

| Cue | Singer | Rehearsal | Recording |
| --- | --- | ---: | ---: |
| M01 | Freddy | 12 | 12.095 |
| M02 | Accuser | 24 | 23.865 |
| M03 | Freddy | 36 | 35.650 |
| M04 | Accuser | 48 | 47.385 |
| M05 | Freddy | 60 | 59.235 |
| M06 | Accuser | 72 | 70.770 |
| M07 | Freddy | 84 | 82.300 |
| M08 | Accuser | 96 | 94.015 |
| M09 | Freddy | 108 | 105.515 |
| M10 | Accuser | 120 | 117.365 |
| M11 | Freddy | 132 | 128.940 |
| M12 | Accuser | 144 | 141.080 |
| M13 | Freddy | 156 | 152.780 |
| OUT00 | Instrumental | 168 | 179.185 |

The voices sound similar in places. Keep Freddy on odd stanzas and the Accuser on even ones. M09 and M11 open in a whisper. The singing and orchestra swell in M07, M10, M12 and M13. Freddy holds “means” through another eight bars. The [mouth animation](../scripts/gameplay/night/vocals.gd) follows the isolated vocals at 25 samples per second. Allow 12.975 seconds for the instrumental exit.

The [five charts](../scripts/gameplay/rhythm_difficulty.gd) share 383 beat markers. Start on J at 3.165 seconds after two demonstration bars. Keep Freddy’s melody on J/K and the Accuser’s on D/F. Super Easy uses only J and D. Easy adds offbeats. From Normal up, the other hand plays accompaniment and joins the melody on accented chords. Hard and [Super Hard](../resources/charts/night_super_hard.chart.json) add sixteenth-note runs. Leave space in M09 and M11 for the whispered entrances.

The [chart tests](../tests/night.gd) check the melody, chord spacing and rests. Leave the confession at 149.775 unscored. The last tap before it falls no later than 148.665 and play resumes at 152.820. Keep the suspension between 164.095 and 167.000 clear. All scoring ends at 184.245.
