# Project agent instructions

## AI Context workflow

Start at the [AI Context index](ai_context/index.md) before reading another file in `ai_context/`. Follow the task routes to the narrowest relevant documents. Open additional topics as the work needs them.

Check the relevant code, configuration, and runtime behavior before relying on a documented claim. The current implementation determines what the game does today. Follow the approved visual direction for new artwork and use the game design document for story and nonvisual design. [Art Style Guide v2](docs/art-style/Slenderman_Gets_a_Job_Art_Style_Guide_v2.md) · [Ultra Game Design Document](docs/Slenderman_Gets_a_Job_Ultra_Game_Design_Document.md)

## Directing the game

Stage every opening, playable number, memory, collapse and coda in live 3D. Use the generated shot image and its screenplay direction as required references. Match cast, silhouettes, costumes, props, lighting, camera placement and the timing of the action. Check the rendered shot with the lanes and captions visible. Keep the same composition and story beats in Reduced Motion. [Shot references and staging scripts](ai_context/presentation.md)

## Maintaining AI Context

- Capture verified, reusable project knowledge that takes work to rediscover. Link to repository evidence and label planned behavior explicitly.
- Update the relevant leaf when behavior changes. Correct or remove claims that no longer hold.
- Give each leaf one subject and a descriptive lowercase Markdown filename. Register it in its immediate parent index. Add a child index only when a group of topics needs its own routes.
- Use the columns `Task | Read next | Purpose` in every index. Write each route as an action and link directories through their `index.md`.
- Keep secrets, machine-specific paths, transcripts, and temporary debugging output out of context documents.
- Validate relative links and parent routes. Run `git diff --check` and inspect new files as well as the tracked diff.
