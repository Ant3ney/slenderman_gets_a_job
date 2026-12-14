# Slenderman Gets a Job
## Count It True — Screenplay direction & image prompt book
**Revision 3 — Approved art style v2 + full-company musical staging | 4:00 musical master | 36 storyboard keyframes (including opening and coda)**

Visual authority: Art Style Guide v2.0 and the new approved gameplay screenshot (`gameplay_screenshot_01(1).webp`).

![Approved v2 gameplay reference](../docs/art-style/Slenderman_Gets_a_Job_Art_Reference_v2.png)

## 1. Direction and continuity bible

### Source and timing
The production master is music_slenderman_gets_a_job.mp3 (measured duration 4:00.039). The lyric/script file specifies a four-minute number in G major, 4/4, 100 BPM, with Slenderman as the only solo singer and ensemble voices in choruses. The older Ultra Game Design Document specifies a different 3:16, F-major, 120 BPM arrangement and Eli solo reprise. For this screenplay, the newer lyric/script and the user’s explicit no-singing rule for Eli govern musical performance; the GDD governs opening dialogue, order logic and coda. The user’s revision requires the full staff to appear and sing on screen during the choruses. Key, tempo and lyric boundary positions are script-specified, not independently verified in the recording. Intra-section shot times are editorial estimates: snap cuts to the actual vocal and musical phrase on the final audio timeline. Pre- and post-song scenes are outside the four-minute track.

### Visual target
Match the approved v2 reference: warm retro-inspired low-poly **real-time 3D**, angular toy-like characters, conspicuous polygon faces, and deliberately coarse pixelated surface textures. Square color patches on wood, plaster, cloth and stone are mandatory. Keep the final frame crisp at normal resolution: texture pixels belong to surfaces, not a screen filter. Matte materials, flat face normals, restrained color variation and defined window-frame shadows. Dusty mauve/taupe plaster, warm brown wood, dark gray-brown oven stone, muted red/mustard/green aprons, faded blue, tan, olive bowl and golden bread. Golden sunrise from the left, peach-pink horizon, lavender-blue upper sky, gentle neutral/cool fill, amber emissive oven and pendant. No painterly brushwork, smooth untextured models, Pixar-like/high-poly rendering, photorealism, Minecraft cubes, strong bloom, fog, depth-of-field blur, CRT/PS1 distortion or full-screen pixelation. Flashbacks change time and mood, not the rendering style; keep the bakery readable even in the nighttime memory. 16:9, UI-free; all HUD, lyrics, tally and signage text are engine overlays. Godot 4 Compatibility web target; suggested 32–64 px base-color tiles and nearest sampling with mipmaps are starting points, not measured reference properties.

### Character locks
Slenderman: extraordinarily tall, slender, angular shoulders and segmented long limbs; blank faceted white oval head, no eyes, nose, mouth, ears or hair. Head, neck, hands and all exposed skin use one neutral-white material, never ivory or flesh tones; warm lighting may tint it. Black suit, white collared shirt, narrow black tie, tan pixel-textured cloth apron. Before training, omit apron. Singing reads through posture, head inclination and gestures only. Eli Turner: 18, shorter, compact; chunky angular brown hair, small dark rectangular eyes, minimal facial details, warm human skin, faded blue shirt with rolled light cuffs, tan pixel-textured apron. He never sings. Mrs. Alvarez retains the proposed plum coat, teal scarf and tote of linens; use the same modular angular human mesh and coarse fabrics. Customer, not singer.

**Five reference coworkers — proposed name/role mapping:** Ruth Bell = dark-haired woman with bun, cream shirt, muted red apron at window/counter; Nora = gray bob, square dark glasses, cream shirt, mustard apron at mixing station; Tomas = dark curly hair, medium-brown skin, cream shirt, brick-red apron carrying trays; Ben = chunky blond hair, cream shirt, dark green apron at right oven with peel; June = dark bob, red headband, cream shirt, muted red apron at shaping/packing. Names carry over from prior screenplay; the screenshot defines appearances, not identities. Slenderman plus these five = six singers, seven employees including silent Eli. Shared simple human mesh, variant hair/aprons/skin/accessories, no bespoke rigging. Ben can sweep during choruses away from the hot oven, June can fold towels and Tomas can move trays. Keep identities consistent.

### Set and camera locks
Match the reference: large gridded window and scale/olive bowl left; Slenderman left-center, Eli right-center; bread rack and flour sacks center background; five coworkers in depth; charcoal segmented stone arch oven and chimney right; faceted pendant, timber beams, angular hanging greenery. Thick pixel-textured bench spans bottom third, two faceted dough portions, flour decal, shallow tray, striped towel. Fixed narrow-perspective or orthographic frontal medium-wide with slight downward view, both heads and hands readable, recognizable background without strong blur. Add simple connected packing ledge and front counter. Flashbacks reuse fixtures, doorway, low-poly trees and snow planes with clear cool light, not horror effects. Fixed bench, packing and counter presets; wide chorus views preserve the window/oven axis. Cut/reframe on phrase gaps only; lock camera during rhythm input.

### Performance and rhythm
Treat this as a fully staged musical: Slenderman is the only solo singer. Every employee except Eli sings during each marked full-ensemble section. Eli never sings, mouths lyrics, or leads a vocal response; he participates by playing the work, reacting and speaking only in the appropriate dialogue. During solos, all other staff continue silent background work or listen. Slenderman has no mouth; use torso, head, arms and posture. For other singers, use a simple open/closed singing mouth and shared sway/gesture loops. All six singers must appear together in each of the 12 chorus keyframes. No offscreen-only chorus. Use simple shared open/closed mouth poses on five humans, head lifts, sway and arm gestures. Triumph comes from group poses and timing, not expensive rendering or rigging.

**Escalation:** first chorus (01:36–01:55) = surprise and synchronized work; second chorus (03:12–03:31) = proud celebration of honesty and renewed confidence; grand finale (03:43–03:55) = expansive full-company choreography and a sustained triumphant hero tableau. Preserve the actual three song sections; added shots subdivide them, not new music. During the final solo (03:55–04:00), the company returns to quiet work and focus narrows to Slenderman and Eli. Do not force camera cuts at estimated times if the sung phrase is still in progress.

Gameplay uses Press / Fold / Slide / Check (D / F / J / K default). Keep Eli and the active task readable, reserve cinematic pose changes for phrase gaps, and leave the lower screen clear for stable HUD lanes. For flashbacks, retain the playable bench as a small overlay or make the memory an unscored cutaway; do not require inputs when the action cannot be read. Do not manufacture a beat chart from lyric timestamps.

### Order continuity — do not change
Promised quantity = 12 throughout. Cooled order tray initially 6 + 6 = 12, plus one separate untouched tea roll (13 baked in total). Eli marks packed 12 early; one roll falls and is discarded. Remaining tray = 6 + 5 = 11; ledger initially still 12, then corrected to 11 after admission. Slenderman offers the separate spare; tray returns to 6 + 6, tea plate empty. Keep verified packed count at 11/unconfirmed until Eli counts both rows during 03:31–03:43; then confirm 12, bag and deliver. Never put a dropped roll back in the food order. Generate counts and ledger marks in-engine; manually correct AI renders with the wrong number of rolls.

### Image workflow
Attach the new approved v2 screenshot (not the earlier smooth concept) to every generation. Generate the opening bench frame first (S04), then the full-company reference frame (S14). Feed the accepted bench and company frames as additional references whenever the tool allows; lock the exact six singers and Eli across every chorus shot. Preserve character models, set geometry, camera axis, and prop scale across all stills. Each prompt is standalone with its own v2 style lock. Use it verbatim as a starting point; generate one keyframe per shot. A suffix denotes a new shot inserted without renaming the original assets. It is a target frame, not an animation prompt. Animation direction is separate. In-engine, reuse meshes, poses and lighting states; generated flashbacks can be stills with subtle motion. Name exports using the shot IDs. Use optional masks or layered props for the count-sensitive shots.

## 2. Shot index

