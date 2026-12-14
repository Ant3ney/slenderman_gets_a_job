# Presentation

Read this when changing a screen layout, artwork, the theme, or visual accessibility.

## Approved visual direction

Read the v2 guide and inspect the reference before creating or modifying game art. They supersede earlier concepts and conflicting visual descriptions in the game design document. [Art Style Guide v2](../docs/art-style/Slenderman_Gets_a_Job_Art_Style_Guide_v2.md) · [Approved gameplay reference](../docs/art-style/Slenderman_Gets_a_Job_Art_Reference_v2.png)

Use the screenplay for shot prompts, visual continuity, and the intended staging of the opening, musical number, and coda. [Bakery screenplay](bakery-screenplay.md)

- Use faceted low-poly 3D forms, visibly coarse surface textures, and warm sunrise light in a busy 1930s bakery. Keep the overall frame crisp and render the HUD separately from the art.
- Frame the bench with a fixed medium-wide camera that keeps both leads' heads, hands, and dough readable. Place Slenderman left of center and Eli right of center. Stage the coworkers, bread rack, and oven behind them.
- Give Slenderman a faceted, faceless head, black suit, tan apron, and one neutral-white material for all exposed skin. Eli is shorter, with angular brown hair, a faded blue shirt, and a tan apron.

## Current build

- Collapse shows a close-up generated from the approved low-poly reference. Brief dimming pulses punctuate the full scare cue. The fade to Results begins when the cue ends. Reduced motion holds the image steady through the cue. [Scare artwork](../assets/art/backgrounds/slenderman-scare.webp) · [Horror feedback](../scripts/gameplay/horror_feedback.gd)

- Screens use a 1280 × 720 viewport that scales as a unit. The title art leaves room for lettering on the left. The rhythm game shows generated screenplay stills, with the bench visible in an inset during the memories. The sequence draws speech captions and the order ledger over the artwork. Shot and ledger cues use the song clock, and the note highway remains active during the dropped-roll scene. [Project settings](../project.godot) · [Shot artwork](../assets/art/screenplay/) · [Bakery sequence](../scripts/gameplay/bakery_sequence.gd) · [Screenplay cues](../scripts/gameplay/bakery_screenplay.gd)
- The translucent note highway sits below the bakers' hands, with score and progress at the edges. The highway and HUD fade in over the first 0.45 seconds of song time. Reduced motion shows them immediately when the song starts. [Rhythm game controller](../scripts/gameplay/rhythm_game_controller.gd) · [Rhythm scene](../scenes/gameplay/rhythm_game.tscn)
- The note renderer and highway share one perspective projection for caps, sustains, rails, and beat markers. The root scene applies the shared theme. High contrast increases highway contrast, and reduced motion disables hit particles and flour dust. [Note renderer](../scripts/gameplay/note_renderer.gd) · [Note highway](../scripts/gameplay/note_highway.gd) · [Shared theme](../resources/themes/bakery.tres) · [Flour particles](../scripts/ui/flour_dust.gd)
- The inventory records the existing illustrations. The README describes replacing artwork and the temporary studio wordmark. [Art inventory](../docs/art-direction.md) · [Asset replacement](../README.md#art-and-branding)
