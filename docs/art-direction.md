# Bakery artwork

This inventory documents the existing illustrations. For new art, follow the approved v2 direction. [Art Style Guide v2](art-style/Slenderman_Gets_a_Job_Art_Style_Guide_v2.md)

The illustrations were made with the built-in OpenAI ImageGen tool for this project. The source PNGs were kept intact. Each project image is a WebP sized for its placement.

| Artwork | Placement | Image description | Size |
| --- | --- | --- | ---: |
| [Bakery exterior](../assets/art/backgrounds/bakery-exterior.webp) | Title screen | Amber light spills out of a narrow brick bakery before sunrise. Behind the glass, a tall figure kneads dough. | 100,010 bytes |
| [Front counter](../assets/art/backgrounds/bakery-menu.webp) | Main menu | Morning light falls across bread, a brass bell, and an order ledger. Slenderman works in the back. | 141,150 bytes |
| [Prep bench](../assets/art/backgrounds/bakery-shift.webp) | Gameplay preview | Slenderman and Eli work side by side at a floured oak bench with an old iron oven behind them. | 90,912 bytes |
| [Playbill paper](../assets/art/backgrounds/bakery-paper.webp) | Secondary screens | Decorative dark blue paper with wheat printed near its outer edges. | 24,030 bytes |
| [Radio headset](../assets/art/ui/headphones.webp) | Headphone recommendation | A vintage wired headset with brass-trimmed ear cups and a short coiled cord. | 36,302 bytes |
| [Slenderman scare](../assets/art/backgrounds/slenderman-scare.webp) | Musical collapse reference | The faceted baker leans into the camera in the sunrise bakery. | 81,568 bytes |

## Slender Must Fall

The [third number](../assets/art/tribunal/) uses the v2 low-poly style and Anthony’s character references. The opening returns to the tea break in `r15`. The memories use `s06`, `s15` and `s22` from the [bakery shots](../assets/art/screenplay/).

The [camera script](../scripts/gameplay/tribunal/staging.gd) keys each cut to a [shot and lyric](../scripts/gameplay/tribunal/cue_sheet.gd). Keep matching stage positions across `asleep` and `first_light`, then `await` and `answer`. Freddy wakes alone. The rest of the band joins on “His bread”.

Pennywise watches Freddy from under a lowered brow. His answer and the company’s “Show teeth” cue reveal the full jaw. [Quiet close-up](../assets/art/tribunal/grin.webp) · [Teeth reveal](../assets/art/tribunal/teeth.webp)

Use these three foreground images to identify the ten visitors for `chorus`, `oath` and `crimson`. The [3D company](../scripts/gameplay/tribunal/company.gd) sets their positions and moves them into formation around the four musicians. Keep the center open below the singers for the note lanes.

| Foreground | Performers |
| --- | --- |
| [Left](../assets/art/tribunal/court_left.webp) | Three SOMA visitors and Pennywise |
| [Center](../assets/art/tribunal/watchers.webp) | The wire figure and masked conductor |
| [Right](../assets/art/tribunal/court_right.webp) | The Alien, Grunt, Brute and Bunker Beast |

## Take It Easy, Do It Well

The [bakery artwork](../assets/art/tea/) includes character sheets for Tomas and Ben, six opening scenes, forty sung stanzas, the toast after the last lyric and four closing scenes. The [generation record](art-style/take-it-easy-prompts.json) maps the WebP filenames to ImageGen source IDs and prompts. Frame singers above the highway and leave space at the lower corners for captions and Eli's live bench.

## Generation prompts

The five earlier illustrations shared this art direction.

```text
Coherent art direction for the original indie game Slenderman Gets a Job: exquisitely hand-painted, plein-air storybook gouache with dry-brush texture on old plaster, simplified expressive Art Deco-era theater silhouettes, restrained vintage print grain, deep coal blue #182630, muted green #4B5C49, warm ochre #D69A51, dark oak brown, ivory highlights. Cinematic and atmospheric, warm everyday human humor with a slight gothic undertone. No modern objects, no game typography, no interface, no framing border, no watermarks.
```

### Bakery exterior

```text
Use: full-bleed 16:9 title-screen painting. Wide low eye-level view from across a quiet brick street just before sunrise. RIGHT SIDE from 50% to 98% of the frame: a narrow early 1930s neighborhood brick bakery with muted forest green wooden millwork, two tall segmented display windows, transom and curved lower paneling, a restrained faded ochre canvas awning with a slight scallop; tiny hand-painted period sign reading exactly "MORROW STREET BAKERY" above the windows. Warm honey light spills out onto the damp blue cobblestones and reveals bread racks and a subtle tall, thin faceless baker silhouette in black and cream at work just behind the glass. A vertical brass lamp, flowerless footprints, dark neighboring brickwork. LEFT 49% of composition deliberately quiet and in deep cool shadow, an alley and calm blue air are a lettering-safe backdrop across the upper and middle left. Street line low, large shapes, subtle ground haze. Emphasize amber window storytelling and blue night, no sunrise sun, no ominous fog, no horror tropes, no text aside from the little diegetic shop sign.
```

### Front counter