| Shot | Music time | Scene |
|---|---|---|
| S01 | PRE-SONG | First day, before sunrise |
| S02 | PRE-SONG | Ruth puts Eli to work |
| S03 | PRE-SONG | The man at the bench |
| S04 | 00:00–00:10 | The room finds its rhythm |
| S05 | 00:10–00:20 | Watch my hands |
| S06 | 00:20–00:30 | The woods once went still |
| S07 | 00:30–00:40 | The weight of the past |
| S08 | 00:40–00:50 | Leaving the woods |
| S09 | 00:50–00:58 | A knock at the back door |
| S10 | 00:58–01:07 | The first job: a broom |
| S11 | 01:07–01:17 | A broom! A broom! |
| S12 | 01:17–01:28 | Learning to bake |
| S13 | 01:28–01:36 | Senior baker, same broom |
| S14 | 01:36–01:41 | The whole bakery bursts into song |
| S14A | 01:41–01:45 | A little work, a little good |
| S15 | 01:45–01:50 | Let the oven warm the bread |
| S15A | 01:50–01:55 | Count it true — the first company hook |
| S16 | 01:55–02:04 | Not the entire sack! |
| S17 | 02:04–02:14 | Press, fold, turn |
| S18 | 02:14–02:23 | The customer approaches |
| S19 | 02:23–02:33 | The missing roll |
| S20 | 02:33–02:43 | Six plus five |
| S21 | 02:43–02:50 | Tell it straight |
| S22 | 02:50–03:00 | The roll saved for tea |
| S23 | 03:00–03:12 | These hands now knead bread |
| S24 | 03:12–03:17 | The bakery sings again |
| S24A | 03:17–03:21 | The crew rallies around Eli |
| S25 | 03:21–03:26 | The shop opens in song |
| S25A | 03:26–03:31 | Count it true — the promise returns |
| S26 | 03:31–03:43 | A dozen, right on time |
| S27 | 03:43–03:46 | Bread to bake, floors to sweep |
| S27A | 03:46–03:49 | And promises to keep |
| S28 | 03:49–03:52 | Let them know — the company proclamation |
| S28A | 03:52–03:55 | They can count on you — final company tableau |
| S29 | 03:55–04:00 | Tomorrow, lad |
| S30 | POST-SONG | See you tomorrow |

## 3. Screenplay and image-generation prompts

All lyric anchors and pre/post dialogue are adapted from the supplied files. Scene action, camera moves, visual details for unshown characters and shot subdivisions are proposed direction. Times within source-defined sections are provisional.

### S01 — First day, before sunrise | PRE-SONG
**EXT. MORROW STREET BAKERY — PREDAWN**

**Audio / dialogue**

> No song yet. Doorbell and quiet street ambience.

**Screen direction.** Eli hesitates at the small brick bakery, checking the address before reaching for the door. His shoulders are hunched, his eager expression slightly nervous. Warm light spills from the windows onto the cool street. The player opens the door.

**Camera, edit and gameplay.** Wide eye-level establishing shot; hold, then cut inside on the bell.

**Image-generation prompt**

A small humble 1930s brick neighborhood bakery on a quiet cobbled street before sunrise, warm amber light glowing through a timber-grid window, a simple wooden door. Eli Turner, an 18-year-old with chunky angular chestnut hair, small dark rectangular eyes, a faded blue rolled-sleeve collared shirt, brown trousers, no apron yet, stands at the door reaching for the handle, nervous but eager. Cool blue exterior against warm interior, understated period setting, wide eye-level composition. Cool predawn lavender-blue sky, blocky cobblestone and brick textures, warm amber windows. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S01_first_day__before_sunrise.png`

---

### S02 — Ruth puts Eli to work | PRE-SONG
**INT. BAKERY — ENTRY AND COUNTER**

**Audio / dialogue**

> RUTH: Eli Turner?
> ELI: Yes, ma’am. First job. I got here early.
> RUTH: Good. You’re on the clock. Apron’s by the sink. Twelve rolls for the hall at seven. The man at the bench will show you how we do them.

**Screen direction.** Ruth hands Eli a time card, points toward the apron hooks and clips the breakfast order beside the packing ledger. Eli puts on his apron. Ruth is occupied but welcoming; no ominous reaction to the man at the bench. In the background, the four regular staff are already at their stations. No one sings before the music.

**Camera, edit and gameplay.** Medium two-shot from the counter; cut on her pointing gesture to the prep bench. Composite the order quantity in-engine.

**Image-generation prompt**

Inside the same bakery, a practical middle-aged woman Ruth Bell with brown hair in a tidy bun, cream work shirt, muted red apron, kind direct expression, gives young Eli Turner with angular chestnut hair, dark rectangular eyes and faded blue collared shirt a small time card. Wooden counter, simple order clip, open ledger, tan pixel-textured cloth apron on a nearby hook; warm pendant lights, cool predawn window. Medium two-shot, natural working poses, no readable generated writing. In the background four distinct silent workers: Nora gray bob, square dark glasses and mustard apron at dough prep, Tomas dark curls, medium-brown skin and brick-red apron by the tray rack, Ben chunky blond hair and dark green apron at the oven with a peel, June dark bob, red headband and muted red apron at packing. They work quietly. The coworkers wear cream work shirts; match the screenshot hair, glasses, headband and apron colors. Cool predawn lavender-blue sky, blocky cobblestone and brick textures, warm amber windows. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S02_ruth_puts_eli_to_work.png`

---

### S03 — The man at the bench | PRE-SONG
**INT. BAKERY — PREP BENCH**

**Audio / dialogue**

> SLENDERMAN: Morning, Eli. You’re going to want to turn that apron around.
> ELI: You’re Slenderman. You used to go around killing people.
> SLENDERMAN: I did terrible things. That was my old life. I’ve changed how I live.
> ELI: How does that happen? How do you go from the woods to making bread?
> SLENDERMAN: First you get up before the bread.

**Screen direction.** A long shadow crosses the wood. Eli looks up from an oversized neutral-white hand shaping dough. Slenderman bends courteously, not threateningly. Eli adjusts his apron; his eyes remain on the faceless baker. Slenderman taps the bench to launch the song.

**Camera, edit and gameplay.** Start low on hands; tilt to reveal full height; settle into the reference two-shot. Music begins on the tap.

**Image-generation prompt**

Same bakery prep bench as reference. Slenderman on the left: extremely tall slender figure, faceted elongated blank white oval head with no features, black charcoal suit, white shirt, black tie, tan pixel-textured cloth apron, large neutral-white hands. Eli on the right: short young adult, chunky brown hair, simple dark rectangular eyes, faded blue rolled-sleeve shirt and tan apron worn awkwardly. Slenderman leans down politely toward startled Eli, one hand on a lump of dough. Green bowl and brass scale at left, wooden bread rack behind, segmented dark stone arch oven at right, medium-wide frontal game-camera view. In visible background retain the five reference coworker archetypes quietly working with closed mouths, not an empty room. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S03_the_man_at_the_bench.png`

---

### S04 — The room finds its rhythm | 00:00–00:10
**INT. BAKERY — PREP BENCH**

**Audio / dialogue**

> Instrumental opening: nimble classical melody, playful and slightly sinister.

**Screen direction.** Slenderman squares the dough, taps his long fingers in time, and straightens. Eli cautiously copies his stance. A minor-feeling shadow gives way to the warmth of the workbench; the bakery, not the monster, becomes the focus. The four coworkers and Ruth are visible at the edges or in depth, working quietly during the instrumental, establishing their stations before their vocal entrance.

**Camera, edit and gameplay.** Stable medium-wide matching the reference. Fade in game HUD separately. Begin on first audible beat; do not force the older 120 BPM grid.

**Image-generation prompt**

Recreate the attached game screenshot composition: Slenderman at left, very tall blank faceted white oval head, dark suit, black tie, neutral-white hands, tan apron; Eli at right, angular chestnut hair, dark rectangular eyes, faded blue rolled sleeves, tan apron. Both behind the same flour-dusted oak table, Slenderman poised to tap beside a dough mound and Eli watching. Brass scale and muted green bowl at left, multi-pane window at far left, bread shelves centered, stone oven at right. Dawn sunlight, pendant lamp, warm muted colors, stable front-facing medium-wide game view. In deeper background and along the edges, Ruth in muted red apron, Nora gray bob, square dark glasses and mustard apron, Tomas dark curls, medium-brown skin and brick-red apron, Ben chunky blond hair and dark green apron, June dark bob, red headband and muted red apron quietly work, no singing. Preserve the two foreground character silhouettes. The coworkers wear cream work shirts; match the screenshot hair, glasses, headband and apron colors. Match the fixed slightly downward front view: scale and bowl left, bread rack center, arch oven right, five background workers in reference positions, thick pixel-textured bench in bottom third. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S04_the_room_finds_its_rhythm.png`

---

### S05 — Watch my hands | 00:10–00:20
**INT. BAKERY — PREP BENCH**

**Audio / dialogue**

> Instrumental opening continues.

**Screen direction.** Slenderman demonstrates a clean Press and then Fold. Eli watches his hands, tries the same movements a beat or phrase later and slowly relaxes. The senior baker moves with economical precision, not broad dancing.

**Camera, edit and gameplay.** Hold the fixed bench view; cut on the vocal pickup to the first memory. Teach Press and Fold through the actual rhythm interface.

**Image-generation prompt**

