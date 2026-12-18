# Staging Let the Night Unfold

The [seventh shift](../scenes/gameplay/night.tscn) picks up after the bakery door closes in [The Confrontation](confrontation.md). It shares [duet controls](../scripts/gameplay/duet_sequence.gd) with that chapter. The [sequence](../scripts/gameplay/night/performance.gd) runs the walks and dialogue on a local clock. The [song clock](night-audio.md) drives the singers, cameras, subtitles and monsters from the first pluck to the end of the recording.

## The two leads

[Spoken cues](../scripts/gameplay/night/dialogue.gd) run from -1 to -13 before the music and 15 to 21 afterward. Cues -2 and 20 prompt a walk, with automatic movement after five seconds. Cue -10 offers a glance and waits three seconds. Playback stops for Pause. The last view holds on the lit shops after the man leaves.

[Staging](../scripts/gameplay/night/staging.gd) poses [Freddy](../scripts/gameplay/night/petition.gd) and the [Accuser](../scripts/gameplay/night/doubt.gd) before aiming the [camera](../scripts/gameplay/night/camera.gd). The [blocking code](../scripts/gameplay/night/blocking.gd) uses six lyric lines per stanza and normalized progress for walks and instrumental sections. The camera settles before the final line of M12. Keep the shot still through the admission and check the hands above the lanes.

## The approaching company

The [thirteen trails](../scripts/gameplay/night/swarm.gd) use the [tribunal cast](../scripts/gameplay/tribunal/company.gd). Each mark stores recording seconds, local X and Z, and crouch depth. On the bakery wall, local X runs downward. Use absolute time for footsteps, turns and retreats so practice and backward seeks restore the same crowd.

The [watchers](../scripts/gameplay/night/lurker.gd) track the man's face. Their glances, raised hands and jaw movements have separate rhythms. [Underlighting](../scripts/gameplay/night/undercover.gdshader) affects only those costumes. The back rows scatter first when the held note ends. The corner clears before Freddy turns into it. The [lantern](../scripts/gameplay/night/passage.gd) stays lit through the walk to the street.

The web [router](../scripts/core/game.gd) waits for `warm_up()` behind the curtain. Keep the lighting changes around 59, 88 and 181 seconds in that pass. Test those cuts on the first play in a fresh browser session. Replaying an already compiled shot can hide a stall.

Run the [scene checks](../tests/night.gd) for both motion settings. Check the full crowd near 177 seconds with captions, notes and the score visible. A seek to the empty passage and back must reproduce each pose.
