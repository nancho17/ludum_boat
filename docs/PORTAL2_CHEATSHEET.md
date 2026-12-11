# PORTAL 2 CHEATSHEET — qué mirar del source y cómo se traduce a Godot

Fuente: `C:\Users\herda\Desktop\portal-2` (código del engine Source, completo, sin arte).
Fecha: 2026-12-06. Este doc es el mapa para **no volver a husmear el source a ciegas**:
dice dónde está cada técnica, la fórmula/valores reales ya extraídos, y su equivalente
en Godot. Licencia: solo se copian **técnicas y rangos de valores**; el código HLSL/.cpp
de Valve se reescribe, no se pega en el repo.

Contexto de uso: `STYLEGUIDE.md` (paleta, reglas duras) y `docs/BASKET_MULTI.md`
(dirección de rendering). Prioridad del user: **ambientación con luz dinámica**;
los robots son tarea aparte (`docs/CHARACTERS.md`).

## 1. Índice del source — dónde buscar cada cosa

Base: `C:\Users\herda\Desktop\portal-2\materialsystem\stdshaders\` salvo indicación.

| Archivo | Qué es | Para qué nos sirve |
|---|---|---|
| `common_vertexlitgeneric_dx9.h` | **El modelo de luz de Source** (difuso, spec, fresnel, rim) | La fuente principal de este doc. `DiffuseTerm`, `SpecularAndRimTerms`, `Fresnel`, `Fresnel4`. |
| `vertexlitgeneric_dx9_helper.cpp` | Materiales de props/robots (defaults de params) | Valores default de `$detail`, `$selfillum`, `$envmap*`. |
| `phong_dx9_helper.cpp` + `phong_ps20b.fxc` | Phong + rim (el look de los robots) | Fórmula del rim y cómo se pliega al especular. |
| `cloak.cpp` (bloque `SHADER_PARAM`) | Declaración de params Phong/rim con defaults | Defaults exactos: exponent 5.0, rim exp 4.0, boost 1.0. |
| `lightmappedgeneric_dx9_helper.cpp` | Mundo/paneles (lightmapped) | `$detail`, `$envmap`, blend modulate: paneles "limpios con vida". |
| `decalmodulate_dx9.cpp` | Decals multiplicativos (MOD2X) | Mugre/humedad sin geometría nueva. |
| `icesurface_helper.h/.cpp`, `proto_ice_helper.cpp` | Hielo (`$ice`) | Defaults de refracción/fresnel para `OPEN ICE`. |
| `lightshafts_helper.cpp` | God rays | Referencia futura; con luz dinámica no urge. |
| `monitorscreen_dx9.cpp` | Pantallas/monitores | HUD diegético (`ARCHIVE ARENA`). |
| `eyeglint_dx9.cpp` | Glint especular del ojo | Detalle del ojo del robot (tarea de robots). |
| `engine_post_dx9.cpp` | Cadena de post (tonemap, bloom, corrección) | **No portar**: Godot ya lo tiene en `Environment`. |
| `../studiorender/r_studiolight.cpp` | Iluminación de modelos (ambient cube) | Cómo Source ilumina props con probes. |
| `../game/client/portal2/` | Efectos cliente (fizzler, paintblob, láser) | VFX puntuales si algún día hacen falta. |

## 2. El modelo de luz de Source: NO es PBR

Portal 2 no usa metallic/roughness ni GGX. Es **Half-Lambert/rampa + Phong a medida +
fresnel por rangos + probes**. Ese es exactamente el look "Portal" y funciona con luz
dinámica, sin lightmaps.

### 2.1 Difuso — half-Lambert y lightwarp (`DiffuseTerm`)

```
NDotL = dot(N, L)                        // sin saturar (-1..1)
half-Lambert: fResult = saturate(NDotL * 0.5 + 0.5)
              fResult *= fResult         // cuadrado, salvo con warp
