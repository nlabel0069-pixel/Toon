# QA checklist

## Static review
- [x] Main scene points to a valid project path.
- [x] Player and target scenes reference their scripts.
- [x] Gameplay systems are separated by responsibility.
- [x] Health and ammunition HUD updates are independent.
- [x] Hitscan query excludes the player body by RID.
- [x] Ranged weapon tuning is stored in a reusable WeaponDefinition resource.
- [x] Default rifle tuning is externalized to a .tres resource.
- [x] Inventory defines rifle, bat and brick slots.
- [x] Player routes numeric 1/2/3 actions to inventory selection.
- [x] Weapon controller dispatches ranged, melee and throwable attack types.
- [x] Ammo state is retained per weapon id when switching.
- [x] Throwable dependencies are validated before ammunition is consumed; failed projectile setup leaves ammo unchanged.
- [x] Brick projectile has a dedicated scene and impact callback.
- [x] HUD exposes the active weapon name.
- [x] Target dummy uses a rigid body for directional knockback.
- [x] Hitscan and brick impacts pass an impact origin to target damage.
- [x] Target dummy guards its down state and restores health after a delay.
- [x] Target dummy builds ten rigid-body segments with nine angular-limited 6DOF joint connections.
- [x] Segment colliders forward damage while preserving the directly hit body.
- [x] Recovery resets segment transforms and velocities to the authored layout.
- [x] Ragdoll starts frozen and activates physics on the first hit.
- [x] Recovery returns the ragdoll to a frozen standing pose.
- [x] Joint definitions include locked linear axes and per-joint angular limits.
- [x] Ragdoll segments are excluded from mutual collision to reduce self-collision instability.
- [ ] Godot 4.6 editor import and parser validation.
- [ ] Desktop/Web runtime test.
- [ ] Mouse capture and release test.
- [ ] Collision and hitscan test at near/far distances.
- [ ] Melee hit range and attack cadence test.
- [ ] Target knockback, angular response and down-state recovery test.
- [ ] Articulated joint stability, self-collision and floor-contact test.
- [ ] Verify Generic6DOFJoint3D angular limits and frozen-to-active transitions in Godot 4.6.
- [ ] Ragdoll recovery pose and repeated-hit stress test.
- [ ] Brick throw count, trajectory and collision test.
- [ ] Magazine, empty-magazine and reload test.
- [ ] Web export test with Compatibility renderer.
- [ ] Mobile performance and touch-input test.

## Known risks to verify in engine
- Godot project input event serialization must be confirmed by opening the project in Godot 4.6.
- Resource script class registration and `.tres` references must be confirmed by editor import.
- RigidBody3D contact monitoring and collision masks need validation against target/player layers.
- Generic6DOFJoint3D limits, solver stability, segment mass ratios and frozen-to-active transitions need in-engine tuning.
- The current ragdoll has no animated motors or blended stand-up animation; recovery is a direct transform reset.
- HUD anchor/offset behaviour must be checked at 16:9, ultrawide and mobile aspect ratios.
- Weapon viewmodel depth and camera clipping need visual tuning.
- The prototype uses a simple ray query for hitscan and melee; weapon collision layers and target collision masks need validation.

Do not mark unchecked items as passed without an actual engine/runtime test.