In the same warm bakery, a waist-up frontal two-shot of very tall faceless Slenderman in black suit, black tie and tan apron showing Eli how to fold dough with both neutral-white hands. Young Eli with chunky angular brown hair, dark rectangular eyes, blue rolled sleeves and matching apron mimics him on his own separate dough portion. Both pairs of hands clearly visible, spacious table, flour and green bowl, wooden shelves and warm oven behind. Simple clear teaching poses suitable for a game animation keyframe. In visible background retain the five reference coworker archetypes quietly working with closed mouths, not an empty room. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S05_watch_my_hands.png`

---

### S06 — The woods once went still | 00:20–00:30
**EXT. WOODS — MEMORY**

**Audio / dialogue**

> There was a time the woods grew still,
> Whenever I came near.
> I took their lives and left behind
> A town that lived in fear.

**Screen direction.** A restrained memory establishes the terrible reputation of his former life without reenacting harm. A solitary silhouette stands among trees; a distant town window closes. Slenderman’s present-day voice remains audible as narration.

**Camera, edit and gameplay.** Dissolve from his blank head in warm light to the same outline in clear cool twilight. If gameplay remains active, present the memory as a brief still or stage backdrop, not a playable new level.

**Image-generation prompt**

A stylized low-poly winter woodland at blue-gray dusk, sparse geometric bare trees, a narrow dirt path, distant small 1930s village with a few dim warm windows. Slenderman stands alone in the midground, extremely tall thin black-suited silhouette, blank faceted white oval head, white shirt and black tie, no apron in this memory. Somber and uneasy but not aggressive, hands relaxed, no victims, no gore, no weapons. Simple theatrical composition with clear cool natural light, subdued lavender-blue palette. Reuse the same coarse pixel-textured asset kit and angular silhouettes; clear cool winter light or warm readable indoor lighting as appropriate to the memory, no oppressive darkness. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S06_the_woods_once_went_still.png`

---

### S07 — The weight of the past | 00:30–00:40
**EXT. WOODS — MEMORY**

**Audio / dialogue**

> I grew ashamed of what I’d done,
> The sorrow I had sown.
> And every night beneath the trees,
> I found myself alone.

**Screen direction.** He lowers his head and sits alone beneath a tree. Hold the stillness; his posture conveys regret despite the absence of a face. No comic gesture here. The forest is empty, leaving negative space around him.

**Camera, edit and gameplay.** Slow, subtle push from a wide frame; the low vocal phrase can carry the shot without a new animation.

**Image-generation prompt**

Slenderman alone seated on a simple fallen log in a sparse low-poly winter forest at blue-gray twilight, elongated blank faceted white head tilted down, very long thin arms resting on knees, charcoal black suit, white shirt, tie, no apron. Bare faceted trees recede into clear blue-gray distance, a soft cool twilight silhouettes him. Restrained remorse through body language, spacious composition, no facial features, no violence, no horror effects. Reuse the same coarse pixel-textured asset kit and angular silhouettes; clear cool winter light or warm readable indoor lighting as appropriate to the memory, no oppressive darkness. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S07_the_weight_of_the_past.png`

---

### S08 — Leaving the woods | 00:40–00:50
**EXT. WOODLAND EDGE — WINTER MEMORY**

**Audio / dialogue**

> I left the woods one winter’s day,
> With nowhere else to go.
> I couldn’t bring the dead to life,
> Nor mend the years of woe.

**Screen direction.** Slenderman turns away from the trees and walks toward a distant village. A dusting of snow marks a different season. The movement is quiet, deliberate, with no triumphant pose; remorse has not erased the past.

**Camera, edit and gameplay.** Wide rear three-quarter view, subtle drift toward the warm destination; cut on the lyric about Ruth’s door.

**Image-generation prompt**

Winter at the edge of the same stylized woods, a modest path through thin snow toward a tiny 1930s town and warm bakery lights far ahead. Slenderman, very tall and extremely slender in black suit and tie, blank faceted white head, no apron, walks away from the forest with stooped shoulders, seen in rear three-quarter silhouette. Faceted snowbanks, sparse bare trees, soft overcast dawn, muted blue and amber palette, hopeful direction without melodrama. Reuse the same coarse pixel-textured asset kit and angular silhouettes; clear cool winter light or warm readable indoor lighting as appropriate to the memory, no oppressive darkness. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S08_leaving_the_woods.png`

---

### S09 — A knock at the back door | 00:50–00:58
**EXT. BAKERY BACK DOOR — MEMORY**

**Audio / dialogue**

> I knocked upon Miss Ruth’s back door,
> And asked for work to do.

**Screen direction.** Slenderman stands outside the service door and raises one long hand to knock. Ruth opens it and looks up. He makes a small, humble request; she studies him without panic.

**Camera, edit and gameplay.** Medium-wide from the alley, doorway light frames their height difference. Cut inside on the next vocal section.

**Image-generation prompt**

Rear service door of the same humble brick bakery in winter, amber light spilling onto a thin layer of snow. Extremely tall slim Slenderman in his black suit, white shirt and tie, blank faceted white oval head, no apron, stands politely with one hand raised to knock. Ruth Bell, middle-aged woman with brown hair in a tidy bun, cream work shirt and muted red apron, opens the timber door and looks up at him with cautious practicality. Simple alley geometry, warm interior and cool outdoor light, medium-wide two-shot. Reuse the same coarse pixel-textured asset kit and angular silhouettes; clear cool winter light or warm readable indoor lighting as appropriate to the memory, no oppressive darkness. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S09_a_knock_at_the_back_door.png`

---

### S10 — The first job: a broom | 00:58–01:07
**INT. BAKERY BACK ENTRY — MEMORY**

**Audio / dialogue**

> She looked me up, she looked me down,
> And handed me a broom.
> The terror of the countryside,
> Now sweeping out a room!

**Screen direction.** Ruth offers a very ordinary straw broom. Slenderman accepts it solemnly with both hands. Play the visual contrast straight: she treats him like a new employee, and he treats this humble task as a real responsibility.

**Camera, edit and gameplay.** Medium full-body two-shot; hold on the broom exchange and give the punchline a moment to land.

**Image-generation prompt**

Ruth Bell, practical middle-aged woman with brown hair in a bun, cream work shirt and muted red apron, hands a plain straw broom to impossibly tall thin Slenderman in black suit, white shirt, black tie and blank faceted white oval head, no apron yet. He accepts the short broom with both neutral-white hands, upright and politely serious. Inside the familiar bakery near the back door, oak floor, simple shelves and warm lamp, charming scale contrast, full-body medium-wide game cutscene frame. Reuse the same coarse pixel-textured asset kit and angular silhouettes; clear cool winter light or warm readable indoor lighting as appropriate to the memory, no oppressive darkness. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S10_the_first_job__a_broom.png`

---

### S11 — A broom! A broom! | 01:07–01:17
**INT. BAKERY — MEMORY**

**Audio / dialogue**

> A broom!
> A broom!
> Imagine such a sight!
> The creature who once haunted woods
> Was cleaning through the night!

**Screen direction.** He sweeps the bakery floor with a very short broom relative to his height. Two exaggerated but clean sweeping strokes answer the repeated words; he bends far down, then continues diligently. The window is deep blue but the shop remains warm and readable.

**Camera, edit and gameplay.** Static wide stage-like view; use one reusable left-right sweep cycle. End on the broom settling against the wall.

**Image-generation prompt**

Slenderman sweeping a modest 1930s bakery after hours, exceptionally tall slim black-suited figure with blank faceted white oval head, neutral-white hands and tie, no apron in this early memory. He is comically bent to use a normal-sized straw broom, small pile of flour and crumbs on wooden floor. Same simple prep bench and oven, deep blue window with warm readable interior, warm pendant lamp, no other people. Affectionate dry humor, uncluttered full-body side-on frame. Reuse the same coarse pixel-textured asset kit and angular silhouettes; clear cool winter light or warm readable indoor lighting as appropriate to the memory, no oppressive darkness. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S11_a_broom__a_broom.png`

---

### S12 — Learning to bake | 01:17–01:28
**INT. BAKERY — MEMORY**

**Audio / dialogue**

> I learnt to weigh, I learnt to knead,
> I burnt a loaf or two.
> But every morning I returned,
> With something more to do.

**Screen direction.** Ruth teaches him to weigh and knead; a single blackened loaf on a tray establishes an early mistake. He examines it in mild embarrassment and continues learning. Use the scale, dough and burnt loaf in one composition instead of building a long montage.

**Camera, edit and gameplay.** Medium bench two-shot; short dissolves or small reframes of the same still imply repeated mornings. Match cut his kneading hands back to the present.

**Image-generation prompt**

At the familiar oak bakery workbench in an earlier memory, Ruth Bell in cream work shirt and muted red apron demonstrates a small brass kitchen scale beside Slenderman, extremely tall, faceless faceted white head, black suit and tie, now wearing a simple tan pixel-textured cloth apron. His neutral-white hands knead a dough lump; one small comically overbaked dark loaf rests on a separate metal tray. Green bowl, warm lamp, wood shelves. Gentle teaching moment, no smoke or fire hazard, medium-wide bench framing. Reuse the same coarse pixel-textured asset kit and angular silhouettes; clear cool winter light or warm readable indoor lighting as appropriate to the memory, no oppressive darkness. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S12_learning_to_bake.png`

