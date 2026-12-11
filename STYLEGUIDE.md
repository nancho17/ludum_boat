# STYLEGUIDE — Paleta, Environment y Techo de Tech Art (Portal 2 / vectorheart)

Decidido 2026-11-03 · Actualizado 2026-12-09. Aplica a Basket Multi (AGDG MVP).
La premisa narrativa y la visión general viven en `docs/BASKET_MULTI.md`; la traducción
técnica del código fuente de Portal 2 (`Desktop\portal-2`) vive en `docs/PORTAL2_CHEATSHEET.md`.

Este documento define **"hay que llegar a esto (y frenar acá)"**: la paleta, el
environment, los shaders de superficie y el techo de tech art para no irnos por las ramas.

Referencias: **Portal 2** (respuesta material, luz y ruina arquitectónica),
**Marathon / vectorheart** (líneas, señalética y UI vía **CICADAMATA** y **Antireal**),
y **Mirror's Edge** (masas blancas, sol duro y contraste). Personajes: robots hard-surface.

---

## 1. Escenarios y orden (`play_scenarios/`)

Cada escenario tiene un rol claro para no mezclar prototipado mecánico con lookdev:

| Orden | Carpeta / Escena | Rol | Shaders / Arte |
|---|---|---|---|
| **01** | `play_scenarios/court_proto_01/court_proto_01.tscn` | **Prototipo mecánico** (física, tiros, IA, tests) | `play_scenarios/grid_protos.gdshader` es **exclusivo de prototipos**. No se hace lookdev acá. |
| **02** | `play_scenarios/edif_old_02/edif_old_02.tscn` | **Tinglado / edificio destruido** (target principal de lookdev estilo Portal 2) | `portal_surface.gdshader` + variantes de superficie. Las plantitas son **placeholders** (mesh de prototipo + tag/label `"plantita"`). |
| **03** | `play_scenarios/ice_baby_03/ice_03.tscn` | **Exterior congelado** | `DepthIce_v2.gdshader` (hielo) + `plastic.gdshader` (lonas al viento). |

---

## 2. Techo de Tech Art ("hay que llegar a esto y frenar acá")

El objetivo de calidad visual es **Portal 2 (Source Engine)**, no Unreal 5 / Lumen ni
`SDFGI` pesado. Como documenta `docs/PORTAL2_CHEATSHEET.md`, el peso visual de Portal 2
no sale de ray tracing ni de GI dinámica costosa, sino de 4 piezas controladas:

1. **Shaders de superficie estilo Source (`general/env/`):**
   - `portal_surface.gdshader` ya traduce el modelo real de Source: **Half-Lambert**
     (`diffuse_lambert_wrap`), **Fresnel por rangos** (`$phongfresnelranges`), variación
     procedural **`$detail`** en albedo/roughness y **rim** plegado a la iluminación.
   - Si hace falta un material nuevo (panel modular con junta, metal oxidado, etc.), se
     hace un shader de superficie específico en `general/env/`; **`grid_protos.gdshader`
     se deja intacto para prototipos**.
   - **Prohibido irse por las ramas con vegetación:** en `edif_old_02` las plantitas se
     resuelven con un mesh placeholder y el tag/label `"plantita"`.
2. **Iluminación directa + 1 `ReflectionProbe` (`env_cubemap`):**
   - 1 `DirectionalLight3D` fuerte con sombra dura + ambiente bajo (`0.25`).
   - 1 `ReflectionProbe` (`Update: Once`, *Box Projection*) por cancha cerrada/semi-abierta:
     es el equivalente exacto al `env_cubemap` de Source y le da peso a los metales y
     paneles con costo casi cero en GPU.
   - **Cero `SDFGI`** en canchas tipo `edif_old_02`.
3. **Desgaste barato (`Decal` multiplicativo MOD2X):**
   - Para sacar el aspecto "recién spawneado" en esquinas y roturas de `edif_old_02`, se
     usan decals multiplicativos que oscurecen lo que hay debajo sin sumar texturas de
     albedo por pared.
4. **Post-proceso acotado (`WorldEnvironment`):**
   - Tonemapper `Filmic`, glow contenido (`0.6` / bloom `0.2`) y fog de profundidad suave.
   - No activar `SDFGI + SSR + SSIL + VolumetricFog` en lote.

---

## 3. Reglas duras

1. **7 colores para arquitectura y sistema gráfico.** Cualquier excepción de material
   especial (por ejemplo, hielo texturizado en `ice_baby_03` o el placeholder `"plantita"`
   en `edif_old_02`) se define por mapa, no como una tinta nueva del lenguaje general.
2. **Arquitectura sin albedo textures.** Todo plano o con shader procedural; materiales
   especiales pueden usar PBR texturizado como excepción explícita y evaluada.
3. **70% claro / 25% oscuro / 5% naranja.** Si el naranja pasa del 5%, deja de ser Portal.
4. **Nada de emisivos fuertes.** Energía `1.2–2.5`. Valores como `16` son neón, no Portal.
5. **Sombras oscuras y duras.** La luz fuerte con sombra marcada es lo que hace que se lea Portal 2.
6. **Geometría y post-proceso con propósito.** La arquitectura visual sí puede crecer o
   romperse; cada efecto nativo se evalúa individualmente, sin activar todo en lote.

---

## 4. Paleta

