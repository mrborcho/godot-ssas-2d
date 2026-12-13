# SSAS-2D — ProceduralGfxAPI for Godot 4

![Godot 4](https://img.shields.io/badge/Godot-4.x-478CBF)
![Version](https://img.shields.io/badge/version-1.0.0-00cfff)
![License: MIT](https://img.shields.io/badge/license-MIT-green)
![GDScript](https://img.shields.io/badge/GDScript-API-478CBF)

> **Analytic SDF anti-aliasing and real-pixel neon profiles for Godot 4 2D games.**

[Versión en español](README.md)

**SSAS-2D** is the technique behind this package: analytic SDF smoothing in 2D
(per-pixel coverage with `fwidth()`) and neon outlines/halos computed in
**real pixels** (`size_px`), independent of the aspect ratio, with quality
profiles ready to apply from GDScript.

> 📄 **Project page:** <https://mrborcho.github.io/godot-ssas-2d/>

Author: **Kike Fuentes Álvarez** · License: **MIT** (see [`LICENSE`](LICENSE)) ·
Tested on **Godot 4.7** (Compatibility/OpenGL ES 3.0) · Version **1.0.0**

## Contents

- [`addons/procedural_gfx/procedural_gfx_api.gd`](addons/procedural_gfx/procedural_gfx_api.gd)
  — static API (`class_name ProceduralGfxAPI`) with general profiles
  (`Profile`) and neon profiles (`NeonProfile`).
- `shaders/procedural_aa.gdshader` — rounded SDF rectangle (fill + border)
  with analytic anti-aliasing.
- `shaders/neon_sdf_aspect.gdshader` — neon outline and halo in real pixels.
- `shaders/ssas_2d.gdshader` — luminance smoothing and adaptive sharpening
  fullscreen pass.
- `demo/` — demo scene with a profile selector.

## Installation

1. Copy the `addons/procedural_gfx/` folder into the `addons/` folder of your
   Godot 4 project (or unzip the `v1.0.0` release ZIP — *Releases* tab of
   this repository — into your project root).
2. Use `ProceduralGfxAPI` directly from GDScript. **No editor plugin
   activation is required**: this is an API + shaders library, not an
   `EditorPlugin`.

## Minimal example

```gdscript
var mat := ProceduralGfxAPI.create_neon_material(
    ProceduralGfxAPI.NeonProfile.LASER_CRISP, Vector2(256, 256))
ProceduralGfxAPI.set_neon_colors(mat, Color.html("#00cfff"), Color.html("#bdf3ff"))
mi_rect.material = mat

ProceduralGfxAPI.apply_profile_to_viewport(get_viewport(), ProceduralGfxAPI.Profile.CRISP)
```

## Profiles

### Smoothing (`Profile`)

| `Profile` | `aa_softness` | `softness` (SSAS) | `sharpen` (SSAS) | MSAA viewport |
|---|---|---|---|---|
| `CRISP` | 0.75 | 0.25 | 0.35 | 2X |
| `BALANCED` | 1.0 | 0.55 | 0.25 | 4X |
| `SMOOTH_ART` | 1.45 | 0.85 | 0.10 | 4X |
| `PERFORMANCE` | 0.65 | 0.0 | 0.0 | Disabled |

### Neon (`NeonProfile`)

| `NeonProfile` | Stroke | Halo | Intensity |
|---|---|---|---|
| `LASER_CRISP` | 2.5 px | 18 px | 1.05 |
| `ARCADE_GLOW` | 3.0 px | 28 px | 1.35 |
| `CYBER_HAZE` | 3.5 px | 45 px | 1.7 |

> **Performance warnings:** the SSAS pass (`ssas_2d`) covers the whole screen
> (5 reads per pixel): avoid it or disable it on weak TVs/mobiles, and do not
> apply the SSAS material on the `PERFORMANCE` profile. `CYBER_HAZE` glows a
> lot on small elements; reserve it for large backgrounds and frames. On
> mobile/TV, `CRISP` + `LASER_CRISP` is the best sharpness/cost balance.

## Demo

Open `addons/procedural_gfx/demo/demo.tscn` and run it:

- **A** — cycles the profile of the analytic smoothing example.
- **Space** — toggles the fullscreen SSAS pass.

## Screenshots: with and without SSAS-2D in Pulso Neón

1280×720 captures of the game **Pulso Neón** with the same seed, board, and
instant (simulation frozen for the shot). The only difference is SSAS-2D
enabled (Q0) versus disabled (no halos, no SSAS pass, no MSAA):

<p align="center">
  <img src="docs/assets/demo-ssas-antes-despues.gif" width="640" alt="Animated demo: the same Pulso Neón run alternating with and without SSAS-2D">
</p>

<p align="center">
  <img src="docs/assets/screenshots/pulso-neon-gameplay-ssas-on.png" width="49%" alt="Pulso Neón gameplay with SSAS-2D: neon halo on the board frame">
  <img src="docs/assets/screenshots/pulso-neon-gameplay-ssas-off.png" width="49%" alt="Pulso Neón gameplay without SSAS-2D: thin frame with no halo">
</p>

- **With the system:** SDF neon line and halo (`LASER_CRISP`) on the board
  frame, fullscreen SSAS pass during gameplay (Q0/Q1), and 2X MSAA
  (`CRISP`). In menus, the same neon draws the focused button's halo.
- **Without the system:** only the game's own thin frame and focus shadow;
  no SSAS pass and no MSAA.
- **Identical in both:** logic, HUD, and tiles (SDF textures baked at startup).

And in motion (real recording on Godot 4.7: the halo follows the focused
button in the menu and frames the board during gameplay as the wave advances):

<p align="center">
  <img src="docs/assets/demo-ssas-en-movimiento.gif" width="640" alt="Animated demo of Pulso Neón in motion: menu and gameplay halos">
</p>

Enlarged detail and a full explanation on the
[project page](https://mrborcho.github.io/godot-ssas-2d/#capturas).

## In Pulso Neón

SSAS-2D is used in the game *Pulso Neón*, created by Kike Fuentes Álvarez:

- The neon shader (*Laser Crisp* profile) draws the glowing board frame
  during gameplay and the halo behind the focused button in menus.
- The SSAS 2D pass (*Crisp* profile) is enabled during gameplay only at
  quality Q0/Q1; at Q2/Q3 the *Performance* profile is used (no MSAA).
- The profiles govern MSAA according to the game's adaptive quality.
- Board tiles use the same SDF math "baked" into textures generated at
  startup (no per-frame shader cost).

## Repository structure

```text
addons/procedural_gfx/   The addon: API, shaders, demo, LICENSE and plugin.cfg
docs/                    GitHub Pages site (index.html + assets)
icon.png                 Addon icon (Asset Library)
.gitattributes           The Asset Library ZIP only includes addons/
CITATION.cff             Metadata for citing this software from GitHub
README.en.md             This file (English version)
```

## License

MIT — use, modify, and distribute it, keeping the copyright and license
notice. Copyright © 2026 Kike Fuentes Álvarez. See [`LICENSE`](LICENSE).

## Credits

Created by **Kike Fuentes Álvarez**.
