# Prototype architecture

## Runtime flow
`scenes/Main.tscn` builds a temporary training arena, creates the player and spawns target dummies. The geometry is deliberately procedural and temporary so gameplay can be tested without waiting for art imports.

## Systems
- `Player.tscn` + `scripts/player/player_controller.gd`: CharacterBody3D movement, mouse look, hitscan firing, magazine and reserve ammo.
- `scripts/ui/combat_hud.gd`: runtime HUD; no gameplay state is stored in the UI.
- `TargetDummy.tscn` + `scripts/game/target_dummy.gd`: damageable training target.
- `scripts/game/main.gd`: prototype arena assembly and spawn points.

## Rendering and platform
Use Godot 4.6 Compatibility renderer for broad WebGL support. Keep materials simple, avoid expensive screen-space effects, and profile on target mobile devices before raising visual quality.

## Next milestones
1. Validate scene parsing and gameplay in Godot 4.6.
2. Replace primitive target and weapon visuals with licensed stylized models.
3. Add touch input overlay and configurable sensitivity.
4. Add team bots, round objectives, score and respawn loop.
5. Build two compact tactical maps with clear sightlines and flank routes.
6. Add audio, comic-book impact effects and final cel-shaded art direction.

## Known prototype limitations
- No multiplayer, bot navigation, weapon switching, sound or touch controls yet.
- Player health is a HUD placeholder; damage intake is not implemented.
- Hitscan combat is local and intended for offline prototype validation.
- Engine import/runtime has not been validated until tested in Godot 4.6.
