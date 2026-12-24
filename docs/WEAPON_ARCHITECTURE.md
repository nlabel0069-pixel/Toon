# Weapon architecture

## Runtime ownership

- `player_controller.gd` owns locomotion, view rotation and input routing.
- `weapon_inventory.gd` owns the ordered loadout and slot selection.
- `weapon_controller.gd` owns the active weapon runtime state and dispatches attacks by `WeaponDefinition.weapon_type`.
- `combat_hud.gd` displays health, ammo and the active weapon name.
- `WeaponDefinition` Resources contain shared tuning; mutable ammunition is stored by weapon id in the runtime controller.

## Current loadout

| Slot | Definition | Behaviour |
|---|---|---|
| 1 | Cartoon rifle | Hitscan, magazine and reserve ammo, timed reload |
| 2 | Baseball bat | Short-range ray attack with melee damage/cooldown |
| 3 | Brick | Spawns a physics projectile with finite throw count |

Keys 1/2/3 select slots. LMB attacks with the active weapon. R requests a reload; weapons without magazines ignore it.

## Extension rules

Do not put weapon-specific attack logic in player movement. Add new tuning as a `.tres` Resource and route new behaviour through the weapon type/controller boundary. Keep shared Resource data immutable at runtime; store per-instance ammo, cooldown and durability in runtime state.

## Known limitations and verification

- The rifle, bat and brick viewmodels are still placeholders; imported Asset3 weapon art and animation rigs are not wired.
- Melee currently uses a camera ray query, not an animated swing window or swept hit volume.
- The brick projectile is a simple rigid body; collision layers, impact effects and pickup/refill loops need in-engine tuning.
- The active weapon name is shown in HUD, but there is no dedicated weapon wheel or mobile touch selector.
- Validate GDScript parsing, Resource loading, projectile collision and all combat flows in Godot 4.6 before treating them as runtime-tested.


## Physics hit response

The target dummy is now a `RigidBody3D` with a capsule collider. Weapon hits pass the ray origin into `apply_hit`, allowing the target to receive directional impulse and a small torque response. Brick impacts use a stronger impulse. The target enters a short down state at zero health, ignores additional damage during that interval, then restores health and stabilizes. This is a single-body knockback prototype, not a fully articulated ragdoll.


## Articulated ragdoll prototype

The target dummy is a controller root that constructs ten rigid-body segments at runtime: torso, head, upper/lower arms and upper/lower legs. Nine `Generic6DOFJoint3D` connections link neck, shoulders, elbows, hips and knees. Linear motion is locked at each joint and angular motion has per-joint limits. Each segment has its own capsule collider and toon material. A segment script forwards damage to the root controller while preserving the struck body, so impact impulses are applied to the actual hit limb rather than always to the torso.

Adjacent and non-adjacent ragdoll parts are excluded from mutual collision to reduce solver instability; each segment still collides with the arena. The parts start frozen in a stable standing pose. The first hit unfreezes the articulated body; after a lethal down state, the controller resets segment transforms and velocities and freezes them again. This is a deterministic prototype recovery pose, not an animated stand-up or active balance controller.

The joint limits use the Godot 4.6 `Generic6DOFJoint3D` axis properties. Their exact feel and solver stability still require in-engine tuning.