---

### S13 — Senior baker, same broom | 01:28–01:36
**INT. BAKERY — PRESENT DAY**

**Audio / dialogue**

> And though I lead the morning crew,
> I’ve still got sweeping left to do!

**Screen direction.** Return to the present. Slenderman stands comfortably beside Eli. Ruth nudges the old broom into view near the back door; Slenderman acknowledges it with a small gesture before returning to his own dough. Eli begins to smile. Nora, Tomas, Ben and June glance toward Slenderman as he finishes the solo; Ruth and the four staff prepare to join on the next sung phrase, not before it.

**Camera, edit and gameplay.** Match cut back to the reference camera. Slightly widen for Ruth and broom, then let the chorus open into a wider view.

**Image-generation prompt**

Present-day reference bakery, tall faceless Slenderman in dark suit, black tie and flour-dusted tan apron on the left, young Eli in blue rolled-sleeve shirt and tan apron on the right, both behind the workbench. Slenderman casually gestures toward the same worn straw broom leaning by the back door while Ruth Bell with cream work shirt and muted red apron stands nearby with a knowing smile. Dough and bowls still on bench, warm dawn light, medium-wide front view, humble proud mood. Four established coworkers in background, Nora gray bob, square dark glasses, mustard apron, Tomas dark curls, medium-brown skin, brick-red apron, Ben chunky blond hair and dark green apron, June dark bob, red headband, muted red apron, look toward the senior baker, mouths closed, ready for the coming chorus. The coworkers wear cream work shirts; match the screenshot hair, glasses, headband and apron colors. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S13_senior_baker__same_broom.png`

---

### S14 — The whole bakery bursts into song | 01:36–01:41
**INT. BAKERY — PREP BENCH / FULL ROOM**

**Audio / dialogue**

> [FULL ENSEMBLE — all staff except Eli]
> Put your shoulder to it, lad,
> Give the dough its due!

**Screen direction.** On the first chorus entrance, Ruth looks up and joins Slenderman; Nora, Tomas, Ben and June join on the same musical phrase. Their heads lift, chests open and hands settle into synchronized work motions. Eli freezes for a comic half-beat, looking from one singing coworker to another, then resumes kneading without singing. The chorus must feel like a genuine reveal, not background music.

**Camera, edit and gameplay.** Cut from the established fixed bench camera into a full-width frontal stage composition at the vocal entrance. All six singers visible, Eli foreground right. Keep the gameplay hit line fixed; allow a short reaction during an authored gap.

**Image-generation prompt**

Triumphant first chorus reveal in the reference bakery, wide frontal stage-like camera showing every worker from left window to right stone oven. Slenderman leads from the left of the oak bench, Ruth sings by the front counter, Nora holds a bowl, Tomas stands at the tray rack, Ben rests a broom on the floor and June holds a folded towel. Each sings with an expressive lifted stance and simple joyful open mouth except faceless Slenderman. Eli alone looks around in comic disbelief, hands still beside dough. Golden window light, warm hanging lamp, clear separated silhouettes, no additional people. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Exactly six singers: Slenderman (very tall, blank faceted white head, black suit/tie, tan apron, white hands); Ruth (dark bun, cream shirt, muted red apron); Nora (gray bob, square dark glasses, cream shirt, mustard apron); Tomas (dark curls, medium-brown skin, cream shirt, brick-red apron); Ben (blond angular hair, cream shirt, dark green apron); June (dark bob, red headband, cream shirt, muted red apron). Eli, seventh employee: shorter, angular brown hair, dark rectangular eyes, blue shirt with light rolled cuffs, tan apron, closed mouth, NOT singing. Five humans sing with simple open mouths; Slenderman sings through posture only. All six singers readable, no duplicates. Triumphant synchronized poses, simple shared animations; no new stage set. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S14_the_whole_bakery_bursts_into_song.png`

---

### S14A — A little work, a little good | 01:41–01:45
**INT. BAKERY — PREP BENCH / FULL ROOM**

**Audio / dialogue**

> [FULL ENSEMBLE]
> There’s a little work today,
> And a little good to do!

**Screen direction.** Every singer participates in a choreographed work phrase: Slenderman and Nora press dough, Tomas presents an empty tray, Ben makes one sweeping stroke, June folds a towel and Ruth accents the beat with her open hand. All sing together with broad theatrical energy. Eli tries to stay focused on the dough, visibly amused but silent.

**Camera, edit and gameplay.** Three-quarter wide from the left window toward the oven; make it possible to see all seven characters. Cut on a sung phrase rather than every note. Use the same four or five reusable work loops and a common chorus sway.

**Image-generation prompt**

Full bakery staff singing in harmony while performing synchronized ordinary work, wide three-quarter view of the same oak bench, shelves, left window and right oven. Slenderman and Nora pressing dough, Tomas lifting an empty tray at chest height, Ben sweeping at the far side, June folding a towel, Ruth singing with a welcoming open hand by the counter; Eli concentrating on his own dough, mouth closed. Proud expressive stage blocking, simple exaggerated poses, warm gold lighting, spacious readable silhouettes. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Exactly six singers: Slenderman (very tall, blank faceted white head, black suit/tie, tan apron, white hands); Ruth (dark bun, cream shirt, muted red apron); Nora (gray bob, square dark glasses, cream shirt, mustard apron); Tomas (dark curls, medium-brown skin, cream shirt, brick-red apron); Ben (blond angular hair, cream shirt, dark green apron); June (dark bob, red headband, cream shirt, muted red apron). Eli, seventh employee: shorter, angular brown hair, dark rectangular eyes, blue shirt with light rolled cuffs, tan apron, closed mouth, NOT singing. Five humans sing with simple open mouths; Slenderman sings through posture only. All six singers readable, no duplicates. Triumphant synchronized poses, simple shared animations; no new stage set. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S14A_a_little_work_a_little_good.png`

---

### S15 — Let the oven warm the bread | 01:45–01:50
**INT. BAKERY — OVEN / TRAY LEDGE**

**Audio / dialogue**

> [FULL ENSEMBLE]
> Let the oven warm the bread,
> Let the morning light shine through!

**Screen direction.** The crew continues singing while Slenderman receives the raw tray from Eli. Tomas clears the oven path; the others turn toward the glowing oven and then toward the rising sunlight with coordinated head turns. The musical phrase grows into a radiant full-company tableau. Eli is working, not singing.

**Camera, edit and gameplay.** Wide view toward the oven, keep all singers visible across the background and sides. Use the safe handoff pose rather than dancing with hot trays; show raw portions on the tray. Hold the golden light change on the musical lift.

**Image-generation prompt**

Broad view of the same bakery with golden dawn streaming from the left window toward the glowing stone oven at right. All six singers arranged around the workbench and aisle in joyful harmony; Slenderman receives a tray of raw dough portions from silent Eli, Tomas clears the oven aisle, Ruth, Nora, Ben and June sing facing the light, no one blocking the tray. Cozy theatrical sunrise, period props, wide readable staging; no baked order on the packing ledge yet. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Exactly six singers: Slenderman (very tall, blank faceted white head, black suit/tie, tan apron, white hands); Ruth (dark bun, cream shirt, muted red apron); Nora (gray bob, square dark glasses, cream shirt, mustard apron); Tomas (dark curls, medium-brown skin, cream shirt, brick-red apron); Ben (blond angular hair, cream shirt, dark green apron); June (dark bob, red headband, cream shirt, muted red apron). Eli, seventh employee: shorter, angular brown hair, dark rectangular eyes, blue shirt with light rolled cuffs, tan apron, closed mouth, NOT singing. Five humans sing with simple open mouths; Slenderman sings through posture only. All six singers readable, no duplicates. Triumphant synchronized poses, simple shared animations; no new stage set. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S15_let_the_oven_warm_the_bread.png`

---

### S15A — Count it true — the first company hook | 01:50–01:55
**INT. BAKERY — BENCH / OVEN AISLE**

**Audio / dialogue**

> [FULL ENSEMBLE]
> When you hand a dozen over,
> Count it true, count it true!

**Screen direction.** The entire company turns toward Eli on the hook, each marking the repeated words with a synchronized small nod and open-hand gesture. Slenderman leads with an encouraging inclination. Eli glances around, then checks the raw batch tag. The singers hit a confident unified pose at the phrase ending and return to normal work for the solo.

**Camera, edit and gameplay.** Front-facing wide ensemble hero frame. Hold the unified gesture for the hook; no fast cuts over the repeated words. Check the batch tag only, not the final packed count. Use the same positions for the reprise later.

**Image-generation prompt**

