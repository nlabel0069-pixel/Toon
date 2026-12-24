# Weapon architecture

## Current prototype

Player locomotion and ranged weapon state are separate:

- `scripts/player/player_controller.gd` owns movement, view rotation, input routing, and the first-person viewmodel attachment point.
- `scripts/weapons/weapon_controller.gd` owns magazine state, reserve ammunition, fire cadence, hitscan queries, damage dispatch, reload timing, and weapon-related HUD updates.
- `scripts/ui/combat_hud.gd` remains a presentation-only CanvasLayer.

The player creates the weapon controller as a child and injects the player body, camera, and HUD through `configure()`. This avoids hard-coded scene paths inside the weapon logic and gives future weapon implementations a clear integration boundary.

## Extension path

Do not add melee or throwable behavior to the ranged controller. Add separate implementations behind a small common contract when they are introduced:

- ranged: `fire()`, `reload()`, ammunition state;
- melee: `attack()`, attack cooldown, hit window / overlap query;
- throwable: `throw_item()`, inventory count, projectile spawn.

`WeaponDefinition` is now a custom Resource at `scripts/weapons/weapon_definition.gd`. The default rifle data lives in `resources/weapons/cartoon_rifle.tres`. It stores weapon identity/type, damage, attack interval, range, magazine size, reserve ammo, reload duration, and optional viewmodel/projectile scenes. Runtime state such as current ammo remains in the controller, not in the shared Resource. New weapon definitions can be added as `.tres` resources without changing player movement code.

## Current limitations

- The prototype still has one placeholder hitscan rifle.
- Weapon viewmodel is a temporary primitive mesh; no imported rig or animation is connected yet.
- Health is currently a prototype HUD value, not a complete damage/death/respawn system.
- Mobile touch input and weapon switching are not implemented.
- Validate scripts and scenes in Godot 4.6 before treating this architecture as runtime-tested.
