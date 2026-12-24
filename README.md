# Bitka o Ćwierćdolara — Cartoon Tactical FPS

A Godot 4.6, web-first, cartoon-styled tactical FPS prototype. The visual direction combines readable competitive FPS combat with exaggerated proportions, bold colors, comic-book feedback and playful environments.

## First playable slice
- First-person movement and mouse look.
- Hitscan firing, reload and ammunition state.
- Simple target dummies for combat validation.
- Runtime HUD with health, ammo and crosshair.
- Web export compatibility using the Compatibility renderer.

## Design pillars
1. Tactical readability: clear silhouettes, predictable weapon handling, readable lanes and cover.
2. Cartoon presentation: cel shading, saturated but controlled palette, exaggerated hit feedback and stylized props.
3. Mobile-ready architecture: gameplay systems separated from input presentation; touch controls follow desktop/web validation.
4. Free assets only: every third-party asset must have its exact license recorded in `docs/ASSET_MANIFEST.md`.

## Structure
- `project.godot` — project settings.
- `scenes/` — entry and gameplay scenes.
- `scripts/player/` — first-person controller.
- `scripts/weapons/` — weapon behavior.
- `scripts/game/` — match flow and targets.
- `scripts/ui/` — runtime HUD.
- `docs/` — architecture, asset manifest and QA notes.

## Run
Open this folder in Godot 4.6 and run the project (F6/F5). Primitive placeholder geometry is intentional: gameplay is validated before external art is integrated.

## Asset policy
No paid assets. Do not redistribute third-party archives unless their license explicitly permits it. Prefer official download links and record license, source URL, version and imported paths.

## Status
Prototype foundation in progress. Static file checks are not a substitute for a Godot editor/runtime test; engine validation must be reported separately.
