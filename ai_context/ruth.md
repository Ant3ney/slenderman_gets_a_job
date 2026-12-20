# We Shall Rise With Each New Dawn

The [twelfth shift](../scenes/gameplay/ruth.tscn) follows [I Choose the Truth](truth.md). The [router](../scripts/core/game.gd) records completion only after a full performance. [Practice](../scripts/ui/difficulty_menu.gd) skips the spoken scenes. The [sequence](../scripts/gameplay/ruth/performance.gd) sets seven starts from the score. For each start after Opening, the [shared sequence](../scripts/gameplay/duet_sequence.gd) starts playback three seconds before scoring.

## Cue clock

The [score](../scripts/gameplay/ruth/ruth_score.gd) gives absolute seconds for lines, words, beats and orchestral cues. The [stage](../scripts/gameplay/ruth/staging.gd) interpolates its cue number `q` between successive starts. The opening runs from −5 to 0 over 65 seconds. Ruth speaks at 12, 22, 39 and 57 seconds. The joke leaves time for Eli’s glance, the tray landing at 30.55 seconds and a cut back to the clock. Keep the [room track](../assets/audio/sfx/ruth/opening.mp3) aligned with the cue lengths. Its last three seconds play under the pickup. The pickup starts at 0, Ruth at 1 and the ensemble at 21. Eli stays silent. In gaps between lines, `q` keeps advancing while captions clear and mouths close. The vocal envelope samples the isolated voice 20 times per second.

C01 through C06 occupy cues 31 through 36. All six are playable, from the end of “dawn” at 229.135 seconds through the orchestral decay at 282.200. The [controller](../scripts/gameplay/rhythm_game_controller.gd) calls `play_coda()` only for the unscored return to the bakery at cues 37 through 40. [Chart audit](../docs/ruth-chart-audit.md)

## Staging and sound

The [dance marks](../scripts/gameplay/ruth/dance.gd) use seven slots in starting order, with Ruth in the middle. The first run follows the trays on beat 260. The outside pairs trade places behind the others, gather in a line, then cross back. When moving a mark, check both routes past the split bench. The [camera](../scripts/gameplay/ruth/camera.gd) adds handheld movement during the ensemble and lift before the [rig](../scripts/gameplay/ruth/footlights.gd) projects each lens onto the screen. Reduced motion holds the camera and lights steady within each composition. Reduced effects removes the glare and pools.

For each seek, the stage resets the shop and poses the [company](../scripts/gameplay/ruth/company.gd) and [audience](../scripts/gameplay/ruth/audience.gd) before placing the bench, camera and lights. The carriers follow Slenderman’s posed hips and knees. The lift begins at cue 35 and the lowering at 37.23. Compare the [shot board](../docs/art-style/ruth/storyboard.jpg) with lanes and captions on. Web draws the stage at 960 by 540 with contact shadows. The [level checks](../tests/ruth.gd) seek away from the lift and back while paused and compare the pose and grip.

The [mix](../scripts/gameplay/ruth/ruth_audio.gd) routes Dialogue, Foley and Audience through [SFX](../default_bus_layout.tres). The opening room sound carries into the pickup. The wings enter at 126.805 seconds, the audience at 180.395 and the approaching crowd at 244.470. Seeking restores each clip at its offset from that entrance. The last claps carry into the closing scene. [Audio manifest](../assets/audio/dialogue/ruth/audio_manifest.json)