con warp:     fOut = 2.0 * tex1D(rampa, fResult)   // rampa 1D (lightwarptexture)
```

- **Half-Lambert**: la sombra nunca queda negra dura; `dot*0.5+0.5` arrastra luz a la
  cara oculta. La versión cuadrada (`f *= f`) concentra la luz hacia el terminador.
- **Lightwarp**: una textura rampa 1D tinta el término escalar del difuso. Ahí vive el
  "control artístico" (tinte de sombra, terminador duro/blando) sin romper la luz
  dinámica. En los materiales va como `$lightwarptexture`.

### 2.2 Especular — Phong a medida (`SpecularAndRimTerms`)

```
VReflect   = reflect(-V, N)
LdotR      = saturate(dot(VReflect, L))
spec       = pow(LdotR, phongexponent)
si hay warp: spec *= tex2D(specwarp, float2(spec, fresnel)).rgb
spec      *= saturate(dot(N, L))         // se enmascara con N·L
spec      *= color                       // color de la luz
```

- Es Phong clásico (R·L), **no** Blinn-Phong ni GGX.
- El **specular warp 2D** curva el especular según (brillo, fresnel): permite iridiscencia
  o "quemado" del highlight sin tocar la fórmula.

### 2.3 Fresnel — tres variantes (`common_vertexlitgeneric_dx9.h`)

```
Fresnel  = (1 - saturate(dot(N, V))) ^ 2      // tradicional
Fresnel4 = (1 - saturate(dot(N, V))) ^ 4      // bordes sutiles (rim de robots)
por rangos: lerp(low, mid, 2f) si f<=0.5      // $phongfresnelranges [0 0.5 1]
            lerp(mid, high, 2f-1) si f>0.5
