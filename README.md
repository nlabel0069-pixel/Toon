# Bitka o Ćwierćdolara — Cartoon Tactical FPS

A Godot 4.6, web-first, cartoon-styled FPS prototype. The visual direction combines readable combat with exaggerated proportions, bold colors, comic-book feedback and playful environments.

## Current prototype systems
- First-person movement, mouse look and jump.
- Three weapon slots: cartoon rifle, baseball bat and throwable brick.
- Data-driven weapon definitions and per-weapon ammunition state.
- Hitscan ranged and melee attacks, reload and physics projectile throwing.
- Procedural weapon feedback: rifle recoil, baseball-bat swing and brick throw motion.
- Runtime HUD with health, active weapon, ammo and hit marker.
- Three articulated ragdoll training targets in a procedural arena.
- Godot Compatibility renderer selected for WebGL-oriented development.

## Design pillars
1. Tactical readability: clear silhouettes, predictable weapon handling, readable lanes and cover.
2. Cartoon presentation: cel shading, controlled bold palette, exaggerated hit feedback and stylized props.
3. Mobile-ready architecture: gameplay systems separated from input presentation; virtual joystick, drag-look and touch action controls are implemented.
4. Web-first delivery: installable landscape PWA export with service-worker offline caching.
5. Free assets only: every third-party asset must have its exact license recorded in `docs/ASSET_MANIFEST.md`.

## Structure
- `project.godot` — project settings.
- `scenes/` — entry, player, target and projectile scenes.
- `scripts/player/` — first-person controller.
- `scripts/weapons/` — inventory, weapon behavior and definitions.
- `scripts/game/` — arena and target logic.
- `scripts/ui/` — runtime HUD.
- `resources/weapons/` — weapon tuning resources.
- `docs/` — architecture, asset manifest and QA notes.

## Run
Open this folder in Godot 4.6 and run the project (F6/F5). Primitive placeholder geometry is intentional: gameplay systems are being established before external art is integrated.

## Asset policy
No paid assets. Do not redistribute third-party archives unless their license explicitly permits it. Prefer official download links and record license, source URL, version and imported paths.

## Validation status
Godot 4.6 editor import and headless gameplay checks pass. The Web export has been loaded in Chromium with WebGL 2, and the PWA manifest, icons and service worker have been verified. Pointer-lock interaction, offline installation, touch controls and mobile performance still require dedicated testing. See `docs/QA.md`.
