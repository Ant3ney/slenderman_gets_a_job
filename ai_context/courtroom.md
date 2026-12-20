# The Trial of Slenderman

The [tenth shift](../scenes/gameplay/courtroom.tscn) follows We March Until It’s Done. The [audio manifest](../assets/audio/dialogue/courtroom/audio_manifest.json) identifies the original MP3, opening takes and sound effects. Use the [vocal map](../scripts/gameplay/courtroom/courtroom_vocal_map.gd) for the 97 sung units and the [chart audit](../docs/courtroom-chart-audit.md) for the recorded pickups and note spacing.

## Opening and rehearsal

The [opening](../scripts/gameplay/courtroom/dialogue.gd) runs about 2 minutes 44 seconds across 47 spoken cues and five silent actions. The [performance](../scripts/gameplay/courtroom/performance.gd) waits for the clip and its staging interval to finish before advancing. The bakery clock starts at cue 0. The escort starts at 42 and the court takes over at 43.

Practice uses the first five entries in `ACTS`. The later starts play three seconds of unscored audio with the entrance pose held. Keep the door impact at the military downbeat, 67.105 seconds, before the first word at 68.240. The judge returns at 150.860 and sings “Yeah” at 161.690. The last word lands at 356.320. The last target at 363.080 leaves a short decay before Timing.

## Witness shots

The [stage](../scripts/gameplay/courtroom/staging.gd) renders the [court](../scripts/gameplay/courtroom/court.gd) over a second viewport containing the [bakery](../scripts/gameplay/courtroom/bakery.gd) and [street](../scripts/gameplay/courtroom/memories.gd). The [timeline](../scripts/gameplay/courtroom/timeline.gd) selects the layers. A memory removes the court wall behind the witness. A cutaway hides the entire court. Switch viewport updates on the same frame as visibility or the previous background can flash through on a seek.

Check the [shot board](../docs/art-style/courtroom/storyboard.jpg) in both motion modes. M.07 replays the officer's release from the ninth shift. B.03C cuts to the bread. B.06C returns to court. The [last witness](../scripts/gameplay/courtroom/herald.gd) stays backlit through the audio tail. The court delivers its verdict in [I Choose the Truth](truth.md).

Run the [regression scene](../tests/courtroom.tscn) after changing either set. The [checks](../tests/courtroom.gd) cover dialogue, camera restores, captions, remapped keys, touch and controller input, all three charts, rehearsal and the ending.
