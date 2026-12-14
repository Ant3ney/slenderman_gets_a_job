# Slenderman Gets a Job Art Style Guide

**Version:** 2.0 (current visual direction)\
**Status:** Approved reference supplied by the project owner, December 13, 2026.\
**Engine / target:** Godot 4, web/browser play.\
**Audience:** Human developers, 3D artists, and AI implementation agents.

## 1. Source of truth

![Approved gameplay reference: a busy low-poly bakery at sunrise, with coarse pixel textures, Slenderman and Eli kneading dough at the front bench, and five coworkers behind them.](Slenderman_Gets_a_Job_Art_Reference_v2.png)

- Source upload: `gameplay_screenshot_01` (PNG, 1672 × 941).
- Portable reference: `Slenderman_Gets_a_Job_Art_Reference_v2.png` (unchanged copy of the source upload).
- This guide and the new reference supersede all previous art style guides, generated bakery concepts, and conflicting visual descriptions in the game design document. Story, rhythm mechanics, and other nonvisual requirements are unchanged.
- Keep this Markdown file and its PNG reference together. Inspect the actual reference before creating or modifying assets.

## 2. Style in one sentence

**A warm, retro-inspired low-poly 3D musical with deliberately coarse, pixelated surface textures, angular toy-like characters, a lively 1930s neighborhood bakery, and hopeful sunrise lighting.**

It should look like a stylized real-time game, not a painting or a high-budget animated film. Beauty comes from color, composition, expressive silhouettes, and the warm activity of the room rather than detailed geometry.

### Required visual qualities

- Clearly visible polygon faces and angular geometry, particularly on heads, hair, arms, loaves, lamps, and the stone oven.
- Low-resolution, visibly blocky surface textures on wood, plaster, fabric, stone, and other broad surfaces.
- Matte, softly lit materials; retain pronounced geometric edges and recognizable texture pixels.
- Simplified, stylized human faces with small dark eyes, chunky hair, and readable head poses.
- Cozy, productive early-morning atmosphere, with golden light, a peach-pink horizon, and a cool lavender-blue upper sky.
- A populated bakery. The two lead characters remain the focus, while coworkers perform ordinary work in the background.
- Broad, fixed, stage-like camera framing during bench gameplay.
- Slenderman's skin remains neutral white across his entire exposed body.

### Do not substitute

- Smooth, clean, untextured low-poly materials everywhere. The coarse textures are a defining change from the earlier art direction.
- Painterly 2D illustrations, photorealism, cinematic Pixar-like characters, or detailed high-poly sculpting.
- Minecraft-style cubic characters, 2D pixel-art sprites, or a heavily pixelated final screen. The world is polygonal 3D; the surfaces have pixelated textures.
- Aggressive PS1 vertex wobble, texture warping, CRT scanlines, chromatic aberration, or horror filters. These are not visible requirements of the reference.
- Dark nighttime lighting, oppressive fog, sinister color grading, or a deserted bakery.

## 3. Reference composition

The approved image is a nearly 16:9, UI-free view of the bakery bench. The camera looks slightly down at the work surface while keeping both main characters' faces and hands readable.

| Region | Required visual content |
| --- | --- |
| Left | Large wooden gridded window overlooking simplified town rooftops at sunrise; weighing scale and olive-green mixing bowl in the foreground. |
| Left-center | Slenderman, towering over the other workers, leaning toward his dough. |
| Center background | Wooden bread rack with repeated golden loaves; flour sacks and coworkers at a secondary work area. |
| Right-center | Eli, in a blue shirt and tan apron, working on his own piece of dough and looking toward Slenderman. |
| Right | Large dark stone arch oven, chimney, glowing amber interior, oven worker, and another worker shaping dough. |
| Top | Timber supports, a simple faceted pendant lamp, hanging greenery. |
| Foreground | Thick wooden workbench with a coarse grain texture, scattered flour, two dough portions, a shallow tray, and a striped towel. |

Foreground characters are larger and clearer than background characters. Preserve open space around their heads and arms. Background activity adds depth without competing for attention. The original image contains five background workers; aim to reproduce that density when practical, not five bespoke character builds.

