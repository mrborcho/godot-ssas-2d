# Publicar SSAS-2D en GitHub — guía paso a paso

> **Estado: publicado** en <https://github.com/mrborcho/godot-ssas-2d>
> (release `v1.0.0` con ZIP y GitHub Pages activo desde `docs/`).
> Esta guía conserva los pasos usados para publicarlo, por si hay que
> republicarlo o sirve de referencia para otros proyectos.

La carpeta **`SSAS-2D-github/`** es el repositorio completo:

```text
SSAS-2D-github/
├── README.md                  Portada del repo en GitHub
├── LICENSE                    MIT (Kike Fuentes Álvarez)
├── CITATION.cff               Botón «Cite this repository» de GitHub
├── .gitignore                 Ignora .godot/, cachés del editor, etc.
├── addons/procedural_gfx/     El addon (API + 3 shaders + demo)
├── docs/
│   ├── index.html             Página GitHub Pages
│   └── assets/cover-630x500.png   Portada 630×500
└── ssas-2d-v1.0.0.zip         ZIP para la release (estructura addons/procedural_gfx/)
```

## ✅ Lo que solo puedes hacer tú (1 minuto)

El asistente trabaja en este PC, pero **no tiene acceso a tu cuenta de GitHub**.
No compartas tu contraseña ni ningún token por el chat. Haz esto tú:

1. Entra en <https://github.com> e inicia sesión (o crea tu cuenta si no tienes).
2. Crea un repositorio **vacío**:
   - Nombre: **`godot-ssas-2d`** (así enlaza la página de `docs/`)
   - Descripción: `SSAS-2D — ProceduralGfxAPI: analytic SDF anti-aliasing and real-pixel neon profiles for Godot 4`
   - **Public**
   - ❌ **No** marques *Add a README file*, *Add .gitignore* ni *Choose a license*
     (este repo ya los trae; si GitHub crea el suyo, chocarán al subir).
3. Autentica Git en este PC. La forma más cómoda es GitHub CLI
   (<https://cli.github.com>); si ya está instalado:

   ```powershell
   gh auth login
   ```

   Elige *GitHub.com → HTTPS → Login with a web browser* y aprueba en el navegador.
   (Alternativa sin CLI: GitHub Desktop con tu sesión iniciada y
   `git credential-manager` activo; la primera subida puede pedirte el navegador.)

4. Dime **«súbelo»** (y, si quieres, la URL pública del repo vacío que acabas de
   crear — la URL no es un dato secreto).

## 🚀 Lo que sube el asistente cuando hayas hecho lo anterior

Desde `SSAS-2D-github/`:

```powershell
git init -b main
git add -A
git commit -m "SSAS-2D v1.0.0: ProceduralGfxAPI para Godot 4"
git remote add origin https://github.com/TU-USUARIO/godot-ssas-2d.git
git push -u origin main
gh release create v1.0.0 ssas-2d-v1.0.0.zip --title "SSAS-2D v1.0.0" --notes "Primera release pública."
```

(`TU-USUARIO` sale de `gh api user --jq .login`; el nombre/email del commit se
toman de tu perfil público de GitHub y se configuran **solo en este repo**.)

## 📄 Activar la página (GitHub Pages)

1. En el repo (ya subido): **Settings → Pages**.
2. *Source:* **Deploy from a branch** · Rama: **`main`** · Carpeta: **`/docs`** → *Save*.
3. Tu página quedará en `https://TU-USUARIO.github.io/godot-ssas-2d/`
   (puede tardar unos minutos). Antes de publicar, sustituye `TU-USUARIO` en los
   dos enlaces de descarga/código de `docs/index.html` y haz otro `push`.

## 🖼 Capturas reales (recomendado antes de anunciar)

1. En Godot abre `addons/procedural_gfx/demo/demo.tscn` y ejecútala (F6).
2. Captura la ventana: demo general, perfil AA cambiado con **A**, y pase SSAS
   activado con **Espacio**.
3. Guárdalas en `docs/assets/` (p. ej. `demo-1.png`, `demo-2.png`, `demo-3.png`),
   enlázalas desde el README y la página, y sube el cambio con otro `commit` + `push`.

## 🧭 Después de publicar (opcional, en orden)

1. **Godot Asset Library:** con el repo en GitHub, envía el asset desde
   <https://godotengine.org/asset-library/> indicando la URL del repositorio y la
   tag `v1.0.0` — así aparecerá dentro del propio editor de Godot.
2. **README en inglés:** si quieres más descargas, añade más adelante una versión
   EN del README manteniendo esta en español.
3. **Anuncia:** foro de Godot (<https://forum.godotengine.org>), subforo
   *Archive* / comunidad, y tu propio *Pulso Neón* enlazando el addon.

> Nota: el ZIP `ssas-2d-v1.0.0.zip` lleva dentro la carpeta
> `addons/procedural_gfx/…`, así que al descomprimirlo en la raíz de un proyecto
> Godot queda instalado en su sitio.
