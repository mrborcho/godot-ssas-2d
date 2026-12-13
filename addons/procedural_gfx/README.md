# SSAS-2D — ProceduralGfxAPI (v1.0.0)

**SSAS-2D** es la técnica de este paquete: suavizado analítico SDF en 2D
(cobertura por píxel con `fwidth()`) y contorno/halo neón calculado en
**píxeles reales** (`size_px`), independiente de la relación de aspecto,
con perfiles de calidad listos para aplicar.

Autor: **Kike Fuentes Álvarez** · Licencia: **MIT** (ver `LICENSE`) ·
Probado en **Godot 4.7** (Compatibility/OpenGL ES 3.0).

## Contenido

- `procedural_gfx_api.gd` — API estática (`class_name ProceduralGfxAPI`) con
  perfiles generales (`Profile`) y perfiles neón (`NeonProfile`).
- `shaders/procedural_aa.gdshader` — rectángulo redondeado SDF (relleno +
  borde) con antialiasing analítico.
- `shaders/neon_sdf_aspect.gdshader` — contorno y halo neón en píxeles reales.
- `shaders/ssas_2d.gdshader` — pase de suavizado por luminancia y realce
  adaptativo en espacio de pantalla.
- `demo/` — escena de demostración con selector de perfiles.

## Instalación

1. Copia la carpeta `addons/procedural_gfx/` en la carpeta `addons/` de tu
   proyecto Godot 4.
2. Usa `ProceduralGfxAPI` directamente desde GDScript (no requiere activar
   ningún plugin de editor).

## Perfiles

| `Profile` | `aa_softness` | `softness` (SSAS) | `sharpen` (SSAS) | MSAA viewport |
|---|---|---|---|---|
| `CRISP` | 0,75 | 0,25 | 0,35 | 2X |
| `BALANCED` | 1,0 | 0,55 | 0,25 | 4X |
| `SMOOTH_ART` | 1,45 | 0,85 | 0,10 | 4X |
| `PERFORMANCE` | 0,65 | 0,0 | 0,0 | Desactivado |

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

Abre `demo/demo.tscn` y ejecútala:

- **A** — cambia el perfil del ejemplo de suavizado analítico.
- **Espacio** — activa/desactiva el pase SSAS a pantalla completa.

## Ejemplo mínimo

```gdscript
var mat := ProceduralGfxAPI.create_neon_material(
    ProceduralGfxAPI.NeonProfile.LASER_CRISP, Vector2(256, 256))
ProceduralGfxAPI.set_neon_colors(mat, Color.html("#00cfff"), Color.html("#bdf3ff"))
mi_rect.material = mat

ProceduralGfxAPI.apply_profile_to_viewport(get_viewport(), ProceduralGfxAPI.Profile.CRISP)
```

## En Pulso Neón

- El shader neón (perfil *Laser Crisp*) dibuja el marco luminoso del tablero
  durante la partida y el halo tras el botón enfocado en los menús.
- El pase SSAS 2D (perfil *Crisp*) se activa en partida solo en calidad
  Q0/Q1; en Q2/Q3 se usa el perfil *Performance* (sin MSAA).
- Los perfiles gobiernan el MSAA según la calidad adaptativa del juego.
- Las fichas del tablero usan la misma matemática SDF horneada en texturas
  generadas al arrancar (sin coste de shader por frame).
- Los créditos del juego atribuyen SSAS-2D a Kike Fuentes Álvarez en GRÁFICOS.
