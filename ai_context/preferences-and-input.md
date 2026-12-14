# Preferences and input

Read this when changing saved settings, remapping, display options, or controller navigation.

- The `GamePrefs` autoload owns the `user://preferences.cfg` file. The `audio`, `display`, `startup`, `controls`, and `timing` sections restore settings before the main scene runs. Writes are debounced. Closing Settings and losing app focus also flush pending writes. A successful Web save requests a browser filesystem sync. [Project settings](../project.godot) · [GamePrefs](../scripts/core/game_prefs.gd) · [Game router](../scripts/core/game.gd)
- `GamePrefs` registers the four rhythm actions in `InputMap` at runtime. The original action IDs keep saved remaps compatible with the numbered lanes. Keyboard mappings use physical keys, reject duplicates, and preserve controller buttons. Settings and the HUD use the same label lookup. [GamePrefs](../scripts/core/game_prefs.gd) · [Settings screen](../scripts/ui/settings_screen.gd) · [Rhythm HUD](../scripts/gameplay/rhythm_hud.gd)
- Native audio routes both stem buses through Music and sends sound effects through SFX. Browser music mirrors Master, Music, and Mute into its Web Audio gain. The saved Web fullscreen preference is applied on the headphone screen after player interaction when supported. [GamePrefs](../scripts/core/game_prefs.gd) · [Audio transport](../scripts/audio/song_transport.gd) · [Headphone screen](../scripts/ui/headphones.gd)
- The timing dialog stores input and visual adjustments in milliseconds. Positive input offset compensates for late presses. Positive visual offset moves the receptor crossing earlier. The song and cinematic clock stay unchanged. [Timing settings](../scripts/ui/timing_settings.gd) · [Rhythm game controller](../scripts/gameplay/rhythm_game_controller.gd)

After changing settings persistence, remap a lane in a browser, reload at the same origin, verify the new binding in the HUD, and try Restore Default Controls. [Launch controls](../README.md#launch)
