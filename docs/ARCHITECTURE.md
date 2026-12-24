# Prototype architecture

## Runtime flow
`scenes/Main.tscn` builds a temporary training arena, creates the player and spawns three articulated target dummies. Geometry is procedural and intentionally temporary while gameplay systems are being established.

## Systems
- `Player.tscn` + `scripts/player/player_controller.gd`: CharacterBody3D movement, mouse look, health state, HUD bootstrap and numeric weapon-slot input.
- `scripts/weapons/weapon_inventory.gd`: three-slot loadout (cartoon rifle, baseball bat, brick) and active-definition switching.
- `scripts/weapons/weapon_controller.gd`: ranged hitscan, melee hitscan, throwable projectiles, per-weapon ammo persistence and reload cancellation when switching weapons.
- `resources/weapons/*.tres` + `scripts/weapons/weapon_definition.gd`: data-driven weapon tuning.
- `scripts/ui/combat_hud.gd`: runtime HUD; gameplay state remains outside the UI.
- `TargetDummy.tscn` + `scripts/game/target_dummy.gd`: runtime-built ten-part articulated ragdoll with nine limited 6DOF joints, segment damage forwarding and timed reset.
- `scripts/game/main.gd`: procedural prototype arena and spawn points.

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
- The current arena, target bodies and weapon viewmodels use primitive procedural geometry.
- No multiplayer, bot navigation, round objectives, score loop or touch controls yet.
- Player damage API and HUD are present, but no enemy attack loop currently calls the damage API.
- Audio is not yet integrated.
- The current ragdoll recovery is a direct pose reset, not an animated stand-up sequence.
- Engine import/runtime has not been validated until tested in Godot 4.6.