## 4. Character design

### Slenderman (non-negotiable)

- Extremely tall and slender, with angular shoulders, long limbs, and a recognizable black suit silhouette.
- Blank, faceted white oval head; no eyes, nose, mouth, ears, or hair.
- **Head, neck, hands, and any other exposed skin use one neutral-white material.** Never introduce peach, tan, pink, or human flesh-colored skin. Warm illumination may tint the white slightly, but the underlying material must remain white.
- Black suit, white collared shirt, narrow black tie, and tan cloth apron.
- Long angular sleeves, simple segmented arms, and blocky articulated or mitten-like hands.
- Head inclination and body posture express attention and kindness. He is a competent senior baker, not a threatening monster in this scene.

### Eli (playable trainee)

- Young adult, significantly shorter than Slenderman, with a compact, slightly stylized head and body.
- Chunky, angular brown hair modeled in a few large shapes.
- Simplified face with small dark rectangular eyes and minimal brows, nose, and mouth detail.
- Faded blue work shirt, rolled light cuffs, and tan apron.
- Warm human skin tones distinguish him from Slenderman.
- Readable hand movements and head turns communicate his reactions. Avoid an expensive facial rig.

### Coworkers (modular ensemble)

The screenshot depicts a varied group: a dark-haired woman near the window, a gray-haired worker with glasses, a dark-haired worker carrying a bread tray, a blond oven worker, and a dark-bobbed worker with a headband on the right.

Use a shared simple human body mesh or modular primitive construction. Vary skin tone, hair shape and color, apron color, accessories, height, and posture. Reuse meshes and animation loops. Keep cream work shirts and muted red, mustard, or green aprons consistent with the bakery setting. These visual archetypes are not new named story characters unless the narrative design explicitly assigns them a role.

## 5. Modeling rules

- Build shapes from cubes, tapered boxes, low-sided cylinders, and low-poly spheres. Use simple custom meshes only where they materially improve the silhouette.
- Preserve flat face normals on faceted forms. Hard edges or restrained bevels are preferable to dense subdivision.
- Build the window, shelving, workbench, and timber frame from repeated box meshes. Repeat a single loaf mesh with small rotations or scale differences.
- Build the oven from a simple block or half-cylinder structure with an arch of wedge-like stone segments. Use a dark inset and emissive orange surface for its interior; no fluid or fire simulation.
- Model dough as flattened low-poly spheres. Use texture or a few dark cuts to indicate bread scoring.
- Use a flat apron mesh or simple wrap attached to the body; no cloth simulation. Use a bent plane for the towel and simple angular leaf clusters for hanging plants.
- Hide unnecessary geometry below the bench or outside the fixed camera's view where practical.

### Suggested starting budgets (not measured from the image)

| Asset | Triangle target |
| --- | ---: |
| Lead character | 1,000 to 3,000 |
| Background character | 500 to 1,500 |
| Individual small prop | 30 to 300 |
| Oven / major fixture | 200 to 1,200 |

These are flexible targets for an efficient prototype, not required exact counts. Prioritize the approved silhouettes and avoid spending time reducing already inexpensive meshes.

## 6. Texture and material system

The pixelated texture treatment is essential. The reference shows square, irregular color patches on the tabletop, apron, walls, and oven stones, while the overall image remains relatively crisp.

| Surface | Treatment |
| --- | --- |
| Wood | Medium-to-dark warm brown; chunky, directional grain and irregular low-resolution color variations. |
| Plaster | Muted dusty mauve/taupe; subtle coarse mottling, no detailed wall damage. |
| Stone and metal | Dark gray-brown stone blocks and charcoal metal; low-resolution surface variation. |
| Cloth | Tan, cream, blue, green, or muted red; restrained pixelated weave or patch pattern. |
| Bread and dough | Golden baked crust or pale wheat dough; faceted shading with sparse texture variation. |
| Skin | Mostly flat or subtly varied matte material. Slenderman must remain white. |
| Plants | Chunky green leaves in a few tones; low-poly leaf geometry or simple cards. |