```text
Use: full-bleed 16:9 main-menu painting, view from just inside the bakery door looking diagonally across the shop from front-of-house. High-contrast warm light on the RIGHT 64% of the composition. LEFT 36% stays in calm dark blue-green shadow from the entry, like a natural curtain for a tall nav list. Right middle: stocky old oak shop counter, glass bread display, fresh breakfast rolls, a tied ledger with red pencil, brass cash drawer, ceramic bowls, a little brass counter bell, worn cream tile and black arched oven beyond, worn wooden shelves, cool high divided window with honey pendant reflections, hint of flour in warm light. Early 1930s working neighborhood shop, modest and cared for. In far right background an extraordinarily tall, slim, pale smooth faceless senior baker, black suit and rolled white sleeves under an oatmeal apron, quietly sets out bread, hands readable. Strong shafts of natural light, still-life detail, hand-painted theatrical backdrop feel, intimate quiet atmosphere. No text.
```

### Prep bench

```text
Use: full-bleed 16:9 gameplay backdrop for a scene in a humble fictional early 1930s bakery. Slightly elevated, emphatically SIDE-ON like a beautifully illustrated 2.5D musical-theater set. Composition: completely visible hands and dough; the long oak prep bench crosses the frame from 12% to 84% width with its WORK SURFACE at 52–58% image height. In the middle-left, an extremely tall, bald, perfectly smooth ivory FAC ELESS man (no eyes, nose or mouth at all), lean black suit, thin black tie, rolled-up white cuffs and long flour-covered oatmeal baker's apron, respectfully leans over kneading dough with both hands. His head is well inside the image, reaching to 15% from top. At middle-right his eighteen-year-old trainee Eli Turner wears a faded slate-blue collarless shirt with sleeves rolled up, brown hair swept sideways and a pale canvas bib apron, attentive and slightly nervous but earnest, shaping a small roll while studying the other man's hands. Warm brass domed pendants and flour on the bench, cream tiles and black arched cast-iron oven at back right, a painterly bread shelf and flour sacks, green ceramic mixing bowl, iron scale, cool blue light from a tall divided glass window on the left. The 65% to 100% image height area is reserved for a HUD: show only the shadowed bench apron, legs and dark floor in that bottom area and place every important acting detail in the upper 60%. Expensive-looking painterly art direction, accurate anatomy, clean silhouettes, clear eye flow, one modest room. No text of any kind.
```

### Playbill paper

```text
Use: full-bleed 16:9 ultra-subtle decorative secondary-menu backdrop. Flat-on photography-like scan of dark coal-blue ink on foxed blue-green old theater playbill paper, entirely hand painted. Art direction: subdued block-printed wheat stems and two slim Art Deco rules in very dark antique brass near the OUTER 8% of the left and right edges only. Painterly mottled pigment tooth, dark and quiet like the back cover of a 1930s theater program or a blue bakery order book. Leave all the central area empty and dark for ivory text. No writing or text, no boxes, no objects, no folds, no light center, no gradient, symmetrical layout but naturally varied pigment texture.
```

### Headphones

```text
Use: isolated square transparent-background game illustration. An original small vintage 1930s wired radio headset, elegant round black Bakelite earpieces with warm engraved brass rings, thin double metal headband with fabric wrap, a short cord curling inward below. Centered front three-quarter still life, two earcups at roughly same height, period object with convincing structure, hand-painted highlights and edges, ivory and ochre highlights so it reads clearly on dark coal blue. Discreet lithograph texture, no drop shadow. True transparent blank space around it, no background field or paper, no lettering, no logos.
```

The paper and exterior also establish the menu palette. Replace the art with the same aspect ratio so the scene can retain its existing layout.

### Slenderman scare

The built-in ImageGen tool used the [approved low-poly gameplay reference](art-style/Slenderman_Gets_a_Job_Art_Reference_v2.png) as the starting frame.

```text
Edit the supplied approved Slenderman Gets a Job game screenshot into one new full-screen jumpscare frame from the exact same game and bakery. Preserve the retro low-poly 3D rendering, flat polygon faces and matte low-res coarse pixel textures. Change the shot to an extremely close, head-on view of the tall faceless baker from the left side of the source. His complete angular neutral-white blank oval head with no facial features is thrust toward Eli's eye-level camera, centered and very large, occupying roughly half the frame height. His dark angular shoulders, black suit, white collar, black tie and recognizable coarse tan baker's apron fill the lower frame. Head slightly tilted, looking directly into the lens without a face. Let the abrupt impossible proximity be the scare. Keep recognizable rough-textured bakery timbers, sunrise window and warm amber oven behind him at the edges. Light the planes with the existing warm dawn and a cooler shadow side, with high enough contrast that the head reads instantly. Same stylized real-time game look, strong geometric silhouette, matching character proportions and faceting. Wide 16:9 horizontal game frame, tight centered crop safe for a 1280 by 720 viewport. Render only the image, with no lettering, interface, scan lines, overlays, other figures in the foreground, or gore.
```

The scare uses Anthony's full recording. ElevenLabs Sound Effects v2 supplied the [radio static](../assets/audio/sfx/radio-static-loop.wav) and [bakery ambience](../assets/audio/sfx/bakery-dread-loop.wav), which were trimmed into loops. [ElevenLabs Sound Effects](https://elevenlabs.io/sound-effects)