| Rol | Hex | Godot |
|---|---|---|
| Blanco panel | `#E9E6DF` | `Color(0.9137, 0.9020, 0.8745, 1)` |
| Blanco sucio | `#C9C6BE` | `Color(0.7882, 0.7765, 0.7451, 1)` |
| Gris metal | `#8B8D8F` | `Color(0.5451, 0.5529, 0.5608, 1)` |
| Gris oscuro | `#54585C` | `Color(0.3294, 0.3451, 0.3608, 1)` |
| Sombra / Cavidad | `#23262A` | `Color(0.1373, 0.1490, 0.1647, 1)` |
| Negro | `#0E1013` | `Color(0.0549, 0.0627, 0.0745, 1)` |
| Naranja (activo) | `#E8730C` | `Color(0.9098, 0.4510, 0.0471, 1)` |

Texto GUI: `#F2F0EB` = `Color(0.9490, 0.9412, 0.9216, 1)`.
Placeholder `"plantita"` (`edif_old_02`): `Color(0.28, 0.46, 0.24, 1)` + tag `"plantita"`.

---

## 5. Materiales y Shaders de Superficie

### Presets base (`portal_surface.gdshader` / `StandardMaterial3D`)

| Preset | albedo / panel_color | metallic | roughness | notas |
|---|---|---|---|---|
| Panel blanco | `#E9E6DF` / `#C9C6BE` | 0.0 | 0.60–0.70 | `portal_surface.gdshader`, `detail_scale = 4.0` |
| Metal estructural | `#8B8D8F` | 0.6 | 0.50–0.60 | `portal_surface.gdshader`, opaco con respuesta fresnel |
| Cavidad / rotura | `#23262A` | 0.0 | 0.85–0.95 | fondo oscuro detrás de paneles faltantes |
| Emisivo naranja | `#E8730C` | 0.0 | 0.40 | `emission` `#E8730C`, energy **2.0** |
| Lona / plástico | `#E9E6DF` | 0.0 | 0.28–0.60 | `general/env/plastic.gdshader` (viento + backlight) |

**Cómo se rompe el tinglado en `edif_old_02`:** separar daño macro y detalle. El daño macro
se modela con módulos/chapas faltantes, aberturas de techo y estructura oscura (`#23262A` /
`#54585C`) expuesta; eso define la silueta y por dónde entra el sol. Donde cae la luz
exterior se ubican los placeholders con tag `"plantita"`. El naranja se reserva al aro,
la pelota y señales activas, nunca a todas las grietas.

---

## 6. Luz y Environment objetivo (`general/env/court_enviroment.tres`)

Valores objetivo para el look Portal 2 en `edif_old_02`:

- `ambient_light_energy`: **0.25**
- `ambient_light_color`: `#8B8D8F`
- `tonemap_mode`: Filmic · `tonemap_white`: **2.0**
- `glow_intensity`: **0.6** · `glow_bloom`: **0.2**
- Fog de profundidad: color `#23262A`, densidad `0.01`
- `auto_exposure_enabled = false` (con paneles blancos la auto-exposición quema todo).
- 1 `DirectionalLight3D`, energía **1.2**, rotación orientativa `(-45, -135, 0)` coordinada
  con los huecos del techo de `edif_old_02`, sombras activas.
- 1 `ReflectionProbe` cubriendo el volumen interior de la cancha (`Update: Once`).

---

## 7. Aro (elemento signature)

- Aro: torus `#8B8D8F` metálico con `portal_surface.gdshader` (`metallic 0.6` / `roughness 0.5–0.6`).
- **Borde interior / detalle del aro: emisivo naranja `#E8730C`, energy 2.0.** Es el único
  objeto emisivo fuerte de la escena ("acá todavía se juega").
- Tablero (`Panel`): blanco `#E9E6DF` con `portal_surface.gdshader` y marco gris oscuro.

---

## 8. GUI y Robots

### GUI
- Panel: `#23262A` a alpha 0.85, borde 2 px `#54585C`, corner radius 2.
- Texto: `#F2F0EB`, 20–24 px.
- Naranja **solo** en: últimos 10 s del timer, streak activo, hover de botón.
- Se retoca `general/base_theme.tres` (ya tiene la base gris). No se rehace.

### Robots
- **MVP: placeholder** (cápsula + caja). El arte de personajes está diferido a post-jam:
  ver `docs/CHARACTERS.md`.
- Mismo mesh para jugador y bot. Jugador blanco `#E9E6DF`, bot gris oscuro `#54585C`.

---

## 9. Definition of Done visual para `edif_old_02` (cuándo frenar)

`edif_old_02` se da por terminado en tech art cuando cumple estos 6 puntos desde sus cámaras fijas:

1. Environment calibrado (ambient `0.25`, glow `0.6`/`0.2`, Filmic, sin auto-exposición).
2. Cáscara de tinglado roto: paneles claros (`#E9E6DF`) + estructura oscura (`#23262A`/`#54585C`) usando shaders de superficie (`portal_surface.gdshader` y variantes), sin `grid_protos`.
3. Hueco en el techo coordinado con la `DirectionalLight3D` (`energy 1.2`) proyectando sombra dura en la cancha.
4. Placeholders con mesh de prototipo y tag `"plantita"` ubicados en las entradas de luz.
5. Aro con signature naranja (`#E8730C`, energy `2.0`) + `ReflectionProbe` (`Once`) colocado.
6. Pelota, aro y actores 100% legibles y tubería de tests en verde.

## Qué NO hacer

- No tocar `court_proto_01` ni `grid_protos.gdshader` para hacer lookdev; son de prototipo.
- No modelar ni escribir shaders complejos de vegetación para `"plantita"` en esta etapa.
- No activar `SDFGI`, outlines, toon shading global ni post-procesos en lote.
- No tocar `addons/` ni romper los `NodePath` de `court.gd` durante el armado visual.