### Godot implementation starting point

- Use shared `StandardMaterial3D` resources with high roughness (approximately 0.8 to 1.0) and near-zero metallic for most surfaces. Use a separate simple material for metal where needed.
- Start with small tileable base-color textures (32×32 or 64×64 for repeated surfaces; up to 128×128 for larger atlases). These are suggested asset sizes, not properties verified from the reference.
- Use nearest-neighbor texture sampling, preferably with mipmaps for world textures when appropriate, to preserve the blocky surface appearance while reducing distant shimmer. Test the actual web renderer; adjust texture filtering or UV scale if motion causes excessive aliasing.
- Scale UVs so texture patches are visible at the gameplay camera distance. Avoid stretching individual texels over an entire large object or making textures too fine to read.
- Share a small texture atlas and palette across props and characters where convenient.
- Do not add detailed normal maps, complex PBR workflows, or a full-screen pixelation shader just to imitate the reference. The texture appearance should originate primarily from the materials.
- Use a small alpha-masked flour decal or low-resolution texture patch across the tabletop. Do not model individual flour grains.

## 7. Palette

The following approximate colors are suggested starting points based on the visual relationships in the screenshot. They are not calibrated measurements or exact texture samples. Lighting will alter their rendered appearance.

| Role | HEX |
| --- | --- |
| Morning sunlight | `#FFD078` |
| Horizon peach | `#F4A46F` |
| Upper sky lavender-blue | `#979ACB` |
| Dusty plaster | `#796368` |
| Warm wood | `#865126` |
| Dark timber | `#50301E` |
| Oven stone | `#645351` |
| Oven glow | `#F49A24` |
| Slenderman suit | `#252323` |
| Slenderman skin | `#F5F3F1` |
| Shirt and cuffs | `#E1D3BC` |
| Apron tan | `#B59A71` |
| Eli shirt blue | `#424E83` |
| Coworker red | `#813E34` |
| Coworker green | `#535B3D` |
| Olive bowl | `#777335` |
| Bread crust | `#C78330` |
| Dough | `#DEC08A` |

Keep the palette cohesive and slightly subdued. Let sunlight and baked bread provide the strongest warm color accents. Avoid neon saturation and black crushed shadows.

## 8. Lighting and atmosphere

The room should feel busy, humble, and reassuring. The sun is low, but this is **sunrise**, not sunset or late night.

1. **Primary daylight:** one warm directional light from the left window at a low angle. Start near 25 to 35° elevation, then adjust the angle to match the image composition. Create diagonal window-frame shadows on the walls and bench.
2. **Ambient fill:** soft neutral or slightly cool fill. Keep suit folds, workers, and the stone oven legible in shadow. Retain depth rather than flattening all shadows.
3. **Pendant:** faceted dark shade with a warm yellow emissive bulb/interior. Add an inexpensive local light only if the scene needs it.
4. **Oven:** warm emissive interior, amber-lit bread, and at most one inexpensive local light if necessary. The oven is not the dominant scene light.
5. **Exterior:** pastel sunrise sky behind simplified rooftops. Use a background card, low-poly silhouettes, or a simple sky texture instead of a full exterior level.

The image has defined cast shadows and visible contrast without a dark horror look. Match the brightness and readability before adding effects. No expensive volumetric lighting is required.

## 9. Camera, render, and post-processing

- Use a fixed medium-wide front-facing camera for the main bench gameplay. Match the reference's nearly 16:9 framing; keep both leads visible from the head through their hands.
- Begin with a narrow-perspective camera or orthographic camera and adjust using the actual reference. Avoid exaggerated wide-angle distortion.
- The foreground table spans the frame and occupies approximately the bottom third. Slenderman is left of center, Eli right of center, with a clear view of the dough.
- Keep background workers and shelves recognizable, without strong depth-of-field blur.
- Target Godot's Compatibility renderer for the browser build. Establish the visual style with geometry, texture sampling, and basic lighting before considering custom shaders.
- Prefer a crisp normal-resolution image. Subtle color grading is optional; no heavy bloom, full-screen blur, strong grain, or heavy vignette.
- Do not bake game HUD, captions, rhythm lanes, score, or other interface into the art. Render UI on separate canvas layers. Ensure the final HUD does not obscure essential hand movements.
- Other story shots may use the same visual language and scene kit; the fixed bench camera is the first implementation priority.

