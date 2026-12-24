# QA checklist

## Static review
- [x] Main scene points to a valid project path.
- [x] Player and target scenes reference their scripts.
- [x] Gameplay systems are separated by responsibility.
- [x] Health and ammunition HUD updates are independent.
- [x] Hitscan query excludes the player body by RID.
- [x] Ranged weapon tuning is stored in a reusable WeaponDefinition resource.
- [x] Default rifle tuning is externalized to a .tres resource.
- [x] Third-party asset candidates are listed with license status.
- [ ] Godot 4.6 editor import and parser validation.
- [ ] Desktop/Web runtime test.
- [ ] Mouse capture and release test.
- [ ] Collision and hitscan test at near/far distances.
- [ ] Magazine, empty-magazine and reload test.
- [ ] Web export test with Compatibility renderer.
- [ ] Mobile performance and touch-input test.

## Known risks to verify in engine
- Godot project input event serialization must be confirmed by opening the project in Godot 4.6.
- HUD anchor/offset behavior must be checked at 16:9, ultrawide and mobile aspect ratios.
- Weapon viewmodel depth and camera clipping need visual tuning.
- The prototype uses a simple ray query; weapon collision layers and target collision masks need validation.

Do not mark unchecked items as passed without an actual engine/runtime test.