A joyful Broadway-style company tableau inside the exact reference bakery, every one of the six singing staff clearly visible in a shallow arc around the central bench. They sing the counting hook with coordinated open palms and uplifted posture, Slenderman leading tall at left. Eli at right looks at the raw batch tag and dough, lips closed, amused and slightly overwhelmed. Warm window and oven lighting, simple physical choreography, clear foreground for gameplay, no finished order or false packed count. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Exactly six singers: Slenderman (very tall, blank faceted white head, black suit/tie, tan apron, white hands); Ruth (dark bun, cream shirt, muted red apron); Nora (gray bob, square dark glasses, cream shirt, mustard apron); Tomas (dark curls, medium-brown skin, cream shirt, brick-red apron); Ben (blond angular hair, cream shirt, dark green apron); June (dark bob, red headband, cream shirt, muted red apron). Eli, seventh employee: shorter, angular brown hair, dark rectangular eyes, blue shirt with light rolled cuffs, tan apron, closed mouth, NOT singing. Five humans sing with simple open mouths; Slenderman sings through posture only. All six singers readable, no duplicates. Triumphant synchronized poses, simple shared animations; no new stage set. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S15A_count_it_true_the_first_company_hook.png`

---

### S16 — Not the entire sack! | 01:55–02:04
**INT. BAKERY — PREP BENCH**

**Audio / dialogue**

> A little flour upon the board,
> A little on your hands!
> Not the entire sack, my boy!
> We haven’t flour to spare!

**Screen direction.** While the first batch bakes, Eli begins another dough portion and overdoes the flour. A small puff rises; he looks sheepish. Slenderman steadies the bag with one hand and makes a restrained, corrective gesture with the other. Keep the comedy gentle. The ensemble has stopped singing; the nearby workers smile quietly at the flour mishap and continue their jobs.

**Camera, edit and gameplay.** Medium-wide same bench view; a single small flour particle effect accents the line. Do not obscure the player’s hands.

**Image-generation prompt**

Comedic moment at the same bakery bench. Eli, 18, chunky angular chestnut hair, dark rectangular eyes, faded blue rolled-sleeve shirt and tan apron, has tipped a small flour sack too far over his new dough portion; a small low-poly flour puff or flat decal appears and a little flour dusts his apron. Tall faceless white-headed Slenderman in black suit, tie and tan apron gently steadies the sack with a neutral-white hand, patient rather than angry. Warm window light, green bowl, scale, shelves, oven, clear hands, medium-wide reference composition. Nora, gray bob, square dark glasses and mustard apron, smiles quietly in the background; no one except Slenderman is singing. In visible background retain the five reference coworker archetypes quietly working with closed mouths, not an empty room. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S16_not_the_entire_sack.png`

---

### S17 — Press, fold, turn | 02:04–02:14
**INT. BAKERY — PREP BENCH**

**Audio / dialogue**

> Press it down!
> And fold it in!
> Give the dough a turn!
> That’s the way!
> You’re doing well!
> You’ve only just begun!

**Screen direction.** Eli performs Press, Fold and a turn of the dough in time, then resets his hands with more confidence. Slenderman demonstrates beside him and gives a small approving nod. This is the most direct visual tutorial of the number.

**Camera, edit and gameplay.** Stable medium-wide game camera; synchronize the four motion loops to lyric cues and actual note chart. End on a musical match cut from raw to cooled baked rolls.

**Image-generation prompt**

Same two bakers and unchanged bakery. Slenderman on left, tall slim black suit, tie, faceted blank white head and tan apron, demonstrates pressing and folding dough. Eli at right, chestnut angular hair, dark rectangular eyes, blue rolled-sleeve shirt and tan apron, confidently pushes a separate dough mound forward with the heels of both hands. Flour neatly spread, warm sunlight, clear readable contact poses, same oak bench, green bowl, scale and oven. No UI or notation in the image. In visible background retain the five reference coworker archetypes quietly working with closed mouths, not an empty room. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S17_press__fold__turn.png`

---

### S18 — The customer approaches | 02:14–02:23
**INT. BAKERY — PACKING LEDGE**

**Audio / dialogue**

> Here comes the lady for her bread,
> The bag is by the tray.
> No need to rush, no need to fret,
> We’ll send her on her way.

**Screen direction.** Time has passed: a cooled tray now holds exactly twelve rolls in two rows of six. Slenderman sets aside a separate thirteenth roll on his tea plate. Eli spots Mrs. Alvarez through the window, glances at the order for twelve and prematurely marks the ledger as packed. His haste sets up the accident.

**Camera, edit and gameplay.** Match cut to the same ledge with baked rolls. Medium-wide, then emphasize the paper and bag with a crop. Add ledger marks in-engine.

**Image-generation prompt**

Same bakery packing ledge, young Eli with chunky brown hair, blue rolled sleeves and tan apron looks urgently toward the window where Mrs. Alvarez approaches in a practical muted plum coat, teal scarf and tote with folded linens. On the worktop a rectangular metal tray contains EXACTLY twelve baked golden rolls, two parallel rows of six, plus exactly ONE separate roll on a small cream tea plate beside tall blank-headed Slenderman in dark suit and tan apron. Paper bag and open ledger near Eli, warm morning light, slightly elevated three-quarter view, no other loose rolls on packing surface. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S18_the_customer_approaches.png`

---

### S19 — The missing roll | 02:23–02:33
**INT. BAKERY — PACKING LEDGE**

**Audio / dialogue**

> Careful, lad!
> The edge! The tray!
> Oh...
> There goes a roll of bread.
> You’ve marked a dozen in the book,
> But count the tray instead.

**Screen direction.** Eli reaches for the paper bag, clips the tray, and one end roll drops onto the floor. Slenderman reacts with a brief warning, not a scolding. Hold the aftermath. He removes the dropped roll to the discard pail; it never returns to food service.

**Camera, edit and gameplay.** Tight three-quarter insert timed to the warning and darker turn. Pause input cues during the authored accident; do not blame the player for the scripted drop.

**Current gameplay.** The full chart stays active during the scripted drop, including its notes and sustains. [Rhythm and audio](rhythm-and-audio.md)

**Image-generation prompt**

Slightly elevated close view of the familiar wooden packing ledge and floor edge. Eli in blue rolled sleeves and tan apron freezes, reaching toward a paper bag after bumping a metal tray. EXACTLY eleven golden rolls remain on tray, six in one row and five in the other, with one obvious empty end position. Exactly one fallen roll lies on the wooden floor directly below. Slenderman’s long black sleeve and neutral-white hand reach calmly toward the fallen roll. His separate untouched tea roll remains on a small side plate. Open ledger nearby, warm light, no clutter, make the missing roll unmistakable. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S19_the_missing_roll.png`

---

### S20 — Six plus five | 02:33–02:43
**INT. BAKERY — PACKING LEDGE**

**Audio / dialogue**

> Six upon the left, my lad,
> And five upon the right.
> Eleven rolls, not twelve, my lad.
> We ought to put it right.

**Screen direction.** Slenderman points to the two rows. Eli checks each row and realizes the ledger is wrong. The dropped roll is already discarded. His face shows embarrassment rather than fear; Slenderman remains calm.

**Camera, edit and gameplay.** Near-overhead insert, then return to medium shot if needed. Overlay the row counts 6 + 5 = 11 and the premature packed value of 12 in-game.

**Image-generation prompt**

Near-overhead three-quarter view of a plain metal bakery tray on the same flour-dusted oak ledge, with EXACTLY eleven separate golden breakfast rolls arranged in two clear parallel rows: six on the left row, five on the right, a vacant sixth position on the right. Eli’s blue-sleeved hand points at the incomplete row; Slenderman’s neutral-white hand and black cuff calmly indicate the other. Open ledger and order slip to the side, one untouched spare roll on its own cream plate, no fallen roll in this frame. Unobstructed countable spacing, no printed numbers. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S20_six_plus_five.png`

---

### S21 — Tell it straight | 02:43–02:50
**INT. BAKERY — LEDGER AND COUNTER**

**Audio / dialogue**

> Tell it straight and tell it early,
> That’s how trust is won.

**Screen direction.** Eli stops, looks toward Ruth, and admits what happened. Suggested caption during available musical space: “Mrs. Bell, I checked before I counted. One rolled off. There are eleven.” Ruth: “All right. Put eleven in the book.” Eli strikes the premature entry and records eleven. Do not add spoken audio over the solo vocal unless a gap is confirmed.

**Camera, edit and gameplay.** Medium shot with Eli and Ruth in the same axis. Keep an insert or overlay for the ledger; the requested quantity stays 12, packed tally becomes 11.

**Image-generation prompt**