## 10. Animation and ensemble staging

Use simple loopable joint or transform animations. Preserve the musical rhythm while avoiding complex simulations.

| Performer | Minimum animation |
| --- | --- |
| Slenderman | Steady knead: forearms lower, dough squashes, hands return; occasional head tilt. |
| Eli | Matching knead with a small timing offset, plus readable input-triggered motion when gameplay calls for it. |
| Background mixing workers | Reused short stir or knead loops. |
| Bread carrier | Static holding pose with slight idle sway; optional short tray movement. |
| Oven worker | Simple two-pose tray or peel movement. |

Give background workers different loop phases. Their presence should make the musical feel like work is happening all around the player; they do not need independent navigation, task AI, lip-sync, or interactive gameplay. Do not invent additional systems solely to reproduce the still image.

## 11. Solo-developer production priorities

The approved reference is a visual target, not proof of an existing functioning 3D scene. The earlier one-day budget remains a constraint for the bench prototype. The fuller ensemble and texture treatment are additional scope, so build in priority order.

| Priority | Deliverable |
| --- | --- |
| P0 | Fixed camera, Slenderman, Eli, foreground bench, dough, white skin, visible facets, coarse textures, and warm morning lighting. |
| P1 | Window and town silhouettes, bread rack, oven, scale, bowl, repeated loaves, shared background worker meshes and poses. |
| P2 | Full five-worker ensemble, extra props, plants, striped towel, independent idle loops, and final polish. |

**Suggested eight-hour allocation** (estimate, assuming existing game scaffolding and reusable or rapidly built primitive assets):

- 1 hour to block out scene and camera.
- 2 hours to create or adapt the two lead characters and shared human base.
- 1.5 hours to construct major fixtures and repeated props.
- 1 hour to apply shared low-resolution textures and palette.
- 1 hour to establish sunrise lighting and shadows.
- 1 hour to add shared worker variants and simple lead/background motion.
- 0.5 hour to export to browser, test, and trim costly features.

If the time budget runs short, retain the P0 style and simplify background animations, props, or worker count. Do not revert to smooth untextured models or change the morning mood. Achieving every detail in the reference from scratch in one day is not guaranteed. Add P2 features after the core visual scene is stable.

## 12. Acceptance checklist

- [ ] The new `gameplay_screenshot_01` image is used as the art source of truth, not the earlier smooth low-poly concept.
- [ ] The scene reads as real-time low-poly 3D with visibly faceted forms and deliberately coarse surface textures.
- [ ] The room feels like a busy, wholesome bakery at sunrise, not an empty horror environment.
- [ ] Slenderman is tall, faceless, black-suited, and aproned; every exposed part of his skin is neutral white.
- [ ] Eli is recognizable by his chunky brown hair, blue shirt, tan apron, and shorter proportions.
- [ ] The fixed camera preserves the lead characters' silhouettes and hand/dough readability.
- [ ] Background workers share the visual language and support the scene rather than distracting from it.
- [ ] Materials, light, and shadows resemble the reference without relying on expensive post-processing or detailed sculpting.
- [ ] The art remains separate from the game HUD.
- [ ] The exported Godot web build is visually inspected and performance-tested on the intended hardware; no untested FPS claim is made.

## 13. Instructions for AI implementation agents

Treat the image and this guide as mandatory visual direction for all new game art. Compare the implemented scene directly against the approved image at the gameplay camera angle. Preserve the existing rhythm gameplay, audio, UI behavior, and project scaffolding unless the user separately requests changes. Prefer reusable assets, shared textures, simple meshes, and cheap lighting over additional systems. Do not recreate the previous smooth concept or introduce high-detail art. Technical values and production estimates in this document are proposed implementation defaults, not measured properties of the image or verified build results. Report any deviations from the reference and any untested assumptions after implementation.
