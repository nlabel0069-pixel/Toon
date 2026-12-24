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
- [x] Godot 4.6 editor import and parser validation (headless editor scan); repeated against the current main snapshot in the cloud on 2026-12-24.
- [x] Headless runtime startup and gameplay smoke tests (scene, player, weapon switching, ammo, projectile and ragdoll recovery); current main also passed a cloud scene-instantiation test for Player, HUD and MobileTouchControls.
- [x] Chromium WebGL 2 boot test: current Web export loaded in headless Chromium/SwiftShader; canvas initialized at 780×437, WebGL 2 context available, Godot 4.6 Compatibility renderer reported, no JS exception or boot-failure event captured.
- [x] Browser startup no longer requests pointer lock from `_ready`; capture is deferred to a real left-click user gesture.
- [ ] Verify pointer lock is acquired and released through actual browser interaction.
- [ ] Collision and hitscan test at near/far distances.
- [ ] Melee hit range and attack cadence test.
- [ ] Target knockback, angular response and down-state recovery test.
- [ ] Articulated joint stability, self-collision and floor-contact test.
- [ ] Verify Generic6DOFJoint3D angular limits and frozen-to-active transitions in Godot 4.6.
- [ ] Ragdoll recovery pose and repeated-hit stress test.
- [x] Brick projectile spawn, launch path and ammunition consumption; physical trajectory and collision response still need visual/in-engine playtesting.
- [x] Magazine state persistence and reload transfer tested in Godot 4.6 headless runtime.
- [x] Web release export completed in cloud with Godot 4.6 official export templates; HTML/JS/WASM/PCK and PWA icon/manifest/service-worker artifacts verified.
- [x] PWA export generated a standalone/landscape manifest, three icon sizes and a service worker.
- [ ] Verify service-worker install, offline reload and Add to Home Screen on real devices.
- [x] Mobile touch-control layer added as a separate player subsystem: virtual joystick, right-side drag-look, fire, jump, reload and three weapon-slot buttons.
- [x] Touch actions release on touch end and all held actions are cleared on application focus loss and node exit.
- [x] Cloud GDScript interaction test simulated joystick forward/neutral, look-touch assignment, fire press/release and focus-loss cleanup successfully; this does not replace physical-device testing.
- [x] HUD uses viewport-aware sizing, moves status labels to the top edge and hides desktop hints on touch devices.
- [x] Weapon controller emits attack events only after a successful attack/throw dispatch.
- [x] Viewmodel feedback tweens implement ranged recoil, melee swing and throwable wind-up/return; visual timing still needs in-engine tuning.
- [ ] Mobile touch-input interaction test on a real touchscreen device/browser (cloud simulation only; physical touch still pending).
- [ ] Mobile HUD layout and performance test across portrait/landscape viewport sizes.

## Known risks to verify in engine
- Godot project input event serialization must be confirmed by opening the project in Godot 4.6.
- Resource script class registration and `.tres` references must be confirmed by editor import.
- RigidBody3D contact monitoring and collision masks need validation against target/player layers.
- Generic6DOFJoint3D limits, solver stability, segment mass ratios and frozen-to-active transitions need in-engine tuning.
- The current ragdoll has no animated motors or blended stand-up animation; recovery is a direct transform reset.
- HUD anchor/offset behaviour must be checked at 16:9, ultrawide and mobile aspect ratios; mobile touch controls currently use viewport-relative placement and still need device validation.
- Weapon viewmodel depth and camera clipping need visual tuning.
- The prototype uses a simple ray query for hitscan and melee; weapon collision layers and target collision masks need validation.

Do not mark unchecked items as passed without an actual engine/runtime test.