Young Eli with angular brown hair, dark rectangular eyes, blue rolled-sleeve shirt and tan apron looks apologetically toward Ruth Bell, middle-aged woman in cream work shirt and muted red apron at the register. Eli holds a red pencil over an open ledger at the packing ledge, shoulders lowered. Tall faceless Slenderman in black suit and tan apron stands supportively beside him. Tray of eleven rolls in two rows, spare roll still on a separate plate. Same bakery, warm soft light, sincere medium composition, avoid legible AI-generated writing. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S21_tell_it_straight.png`

---

### S22 — The roll saved for tea | 02:50–03:00
**INT. BAKERY — PACKING LEDGE**

**Audio / dialogue**

> Here’s the roll I saved for tea,
> Let’s count every one.
> Take it, lad, it’s yours to use,
> I’ve very little here to lose.

**Screen direction.** Slenderman slides his own untouched roll toward Eli. Eli hesitates, then accepts and places it in the empty slot. The small cost of generosity is visible: Slenderman’s tea plate is empty. The final verified tally waits until the explicit count at 3:31.

**Camera, edit and gameplay.** Medium close-up of hands and plate; follow the short slide. A Check cue may acknowledge the correction, but do not mark the verified dozen yet.

**Image-generation prompt**

Warm close-up of the same bakery packing surface. Slenderman’s long neutral-white hand from a charcoal suit sleeve gently offers the single golden breakfast roll on a small cream tea plate to Eli, whose youthful hand and blue rolled cuff reach to accept it. Behind the plate, metal tray shows exactly eleven rolls, six in one row and five in the other with the open slot obvious. Edge of ledger and paper bag visible. Tender ordinary gesture, simple low-poly hands and props, golden reflected light, no dramatic effects. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S22_the_roll_saved_for_tea.png`

---

### S23 — These hands now knead bread | 03:00–03:12
**INT. BAKERY — PACKING LEDGE**

**Audio / dialogue**

> These hands of mine once brought them grief,
> And now they knead the bread.
> I cannot change the past, my lad,
> But I’ll do good instead.

**Screen direction.** Slenderman briefly looks down at his open pale hands, then resumes useful work. Eli looks at him with new understanding. The spare is now on the tray, which has twelve; the tea plate is empty. The scene acknowledges the past without claiming it can be undone.

**Camera, edit and gameplay.** Close on hands, then settle into intimate medium two-shot. No flashback to violence; keep present-day work the focus.

**Image-generation prompt**

Intimate medium shot at the same bakery packing bench. Slenderman, extremely tall and thin, blank faceted white oval head tilted toward his open neutral-white hands, black suit, black tie and tan apron, stands beside Eli, short young adult with chestnut angular hair, dark rectangular eyes, blue shirt and tan apron, watching him with quiet respect. Tray of twelve golden rolls arranged six and six, empty cream tea plate, ledger still open. Warm gentle daylight, understated body language, emotional but restrained, same game materials and character models. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S23_these_hands_now_knead_bread.png`

---

### S24 — The bakery sings again | 03:12–03:17
**INT. BAKERY — PREP AND PACKING AREA**

**Audio / dialogue**

> [FULL ENSEMBLE]
> Put your shoulder to it, lad,
> Give the dough its due!

**Screen direction.** All six singers re-enter together as the arrangement opens after Slenderman’s compassionate solo. Their faces brighten and their posture rises; the group gathers naturally around the bench in support of Eli. He stands taller and begins preparing the paper bag. The repaired tray has twelve rolls but the final count has not yet been verified. No one sings on Eli’s behalf as a solo; he remains silent.

**Camera, edit and gameplay.** Match the first chorus wide shot, then gently widen as the company joins. More morning light and stronger group poses distinguish this reprise. Keep the packing surface and both rows readable.

**Image-generation prompt**

Triumphant full-company reprise in the same bakery, frontal wide shot with six staff visibly singing together, their gestures warm and encouraging toward silent Eli. Slenderman leads at left; the other five workers occupy their established stations with faces lifted and mouths open in song. Eli proudly opens a tan paper bag next to exactly twelve baked rolls, two rows of six, with an empty tea plate beside the tray. Bright morning sunlight, defined window-frame shadows, joyful but humble work setting. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Exactly six singers: Slenderman (very tall, blank faceted white head, black suit/tie, tan apron, white hands); Ruth (dark bun, cream shirt, muted red apron); Nora (gray bob, square dark glasses, cream shirt, mustard apron); Tomas (dark curls, medium-brown skin, cream shirt, brick-red apron); Ben (blond angular hair, cream shirt, dark green apron); June (dark bob, red headband, cream shirt, muted red apron). Eli, seventh employee: shorter, angular brown hair, dark rectangular eyes, blue shirt with light rolled cuffs, tan apron, closed mouth, NOT singing. Five humans sing with simple open mouths; Slenderman sings through posture only. All six singers readable, no duplicates. Triumphant synchronized poses, simple shared animations; no new stage set. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S24_the_bakery_sings_again.png`

---

### S24A — The crew rallies around Eli | 03:17–03:21
**INT. BAKERY — PACKING LEDGE**

**Audio / dialogue**

> [FULL ENSEMBLE]
> There’s a little work today,
> And a little good to do!

**Screen direction.** Nora, Tomas, Ben and June turn in pairs toward the packing ledge while Ruth sings from the counter and Slenderman opens his long arms in a restrained conductor-like gesture. Everyone keeps singing in harmony. The others do not take Eli’s task away: he prepares the bag and checks the label himself with a closed-mouth smile.

**Camera, edit and gameplay.** Slightly elevated three-quarter wide centered on Eli, with all six singers visible in a loose semicircle behind and beside him. Keep hands unobstructed and the verified tally pending. Two paired gestures are enough for choreography.

**Image-generation prompt**

Joyful six-singer bakery company in a loose semicircle framing their young colleague at the packing ledge, viewed from a slightly elevated three-quarter angle. Slenderman tall on left, Ruth and the four established workers singing with coordinated approving gestures and open mouths. Eli alone silently prepares the bag and label; exactly twelve rolls in two rows of six remain on the tray, empty tea plate to side. Stronger group staging than first chorus, golden daylight, familiar set, no applause crowd. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Exactly six singers: Slenderman (very tall, blank faceted white head, black suit/tie, tan apron, white hands); Ruth (dark bun, cream shirt, muted red apron); Nora (gray bob, square dark glasses, cream shirt, mustard apron); Tomas (dark curls, medium-brown skin, cream shirt, brick-red apron); Ben (blond angular hair, cream shirt, dark green apron); June (dark bob, red headband, cream shirt, muted red apron). Eli, seventh employee: shorter, angular brown hair, dark rectangular eyes, blue shirt with light rolled cuffs, tan apron, closed mouth, NOT singing. Five humans sing with simple open mouths; Slenderman sings through posture only. All six singers readable, no duplicates. Triumphant synchronized poses, simple shared animations; no new stage set. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S24A_the_crew_rallies_around_eli.png`

---

### S25 — The shop opens in song | 03:21–03:26
**INT. BAKERY — FRONT WINDOW / COUNTER**

**Audio / dialogue**

> [FULL ENSEMBLE]
> Let the oven warm the bread,
> Let the morning light shine through!

**Screen direction.** Ruth turns the opening sign while continuing to sing with Slenderman and all four workers. The bell sounds in an available musical gap and Mrs. Alvarez enters, pleased by the lively shop. The four coworkers spread into a celebratory diagonal from the oven to the counter. Eli remains at his packing station with the unsealed bag; the customer is not a singer.

**Camera, edit and gameplay.** Wide camera from the packing ledge toward the front window. Frame the entire company as a diagonal rather than a crowd, and leave a clear path to the counter. Use an in-engine sign and doorbell.

**Image-generation prompt**

Wide sunlit view of the same bakery looking toward the front window and counter. All six staff sing in harmony, Ruth turning a small wooden opening sign, Slenderman and four coworkers making a cheerful diagonal behind the bench. Mrs. Alvarez, in muted plum coat and teal scarf with a tote of table linens, arrives smiling but not singing. Eli alone silently prepares an unsealed paper bag beside the twelve-roll tray. Bright golden morning light, theatrical staging of familiar modest shop, no generated writing. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Exactly six singers: Slenderman (very tall, blank faceted white head, black suit/tie, tan apron, white hands); Ruth (dark bun, cream shirt, muted red apron); Nora (gray bob, square dark glasses, cream shirt, mustard apron); Tomas (dark curls, medium-brown skin, cream shirt, brick-red apron); Ben (blond angular hair, cream shirt, dark green apron); June (dark bob, red headband, cream shirt, muted red apron). Eli, seventh employee: shorter, angular brown hair, dark rectangular eyes, blue shirt with light rolled cuffs, tan apron, closed mouth, NOT singing. Five humans sing with simple open mouths; Slenderman sings through posture only. All six singers readable, no duplicates. Triumphant synchronized poses, simple shared animations; no new stage set. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S25_the_shop_opens_in_song.png`

---

### S25A — Count it true — the promise returns | 03:26–03:31
**INT. BAKERY — PACKING LEDGE / FULL COMPANY**

**Audio / dialogue**

> [FULL ENSEMBLE]
> When you hand a dozen over,
> Count it true, count it true!

