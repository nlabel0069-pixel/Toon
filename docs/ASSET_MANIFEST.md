# Asset manifest

This file is the source of truth for third-party content used by the game. Do not import an asset into a distributable build until the exact package archive and its included license have been checked.

| Asset / package | Intended use | License / free tier | Source | Status |
|---|---|---|---|---|
| Quaternius Toon Shooter Game Kit | Animated third-person character/enemy models and environment pieces | CC0; 74 models, 17 character animations, glTF/FBX/OBJ/Blend | https://quaternius.com/packs/toonshootergamekit.html | Primary character candidate; not imported. Does not provide a ready FPS arms/viewmodel rig. |
| Quaternius 50+ LowPoly Guns | Weapon model alternatives | CC0; free name-your-price ZIP | https://quaternius.itch.io/50-lowpoly-guns | Primary weapon candidate; not imported. Weapon models need first-person positioning/animation. |
| Quaternius Animated Guns | Animated weapon alternatives | CC0; 6 animated guns, FBX/OBJ/Blend | https://quaternius.com/packs/animatedguns.html | Candidate; not imported. Weapon-only animations; no arms rig. |
| Quaternius Downtown City MegaKit — Standard | Modular urban map pieces | CC0; free Standard ZIP, 300+ pieces | https://quaternius.itch.io/downtown-city-megakit | Primary environment candidate; not imported. |
| Quaternius Downtown City MegaKit — Source | Prebuilt engine projects and source extras | Paid tier; do not use | https://quaternius.itch.io/downtown-city-megakit | Excluded from free-only scope. |
| Godot Ultimate Toon Shader | Cel-shading materials and rim-lighting | CC0; free source shader; full preset/material pack is a separate paid tier | https://binbun3d.itch.io/godot-ultimate-toon-shader | Primary shader candidate; not imported. |
| Kenney Interface Sounds | UI sound effects | CC0 | https://kenney.nl/assets/interface-sounds | Candidate; not imported. |

## Important integration gaps
- Build a dedicated first-person arms/viewmodel rig; the Toon Shooter Game Kit is a third-person character kit, not an FPS arms pack.
- Weapon models require consistent scale, grip alignment, muzzle and magazine anchors, plus separate reload/fire animation setup.
- Prefer glTF 2.0 for Godot imports when the package offers it.
- The free Downtown Standard package is the intended choice; do not depend on the paid Source project.
- Use the free shader source and create our own small set of materials; do not depend on paid preset bundles.

## Integration rules
- Preserve original license and attribution files with imported assets.
- Keep source archives outside the runtime asset directory.
- Convert and optimize models/textures for Godot Compatibility renderer and Web export.
- Avoid unnecessarily large textures and uncompressed audio.
- Record imported paths, scale corrections, material overrides and any edits.
- Do not use trademarked character likenesses or copyrighted game assets without permission.
