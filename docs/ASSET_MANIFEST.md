# Asset manifest

This file is the source of truth for third-party content used by the game. Do not import an asset into a distributable build until its exact package license has been checked and recorded.

| Asset / package | Intended use | License | Source | Status |
|---|---|---|---|---|
| Quaternius Toon Shooter Game Kit | Character/enemy models, animation and environment pieces | CC0 (verify package archive's included license) | https://quaternius.com/packs/toonshootergamekit.html | Candidate; not imported |
| Quaternius 50+ LowPoly Guns | Weapon model alternatives | CC0 (verify included license) | https://quaternius.itch.io/50-lowpoly-guns | Candidate; not imported |
| Quaternius Animated Guns | Animated weapon alternatives | CC0 (verify included license) | https://quaternius.com/packs/animatedguns.html | Candidate; not imported |
| Quaternius Downtown City MegaKit | Modular urban map pieces | Check exact free download/package license | https://quaternius.com/packs/downtowncitymegakit.html | Candidate; not imported |
| Godot Ultimate Toon Shader | Cel-shading materials | CC0 (verify included license) | https://binbun3d.itch.io/godot-ultimate-toon-shader | Candidate; not imported |
| Kenney Interface Sounds | UI sound effects | CC0 | https://kenney.nl/assets/interface-sounds | Candidate; not imported |

## Integration rules
- Preserve original license and attribution files with imported assets.
- Keep source archives outside the runtime asset directory.
- Convert and optimize models/textures for Godot Compatibility renderer and Web export.
- Prefer glTF 2.0 for 3D models; avoid unnecessarily large textures and uncompressed audio.
- Record imported paths, scale corrections, material overrides and any edits.
- Do not use trademarked character likenesses or copyrighted game assets without permission.