**Screen direction.** On the repeated hook, the entire bakery company sings directly toward Eli with proud, synchronized open palms. Eli does not mouth the words: he answers with a focused nod and positions his finger at the first row. Everyone is celebrating his honesty, not declaring the count finished. End with a held company pose leading into Slenderman’s solo count.

**Camera, edit and gameplay.** Front-facing full ensemble hero shot, closer than the first chorus but show all six singers. Keep the two rows unobstructed and cut to the elevated tray insert when the solo begins.

**Image-generation prompt**

Triumphant company chorus keyframe, seven employees clearly visible around the familiar oak packing bench. All six singers project the hook with broad joyful expressions and synchronized open hands; Slenderman stands tallest left with blank faceted white head. Eli is the only silent employee, mouth closed, pointing at the first of two neat rows of six baked rolls beside an open empty paper bag and empty tea plate. Same bakery, bright light and rich golden palette; Mrs. Alvarez may wait quietly at the far counter. No final tally shown. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Exactly six singers: Slenderman (very tall, blank faceted white head, black suit/tie, tan apron, white hands); Ruth (dark bun, cream shirt, muted red apron); Nora (gray bob, square dark glasses, cream shirt, mustard apron); Tomas (dark curls, medium-brown skin, cream shirt, brick-red apron); Ben (blond angular hair, cream shirt, dark green apron); June (dark bob, red headband, cream shirt, muted red apron). Eli, seventh employee: shorter, angular brown hair, dark rectangular eyes, blue shirt with light rolled cuffs, tan apron, closed mouth, NOT singing. Five humans sing with simple open mouths; Slenderman sings through posture only. All six singers readable, no duplicates. Triumphant synchronized poses, simple shared animations; no new stage set. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S25A_count_it_true_the_promise_returns.png`

---

### S26 — A dozen, right on time | 03:31–03:43
**INT. BAKERY — PACKING LEDGE**

**Audio / dialogue**

> Six upon this side, my lad,
> And six upon that line!
> Twelve for the hall, and there we are,
> A dozen, right on time!

**Screen direction.** Eli counts the first row and then the second with deliberate gestures while Slenderman sings. Only after both counts does Eli record twelve confirmed, fill the bag and fold it closed. Preserve the promised quantity and visible correction in the ledger. The rest of the company has stopped singing for Slenderman’s solo; they keep the aisle clear. Eli counts silently with gestures, not a vocal response.

**Camera, edit and gameplay.** Use the exact camera from the eleven-roll insert. Overlay 6 + 6 = 12 and update the ledger. After the count, animate bagging; use the final sung phrase to transition to the counter.

**Image-generation prompt**

Near-overhead close-up matching the earlier eleven-roll shot, same metal tray and warm oak packing ledge, now EXACTLY twelve golden rolls in two evenly spaced parallel rows of six, no empty slot. Eli’s blue-sleeved hand points at the final roll and Slenderman’s neutral-white hand with black cuff rests beside the other row. Open empty paper bag, open ledger and now EMPTY cream tea plate nearby. Very clear countable geometry, simple low-poly roll shapes, soft warm daylight, no generated numbers or text. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S26_a_dozen__right_on_time.png`

---

### S27 — Bread to bake, floors to sweep | 03:43–03:46
**INT. BAKERY — FULL BAKERY / COMPANY FINALE**

**Audio / dialogue**

> [GRAND FULL ENSEMBLE]
> There’s bread to bake!
> And floors to sweep!

**Screen direction.** After Eli has verified twelve, filled and folded the bag in S26, the music opens into its biggest ensemble entrance. Slenderman rises to full height, Ruth and all four workers sing with expansive posture, and the work gestures become theatrical accents: empty tray raised safely, broom swept, towel flourished, hands lifted. Eli carries the sealed order toward the counter, smiling silently. This is a triumphant company number, not an ordinary cleanup shot.

**Camera, edit and gameplay.** Wide hero view, slightly lower camera than previous choruses. Hold the first strong accent as the full room becomes a stage. Use simple safe prop poses and a shared two-step sway; clear Eli’s walking path.

**Image-generation prompt**

Grand musical-theater finale in the exact modest bakery, wide slightly low camera capturing all six staff singing together with joyful bold gestures: Slenderman full height at left, Ruth at counter, Nora with bowl, Tomas holding an empty tray safely, Ben sweeping and June lifting a folded towel. Eli walks toward counter with a sealed tan paper bag, closed-mouth smile, never singing. Radiant golden sunlight and oven glow, simple low-poly forms, strong clear silhouettes, no stage spotlights or new environment. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Exactly six singers: Slenderman (very tall, blank faceted white head, black suit/tie, tan apron, white hands); Ruth (dark bun, cream shirt, muted red apron); Nora (gray bob, square dark glasses, cream shirt, mustard apron); Tomas (dark curls, medium-brown skin, cream shirt, brick-red apron); Ben (blond angular hair, cream shirt, dark green apron); June (dark bob, red headband, cream shirt, muted red apron). Eli, seventh employee: shorter, angular brown hair, dark rectangular eyes, blue shirt with light rolled cuffs, tan apron, closed mouth, NOT singing. Five humans sing with simple open mouths; Slenderman sings through posture only. All six singers readable, no duplicates. Triumphant synchronized poses, simple shared animations; no new stage set. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S27_bread_to_bake_floors_to_sweep.png`

---

### S27A — And promises to keep | 03:46–03:49
**INT. BAKERY — FRONT COUNTER / COMPANY FINALE**

**Audio / dialogue**

> [GRAND FULL ENSEMBLE]
> And promises to keep!

**Screen direction.** The grand ensemble continues to sing as Eli slides the verified order to Mrs. Alvarez. She accepts it with both hands, visibly grateful but silent during the singing. Ruth and the five other singers frame the handoff from their places, looking proudly toward the real customer. The promise is fulfilled in full view of the singing company.

**Camera, edit and gameplay.** Three-quarter wide counter view with Eli and customer foreground, all six singers visible in a shallow arrangement behind. A single Slide gesture completes the handoff. Let the musical phrase carry the scene; use a silent thank-you nod or a confirmed rest.

**Image-generation prompt**

A triumphant musical company frames a wholesome customer handoff at the same wooden counter, all six staff singing behind and beside Eli with lifted faces and proud open gestures. Silent Eli in blue shirt slides a closed tan paper bag to Mrs. Alvarez in plum coat and teal scarf, who receives it with both hands, smiling but not singing. Slenderman towers at left, Ruth near the counter, four distinct coworkers clearly visible. Warm morning window and stone oven, wide three-quarter framing, no loose order bread. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Exactly six singers: Slenderman (very tall, blank faceted white head, black suit/tie, tan apron, white hands); Ruth (dark bun, cream shirt, muted red apron); Nora (gray bob, square dark glasses, cream shirt, mustard apron); Tomas (dark curls, medium-brown skin, cream shirt, brick-red apron); Ben (blond angular hair, cream shirt, dark green apron); June (dark bob, red headband, cream shirt, muted red apron). Eli, seventh employee: shorter, angular brown hair, dark rectangular eyes, blue shirt with light rolled cuffs, tan apron, closed mouth, NOT singing. Five humans sing with simple open mouths; Slenderman sings through posture only. All six singers readable, no duplicates. Triumphant synchronized poses, simple shared animations; no new stage set. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S27A_and_promises_to_keep.png`

---

### S28 — Let them know — the company proclamation | 03:49–03:52
**INT. BAKERY — FULL BAKERY / CLEANUP BENCH**

**Audio / dialogue**

> [GRAND FULL ENSEMBLE]
> Let them know!
> Let them know!

**Screen direction.** After the handoff, the full company faces outward on the first call and turns back toward Eli on the second. The four coworkers use the same simple step-and-open gesture, Ruth lifts her hand, and Slenderman spreads his long arms. Eli clears the empty tray and folds the towel while the others sing; he looks increasingly delighted by the absurd grandeur of his first shift.

**Camera, edit and gameplay.** Use a broad frontal stage view with all six singers in full or three-quarter figure. The paired calls drive one synchronized turn rather than two rapid cuts. Keep Eli’s gameplay pose in the foreground.

**Image-generation prompt**

