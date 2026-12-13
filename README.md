# SSAS-2D — ProceduralGfxAPI para Godot 4

![Godot 4](https://img.shields.io/badge/Godot-4.x-478CBF)
![Version](https://img.shields.io/badge/version-1.0.0-00cfff)
![License: MIT](https://img.shields.io/badge/license-MIT-green)
![GDScript](https://img.shields.io/badge/GDScript-API-478CBF)

> **Analytic SDF anti-aliasing and real-pixel neon profiles for Godot 4 2D games.**

[English version](README.en.md)

**SSAS-2D** es la técnica de este paquete: suavizado analítico SDF en 2D
(cobertura por píxel con `fwidth()`) y contorno/halo neón calculado en
**píxeles reales** (`size_px`), independiente de la relación de aspecto,
con perfiles de calidad listos para aplicar desde GDScript.

> 📄 **Página del proyecto:** <https://mrborcho.github.io/godot-ssas-2d/>

## English summary

SSAS-2D (ProceduralGfxAPI) is a small Godot 4 addon that adds analytic SDF
anti-aliasing and neon glow profiles, computed in real pixels, for 2D games
and interfaces. It provides a GDScript API, three `canvas_item` shaders
(rounded SDF rectangles, aspect-independent neon outlines, and an adaptive
fullscreen smoothing/sharpening pass), ready-made quality and neon presets,
and a demo scene. Copy `addons/procedural_gfx/` into your project's `addons/`
folder and use `ProceduralGfxAPI` from GDScript; no editor plugin activation
is required. It is used in production in the game *Pulso Neón* for the board
frame, the menu focus glow, and adaptive quality scaling. Tested on Godot 4.7
(Compatibility renderer). A full English version of this README is available
in [`README.en.md`](README.en.md).

Autor: **Kike Fuentes Álvarez** · Licencia: **MIT** (ver [`LICENSE`](LICENSE)) ·
Probado en **Godot 4.7** (Compatibility/OpenGL ES 3.0) · Versión **1.0.0**

## Contenido

- [`addons/procedural_gfx/procedural_gfx_api.gd`](addons/procedural_gfx/procedural_gfx_api.gd)
  — API estática (`class_name ProceduralGfxAPI`) con perfiles generales
  (`Profile`) y perfiles neón (`NeonProfile`).
- `shaders/procedural_aa.gdshader` — rectángulo redondeado SDF (relleno + borde)
  con antialiasing analítico.
- `shaders/neon_sdf_aspect.gdshader` — contorno y halo neón en píxeles reales.
- `shaders/ssas_2d.gdshader` — pase de suavizado por luminancia y realce
  adaptativo en espacio de pantalla.
- `demo/` — escena de demostración con selector de perfiles.

## Instalación

1. Copia la carpeta `addons/procedural_gfx/` en la carpeta `addons/` de tu
   proyecto Godot 4 (o descomprime el ZIP de la release `v1.0.0` — pestaña
   *Releases* del repositorio — en la raíz del proyecto).
2. Usa `ProceduralGfxAPI` directamente desde GDScript. **No requiere activar
   ningún plugin de editor**: es una librería de API + shaders, no un
   `EditorPlugin`.

## Ejemplo mínimo

```gdscript
var mat := ProceduralGfxAPI.create_neon_material(
    ProceduralGfxAPI.NeonProfile.LASER_CRISP, Vector2(256, 256))
ProceduralGfxAPI.set_neon_colors(mat, Color.html("#00cfff"), Color.html("#bdf3ff"))
mi_rect.material = mat

ProceduralGfxAPI.apply_profile_to_viewport(get_viewport(), ProceduralGfxAPI.Profile.CRISP)
```

## Perfiles

### Suavizado (`Profile`)

| `Profile` | `aa_softness` | `softness` (SSAS) | `sharpen` (SSAS) | MSAA viewport |
|---|---|---|---|---|
| `CRISP` | 0,75 | 0,25 | 0,35 | 2X |
| `BALANCED` | 1,0 | 0,55 | 0,25 | 4X |
| `SMOOTH_ART` | 1,45 | 0,85 | 0,10 | 4X |
| `PERFORMANCE` | 0,65 | 0,0 | 0,0 | Desactivado |

### Neón (`NeonProfile`)

| `NeonProfile` | Trazo | Halo | Intensidad |
|---|---|---|---|
| `LASER_CRISP` | 2,5 px | 18 px | 1,05 |
| `ARCADE_GLOW` | 3,0 px | 28 px | 1,35 |
| `CYBER_HAZE` | 3,5 px | 45 px | 1,7 |

> **Avisos de rendimiento:** el pase SSAS (`ssas_2d`) cubre toda la pantalla
> (5 lecturas por píxel): evítalo o desactívalo en TV/móvil débil, y en el
> perfil `PERFORMANCE` no apliques el material SSAS. `CYBER_HAZE` brilla
> mucho en elementos pequeños; resérvalo para fondos y marcos grandes.
> En móvil/TV, `CRISP` + `LASER_CRISP` es el mejor equilibrio nitidez/coste.

## Demo

Abre `addons/procedural_gfx/demo/demo.tscn` y ejecútala:

- **A** — cambia el perfil del ejemplo de suavizado analítico.
- **Espacio** — activa/desactiva el pase SSAS a pantalla completa.

## Capturas: con y sin SSAS-2D en Pulso Neón

Capturas a 1280×720 del juego **Pulso Neón** con la misma semilla, el mismo
tablero y el mismo instante (simulación congelada). La única diferencia es
SSAS-2D activado (Q0) frente a desactivado (sin halos, sin pase SSAS y sin MSAA):

<p align="center">
  <img src="docs/assets/demo-ssas-antes-despues.gif" width="640" alt="Demo animada: la misma partida de Pulso Neón alternando con y sin SSAS-2D">
</p>

<p align="center">
  <img src="docs/assets/screenshots/pulso-neon-gameplay-ssas-on.png" width="49%" alt="Pulso Neón en partida con SSAS-2D: halo neón en el marco del tablero">
  <img src="docs/assets/screenshots/pulso-neon-gameplay-ssas-off.png" width="49%" alt="Pulso Neón en partida sin SSAS-2D: marco fino sin halo">
</p>

- **Con el sistema:** línea y halo neón SDF (`LASER_CRISP`) sobre el marco del
  tablero, pase SSAS a pantalla completa en partida (Q0/Q1) y MSAA 2X
  (`CRISP`). En los menús, el mismo neón dibuja el halo del botón enfocado.
- **Sin el sistema:** solo el marco fino y la sombra de foco propios del juego;
  sin pase SSAS ni MSAA.
- **Igual en ambas:** lógica, HUD y fichas (texturas SDF horneadas al arrancar).

Y en movimiento (grabación real en Godot 4.7: el halo sigue al botón enfocado
en el menú y rodea el tablero en partida mientras avanza la onda):

<p align="center">
  <img src="docs/assets/demo-ssas-en-movimiento.gif" width="640" alt="Demo animada de Pulso Neón en movimiento: halo del menú y de la partida">
</p>

Detalle ampliado y explicación completa en la
[página del proyecto](https://mrborcho.github.io/godot-ssas-2d/#capturas).

## En Pulso Neón

SSAS-2D se usa en el juego *Pulso Neón*, creado por Kike Fuentes Álvarez:

- El shader neón (perfil *Laser Crisp*) dibuja el marco luminoso del tablero
  durante la partida y el halo tras el botón enfocado en los menús.
- El pase SSAS 2D (perfil *Crisp*) se activa en partida solo en calidad
  Q0/Q1; en Q2/Q3 se usa el perfil *Performance* (sin MSAA).
- Los perfiles gobiernan el MSAA según la calidad adaptativa del juego.
- Las fichas del tablero usan la misma matemática SDF «horneada» en texturas
  generadas al arrancar (sin coste de shader por frame).

## Relación con DynRes2D

SSAS-2D trabaja en el **contenido** (AA SDF, neón en píxeles reales y política
de MSAA por perfil). Su complemento es
[DynRes2D](https://github.com/mrborcho/dynres2d), también creado por Kike Fuentes Álvarez, que trabaja
en el **frame**: resolución dinámica y escalado espacial tipo FSR al mostrarlo.
No hay dependencia de código entre ambos; las reglas para combinarlos sin
conflictos son: un solo dueño de la escala y del MSAA, un solo pase final de
realce (primero reconstruir, después —si hay presupuesto— un único pase
ligero), y los tamaños `size_px` del neón calculados con la resolución
interna si el mundo vive en un `SubViewport` escalado. Detalle completo y
límites comunes (Compatibility/OpenGL3 sin MSAA 2D, sin reconstrucción
temporal en ninguno de los dos) en el README de DynRes2D, sección
«Relación con SSAS-2D».

## Estructura del repositorio

```text
addons/procedural_gfx/   El addon: API, shaders, demo, LICENSE y plugin.cfg
docs/                    Página GitHub Pages (index.html + assets)
icon.png                 Icono del addon (Asset Library)
.gitattributes           El ZIP de la Asset Library solo incluye addons/
CITATION.cff             Metadatos para citar el software desde GitHub
README.en.md             Versión completa en inglés de este README
```

## Licencia

MIT — úsalo, modifícalo y distribúyelo, conservando el aviso de copyright y
licencia. Copyright © 2026 Kike Fuentes Álvarez. Ver [`LICENSE`](LICENSE).

## Créditos

Creado por **Kike Fuentes Álvarez**.
