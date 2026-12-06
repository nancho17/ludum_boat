# STYLEGUIDE — Portal 2 / vectorheart

Decidido 2026-11-03. Aplica a Basket Multi (AGDG MVP).
Ampliado 2026-11-30: la premisa, los escenarios y la dirección de rendering viven en
`docs/BASKET_MULTI.md`. Esta guía conserva los valores concretos; el documento central
explica el alcance nuevo y las decisiones todavía abiertas.

Referencias: **Portal 2** (materiales y luz), **Marathon / vectorheart** (líneas y UI,
vía **CICADAMATA** y **Antireal**), y **Mirror's Edge** (arquitectura, luz y contraste).
Personajes: robots hard-surface.

## Reglas duras

1. **7 colores para arquitectura y sistema gráfico.** Cualquier excepción de material
   especial (por ejemplo, hielo texturizado) se define por mapa, no como una tinta nueva
   del lenguaje visual.
2. **Arquitectura sin albedo textures.** Todo plano o con shader procedural; materiales
   especiales pueden usar PBR texturizado como excepción explícita y evaluada.
3. **70% claro / 25% oscuro / 5% naranja.** Si el naranja pasa del 5%, deja de ser Portal.
4. **Nada de emisivos fuertes.** Energía 1.2–2.5. Hoy la escena tiene 16 y 11.73: eso es neón, no Portal.
5. **Sombras oscuras y duras.** La luz fuerte con sombra marcada es lo que hace que se lea Portal 2.
6. **Geometría y post-proceso con propósito.** La arquitectura visual sí puede crecer o
   romperse; cada efecto nativo se evalúa individualmente, sin activar todo en lote.

## Paleta

| Rol | Hex | Godot |
|---|---|---|
| Blanco panel | `#E9E6DF` | `Color(0.9137, 0.9020, 0.8745, 1)` |
| Blanco sucio | `#C9C6BE` | `Color(0.7882, 0.7765, 0.7451, 1)` |
| Gris metal | `#8B8D8F` | `Color(0.5451, 0.5529, 0.5608, 1)` |
| Gris oscuro | `#54585C` | `Color(0.3294, 0.3451, 0.3608, 1)` |
| Sombra | `#23262A` | `Color(0.1373, 0.1490, 0.1647, 1)` |
| Negro | `#0E1013` | `Color(0.0549, 0.0627, 0.0745, 1)` |
| Naranja | `#E8730C` | `Color(0.9098, 0.4510, 0.0471, 1)` |

Texto GUI: `#F2F0EB` = `Color(0.9490, 0.9412, 0.9216, 1)`.

## Materiales (`StandardMaterial3D`)

| Preset | albedo | metallic | roughness | notas |
|---|---|---|---|---|
| Panel blanco | `#E9E6DF` | 0.0 | 0.65 | `specular` 0.35 |
| Metal estructural | `#8B8D8F` | 0.6 | 0.55 | opaco, no espejo |
| Cavidad / rotura | `#23262A` | 0.0 | 0.90 | sin specular |
| Emisivo naranja | `#E8730C` | 0.0 | 0.40 | `emission` `#E8730C`, energy **2.0** |

## Luz y environment (`general/env/court_enviroment.tres`)

- `ambient_light_energy`: **0.92 → 0.25**
- `ambient_light_color`: `#8B8D8F`
- `tonemap_mode`: Filmic · `tonemap_white`: 2.0
- `glow_intensity` 1.35 → **0.6** · `glow_bloom` 0.53 → **0.2**
- Fog de profundidad: color `#23262A`, densidad 0.01

En `court_01.tscn`:
- `CameraAttributesPractical`: **`auto_exposure_enabled = false`** (línea 89). Con paredes blancas quema todo.
- 1 `DirectionalLight3D`, energía 1.2, rotación `(-45, -135, 0)`, sombras activas.
- Bajar los emisivos de las líneas 26 y 81 de `16.0` a `2.0`.

## Paredes: paneles + vectorheart

Ya existe el shader: `play_scenarios/grid_protos.gdshader` (solo escribe `ALBEDO`).

**Pared sana** — paneles blancos con juntas:

```
subdivisions = 8        # 8 paneles por lado
grid_width   = 0.03     # ancho de la junta
background_color      = #E9E6DF
background_color_two  = #E1DDD4   # variación sutil para que no sea plano
grid_color            = #8B8D8F   # juntas
inside_color          = #C9C6BE
dashed_count_x/y      = 1.0        # sin punteado
```

**Pared rota** — misma malla, junta naranja sobre fondo oscuro:

```
subdivisions = 8
grid_width   = 0.012
background_color = #23262A
grid_color       = #E8730C
```

Si querés que el borde brille, agregá al final de `fragment()`:

```glsl
EMISSION = grid * 2.0;
```

**Cómo se rompe la pared**: separar daño macro y detalle. El daño macro sí se modela
con módulos faltantes, aberturas y estructura expuesta; determina la silueta y la entrada
de luz. Para una rotura local alcanza con un panel blanco + detrás un plano oscuro, al
panel le faltan caras (o se usa un `CSGCombiner3D` con una resta). El naranja se reserva
a información o energía funcional, no a todas las grietas.

## Aro (elemento signature)

- Aro: torus `#8B8D8F` metálico, `metallic 0.6` / `roughness 0.55`.
- Red: plano blanco con el shader de paneles, `subdivisions` 12.
- **Borde interior del aro: emisivo naranja `#E8730C`, energy 2.0.** Es el único
  objeto emisivo fuerte de la escena. Ese es el signature.
- Tablero: blanco `#E9E6DF` con marco gris oscuro.

## GUI

- Panel: `#23262A` a alpha 0.85, borde 2 px `#54585C`, corner radius 2.
- Texto: `#F2F0EB`, 20–24 px.
- Naranja **solo** en: últimos 10 s del timer, streak activo, hover de botón.
- Se retoca `general/base_theme.tres` (ya tiene la base gris). No se rehace.

## Robots

- **MVP: placeholder** (cápsula + caja). El arte de personajes está diferido a post-jam:
  ver `docs/CHARACTERS.md`.
- Mismo mesh para jugador y bot. Jugador blanco `#E9E6DF`, bot gris oscuro `#54585C`.
- Hard-surface: sin curvas blandas, sin caras orgánicas.
- Post-jam: 4 personajes con rig compartido y silueta propia. P-Body y Atlas son
  referencia de principios, no de geometría.

## Checklist de 1 h (jueves 5)

1. `court_enviroment.tres`: ambient 0.25, glow 0.6/0.2, tonemap Filmic.
2. `court_01.tscn`: apagar `auto_exposure_enabled`, emisivos 16 → 2.
3. Piso y paredes: material blanco `#E9E6DF`, roughness 0.65.
4. Aro: emisivo naranja.
5. Listo. Si sobra tiempo, shader de paneles en las paredes.

## Qué NO hacer

- No comprar packs de assets para resolver la identidad visual; un material especial
  puntual (como hielo) requiere evaluación de calidad y licencia.
- No agregar outline, toon shading global ni post-procesos en lote. Cada efecto debe
  resolver un problema observado y tener comparación antes/después.
- No tocar `addons/`.
- No cambiar dimensiones ni colisiones del área jugable durante lookdev sin una tarea
  explícita. La envolvente arquitectónica y el daño visual sí pueden crecer; ver
  `docs/BASKET_MULTI.md`.