Full bakery ensemble singing a triumphant double proclamation with coordinated open arms, lively expressions and a simple synchronized step, arranged across the original bakery like a small stage. Slenderman stands tall center-left, Ruth and the four established coworkers sing with simple joyful open mouths. Eli silently folds the familiar striped towel beside the now-empty order tray at the front right, delighted but not performing vocals. The customer and delivered bag are no longer at the bench. Defined window shadows, warm wood, oven glow, bold celebratory composition. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Exactly six singers: Slenderman (very tall, blank faceted white head, black suit/tie, tan apron, white hands); Ruth (dark bun, cream shirt, muted red apron); Nora (gray bob, square dark glasses, cream shirt, mustard apron); Tomas (dark curls, medium-brown skin, cream shirt, brick-red apron); Ben (blond angular hair, cream shirt, dark green apron); June (dark bob, red headband, cream shirt, muted red apron). Eli, seventh employee: shorter, angular brown hair, dark rectangular eyes, blue shirt with light rolled cuffs, tan apron, closed mouth, NOT singing. Five humans sing with simple open mouths; Slenderman sings through posture only. All six singers readable, no duplicates. Triumphant synchronized poses, simple shared animations; no new stage set. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S28_let_them_know_the_company_proclamation.png`

---

### S28A — They can count on you — final company tableau | 03:52–03:55
**INT. BAKERY — FULL BAKERY / FINAL TABLEAU**

**Audio / dialogue**

> [GRAND FULL ENSEMBLE]
> They can count on you!

**Screen direction.** This is the largest visual and emotional moment of the song. All six singers hit a unified, sustained triumphant pose around Eli: Slenderman fully upright, Ruth smiling proudly, Nora, Tomas, Ben and June with lifted chests and confident open gestures. The ensemble directs the final declaration toward the young man, who stands with the folded towel and a modest closed-mouth smile. Hold until the solo pickup; do not rush into the ending. On Slenderman’s final solo, the staff release their poses and resume quiet work.

**Camera, edit and gameplay.** Widest centered company hero shot, slightly low theatrical perspective, clear depth and every singer visible. Let the warm morning key light reach its brightest controlled state on the held harmony. Lock the camera and hold; no score popups over faces. Cut back to the intimate S29 two-shot on the solo pickup.

**Image-generation prompt**

Grand triumphant final company tableau in the same warm low-poly bakery, every one of the six singers clearly visible in a proud symmetrical stage-like formation around silent young Eli. Slenderman stands at his full extraordinary height, faceted blank white head lifted, long arms open; five human coworkers sing with simple open mouths, lifted posture and broad celebratory gestures. Eli stands front-right with a folded towel, humble closed-mouth smile, slightly astonished, never singing. Empty order tray, familiar green bowl, bread rack, arched oven and radiant golden window light. A Broadway-like climax rendered as an attainable indie game screenshot, no confetti, new set, giant audience or elaborate effects. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Exactly six singers: Slenderman (very tall, blank faceted white head, black suit/tie, tan apron, white hands); Ruth (dark bun, cream shirt, muted red apron); Nora (gray bob, square dark glasses, cream shirt, mustard apron); Tomas (dark curls, medium-brown skin, cream shirt, brick-red apron); Ben (blond angular hair, cream shirt, dark green apron); June (dark bob, red headband, cream shirt, muted red apron). Eli, seventh employee: shorter, angular brown hair, dark rectangular eyes, blue shirt with light rolled cuffs, tan apron, closed mouth, NOT singing. Five humans sing with simple open mouths; Slenderman sings through posture only. All six singers readable, no duplicates. Triumphant synchronized poses, simple shared animations; no new stage set. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S28A_they_can_count_on_you_final_company_tableau.png`

---

### S29 — Tomorrow, lad | 03:55–04:00
**INT. BAKERY — PREP BENCH**

**Audio / dialogue**

> Tomorrow, lad...
> There’s more to do!
> [Final orchestral chord.]

**Screen direction.** Slenderman pauses with his cup of tea, inclines his blank head toward Eli and sings the last line. Eli answers with a closed-mouth smile. The bench is clear, the empty plate is still there, and the two now look like coworkers. The other staff release the final pose and return to silent work out of the main frame. Eli never sings the final line.

**Camera, edit and gameplay.** Medium-wide locked reference angle; a small light or camera easing on the final chord. Hold through the actual audio end.

**Image-generation prompt**

The familiar golden bakery bench in morning light, same two characters in their established places. Very tall thin Slenderman on left, faceted blank white oval head, dark suit, black tie, tan apron, holding a modest cup of tea and tilting his head toward Eli. Eli at right with chunky brown hair, dark rectangular eyes, faded blue rolled sleeves and tan apron smiles back, relaxed hands on cleared bench. Empty tea plate and folded striped towel, bread rack, oven and window unchanged, peaceful warm closing tableau, medium-wide frontal game shot. A few established staff may be visible softly in the background returning to quiet work with closed mouths, not singing. In visible background retain the five reference coworker archetypes quietly working with closed mouths, not an empty room. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S29_tomorrow__lad.png`

---

### S30 — See you tomorrow | POST-SONG
**INT. BAKERY — BENCH AND APRON HOOKS**

**Audio / dialogue**

> RUTH: You told me while we had time to fix it. Can you come back tomorrow?
> ELI: What time?
> SLENDERMAN: A quarter to five.
> ELI: I’ll be here. Want me to put the kettle on?
> SLENDERMAN: I’d like that.

**Screen direction.** After the song, Ruth offers the next day’s time card. Slenderman notices flour on his saucer; Eli wipes it away with a clean corner of the towel, then hangs his apron. End on the empty bench and bakery bell before results. This spoken coda is optional if the game already has a different closing sequence.

**Camera, edit and gameplay.** Medium three-shot, then a final hold or fade on the empty bench using the same environment. Dialogue follows the track, not the final sung phrase.

**Image-generation prompt**

Same warm bakery after the order is delivered. Ruth Bell, middle-aged woman with hair in bun, cream work shirt and muted red apron, offers a small time card to Eli, young brown-haired baker in faded blue shirt and tan apron. Tall faceless Slenderman in black suit and tan apron stands beside a cup and saucer, Eli holding a clean folded striped towel. All three relaxed, cleared wooden bench, golden daylight, simple familiar props, quietly hopeful medium-wide group composition, no generated writing. Dusty mauve plaster, coarse brown timber, tan cloth, golden left-window sunrise, peach-pink/lavender-blue sky, defined window shadows, cool fill, amber oven and pendant. Preserve reference layout and scale. Render a crisp 16:9 real-time low-poly 3D game keyframe matching the attached APPROVED v2 gameplay screenshot. Angular toy-like meshes, visible flat polygon faces, matte surfaces with deliberately coarse nearest-neighbor pixel textures: blocky square color patches on wood, plaster, cloth and stone; same treatment on outdoor assets. Slenderman, if present, has a featureless faceted white oval head and neutral-white neck, hands and all exposed skin. Humans have chunky angular hair, small dark rectangular eyes and simple faces. No painterly surfaces, smooth untextured models, photorealism, high-poly/Pixar-like look, Minecraft cubes, full-screen pixelation, heavy bloom, blur, fog, CRT/PS1 distortion, horror effects, UI, captions, text or watermarks.

**Export:** `S30_see_you_tomorrow.png`

---

## 4. Production checks

- Confirm the actual vocal phrase boundaries against the final MP3 before authoring chart events or cuts.
- Compare every frame to the approved v2 screenshot: visible facets, coarse blocky surface texels, crisp rendering, neutral-white Slenderman head/neck/hands, muted apron palette and five matching coworker designs. Reject smooth or painterly generations and aggressive post-processing.
- Verify fixed bench camera and full-company chorus presets, clear hands and all six singers. Reuse meshes and loops.
- Ensure the count-sensitive images show exactly the required rolls, with the tea roll separate until offered.
- No readable AI-generated numbers, labels, subtitles or game UI; implement as engine overlays.
- Keep the opening and coda dialogue outside the song. During the bridge and handoff, use silent captions or confirmed musical rests for extra dialogue.
- Deliver the final bag only after the verified count. Ensure the order arrives regardless of rhythm misses.
- Review the entire sequence at full song speed and with sound muted for visual comprehension.
- In all 12 chorus frames, verify that Slenderman, Ruth, Nora, Tomas, Ben and June are visibly singing together, with Eli visibly not singing. At solo passages every other mouth must be closed except for authored spoken dialogue.
- The three chorus sequences must clearly escalate in energy, camera breadth and posture; hold the final full-company tableau through the last ensemble harmony. Never trade away the ensemble for a close-up in a marked chorus.
- Confirm the same six singer designs in every chorus, correct mouth poses, no duplicated characters, and no blocked player hands. Reuse work loops and shared singing animation to keep the production feasible.

### Source files
- `Lyrics-to-musical-number-Musical-number-script.txt` — musical structure and lyrics.
- `Slenderman_Gets_a_Job_Ultra_Game_Design_Document.md` — narrative, world, characters and gameplay.
- `music_slenderman_gets_a_job.mp3` — duration checked with ffprobe; lyric synchronization not audited.
- `Slenderman_Gets_a_Job_Art_Style_Guide_v2(1).md` — mandatory visual direction.
- `gameplay_screenshot_01(1).webp` — approved reference; portable PNG: `Slenderman_Gets_a_Job_Art_Reference_v2.png`.
- Previous ensemble screenplay — story, shot IDs, timings and chorus structure retained; older smooth concept superseded.