```

El fresnel por rangos es el truco de que los materiales de Portal "respondan" a la luz
sin ser espejos: se remapea el fresnel a un rango útil (p. ej. restringirlo a 0.2–0.6).

### 2.4 Rim light (`phong_ps20b.fxc`)

```
rim  = pow(LdotR, rimlightexponent) * saturate(dot(N, L)) * lightcolor
...
spec = max(spec, rim)                       // se pliega al especular, no se suma crudo
spec += fresnel4(N,V) * rimmask * rimboost * ambient * saturate(dot(N, (0,0,1)))
```

- El rim **no agrega luz dos veces**: se funde con el especular vía `max()`.
- La segunda línea es un "rim de ambiente": el borde se enciende contra el ambient cube,
  orientado por la normal vertical (`dot(N, (0,0,1))`).
- Requiere `$phong 1` y `$rimlight 1` (y el convar `r_rimlight`).

### 2.5 Ambiente — ambient cube y cubemap probes

- **Ambient cube** (`r_studiolight.cpp`, `R_LightAmbient_4D/3D`): el ambiente es un cubo
  de 6 colores direccionales (arriba/abajo/x±/y±), no una luz hemisférica plana. Da
  gradiente de ambiente creíble en props.
- **`env_cubemap`**: probes de cubemap colocados a mano en el nivel (`$envmap` +
  `$envmapmask`, `$envmaptint`, `$envmapfresnel`). El abuelo de nuestro
  `ReflectionProbe`. El "peso material" de Portal sale de acá + phong, no de PBR.
- El mundo (paneles) es **lightmapped** (`LightmappedGeneric`); los props se iluminan
  en runtime (luz dinámica + ambient cube + probes). O sea: dynamic light ya era el
  camino de Source para todo lo que no es geometría estática.

## 3. Defaults reales de parámetros (para calibrar a ojo)

| Parámetro | Default | Dónde |
|---|---|---|
| `$phongexponent` | 5.0 | `cloak.cpp` |
| `$phongfresnelranges` | `[0 0.5 1]` | `cloak.cpp` |
| `$phongboost` | 1.0 | `cloak.cpp` |
| `$phongalbedotint` | 1 (el spec tiñe por albedo) | `cloak.cpp` |
| `$rimlight` | 0 (off; hay que pedirlo) | `cloak.cpp` |
| `$rimlightexponent` | 4.0 | `cloak.cpp` |
| `$rimlightboost` | 1.0 | `cloak.cpp` |
| `$detailscale` | 4.0 | `vertexlitgeneric_dx9_helper.cpp` |
| `$detailtextureblendfactor` | 1.0 | idem |
| `$envmapfresnel` | 0.0 | `phong_dx9_helper.cpp` |
| `$envmapfresnelminmaxexp` | `(0, 1, 2)` | `vertexlitgeneric_dx9_helper.cpp` |
| `$envmapcontrast` / `$envmapsaturation` | 0.0 / 1.0 | idem |
| `$selfillumfresnelminmaxexp` | `(0, 1, 1)` | `phong_dx9_helper.cpp` |
| Hielo: `$interiorrefractstrength` | 0.015 | `icesurface_helper.h` |
| Hielo: `$interiorrefractblur` | 0.2 | idem |
| Hielo: `$fresnelparams` | `(0, 0.5, 2)` | idem |
| Hielo: `$rimlightexp` / `$rimlightscale` | 10.0 / 1.0 | idem |

## 4. Técnicas de ambiente puntuales

- **Mugre sin geometría (`decalmodulate_dx9.cpp`)**: Source oscurece esquinas, bordes de
  panel y humedad con **decals multiplicativos (MOD2X)**: el decal no pinta color, solo
  oscurece/aclara lo que hay abajo. Es la forma más barata de sacarle lo "recién hecho"
  a la cancha sin texturas nuevas (encaja con "arquitectura sin albedo textures":
  la mugre es una máscara, no una tinta).
- **Hielo (`icesurface`/`proto_ice`)**: fresnel warp + refracción interior con blur +
  `fresnel_bump_strength`. Valores en §3; va para el backlog `OPEN ICE` sobre
  `play_scenarios/ice_baby_03/icetest/DepthIce_v2.gdshader`.
- **Pantallas (`monitorscreen_dx9.cpp`)**: tinte + scroll para monitores diegéticos.
  Útil para el HUD en el mundo de `ARCHIVE ARENA`.
- **Eye glint (`eyeglint_dx9.cpp`)**: glint especular barato sobre el ojo (sprite
  billboard de highlight). Para cuando toque `CHARACTERS.md`.

## 5. Traducción a Godot

| Técnica Source | En Godot | Notas |
|---|---|---|
| Half-Lambert | `render_mode diffuse_lambert_wrap` | Wrap ≈ half-Lambert; el cuadrado del terminador se puede simular en `LIGHT` si hiciera falta. |
| Lightwarp (rampa 1D) | Rampa procedural en shader o `diffuse_toon` + curva | Solo si el wrap nativo se queda corto. La rampa es un gradiente 1D, no una textura de albedo. |
| Phong spec + warp | `specular_schlick_ggx` + `ROUGHNESS` modulado, o Phong propio en `SPECULAR_*` | No portar la fórmula cruda: el PBR de Godot ya hace el trabajo pesado. |
| Fresnel por rangos | `RIM` + `RIM_TINT` (built-ins) o `pow(1-dot(N,V), k)` en `fragment()` | `Fresnel4` = `pow(1-N·V, 4)`. |
| Rim plegado al spec | `RIM` con `RIM_TINT` del color de acento | Energía moderada (STYLEGUIDE: 1.2–2.5). |
| Ambient cube | `WorldEnvironment` ambient + `ReflectionProbe` | Godot no tiene ambient cube; el probe + luz direccional cubre el 90%. |
| `env_cubemap` probes | `ReflectionProbe` (update `Once`) | Ya previsto en `BASKET_MULTI.md`. |
| Decals MOD2X (mugre) | `Decal` + shader `blend_mode_mul` (o `mix` con albedo oscuro) | Cero geometría; respeta "sin albedo textures" si la máscara es procedural. |
| LightmappedGeneric | `LightmapGI` | Candidato cuando el blockout esté estable. |
| God rays | `VolumetricFog` / shader de haces | **Pendiente**: el user prefiere dynamic light primero. |
| `engine_post` | `Environment` (tonemap Filmic, glow, corrección) | No portar nada. |

### Qué NO llevar

- HLSL `.fxc` / `.cpp` del source: API propietaria, no compila en Godot. Se reimplementa.
- `engine_post`, imposter (`windowimposter`/`worldimposter`), `eye_refract`, `paintblob`
  (salvo necesidad concreta), y todo lo de PS3/X360.
- Licencia: el source es de Valve (licencia SDK). Técnicas y valores: sí.
  Código pegado en el repo: **no**.

## 6. Dónde quedó lo implementado en el repo

- `general/env/portal_surface.gdshader` — "superficie Source": wrap diffuse + fresnel
  por rangos + variación detail en albedo/roughness + rim. Primer vistazo del
  lenguaje de materiales traducido.
- Aplicado en `play_scenarios/court_proto_01/court_proto_01.tscn` y `play_scenarios/edif_old_02/edif_old_02.tscn` SOLO a `Panel` (tablero
  blanco) y `Ring` (aro metálico), que estaban sin material.
- Verificación visual sin tocar el juego: `general/env/lookdev_surface.tscn` +
  `general/env/lookdev_capture.gd` (corre `godot --path . -s res://general/env/
  lookdev_capture.gd`) → `general/env/lookdev_surface.png`.
- Backlog anotado en `NEXT_TASKS.md`: grime con decals multiplicativos, rim+ojo del
  robot, hielo (`OPEN ICE`), god rays.
