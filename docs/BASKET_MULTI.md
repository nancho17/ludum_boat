# BASKET_MULTI — visión, mundo y dirección audiovisual

> Documento central de dirección. No reemplaza la agenda del vault ni el desglose de
> `NEXT_TASKS.md`. Registra la identidad del juego, las decisiones visuales y las
> propuestas técnicas para no perderlas entre sesiones.
>
> Estado: visión en desarrollo. Salvo que una sección diga **decidido**, los mapas,
> rigs y sistemas descriptos son propuestas, no features ya implementadas.
> Actualizado: 2026-11-30.

## 1. Premisa

**El deporte sobrevivió a los humanos.**

No quedan humanos. Los robots siguen jugando básquet en instalaciones dañadas,
repitiendo y reinterpretando un ritual que perteneció a sus creadores. El tono es de
futuro distópico/postapocalíptico, pero no tiene que traducirse en marrón, mugre
uniforme o ruido visual.

El contraste principal del juego es:

- **La precisión del sistema:** medición, deporte, reglas, paneles, tipografía, grids.
- **El deterioro del mundo:** estructura rota, paneles faltantes, tecnología abandonada.
- **La persistencia del juego:** el aro, la pelota y las señales activas todavía funcionan.

Los escenarios reales representan el presente material y arruinado. Una arena
holográfica puede representar, en cambio, un archivo idealizado del pasado.

## 2. Qué aporta cada referencia

Las referencias se usan como principios de dirección, no como fuentes de assets,
siluetas, logos, tipografías, señalética o composiciones para copiar.

| Referencia | Qué se toma |
|---|---|
| **Mirror's Edge** | Arquitectura blanca, grandes masas, composición, luz solar, contraste y acentos cromáticos controlados. |
| **CICADAMATA / vectorheart / Antireal** | Lenguaje gráfico, geometría abstracta, patrones, ritmo tipográfico, señalética y sistemas visuales de inspiración Y2K. |
| **Portal 2** | Modularidad funcional, materiales legibles y espacios dañados que exponen la estructura oculta. |
| **Marathon (Bungie)** | Disciplina de materiales, diseño de producto, iluminación, reflejos y atmósfera. No copiar su identidad gráfica. |
| **Advances in Real-Time Rendering** | Fundamentos y tradeoffs de rendering en producción; estudiar principios, no implementar papers indiscriminadamente. |

La combinación buscada es **una capa gráfica muy precisa conviviendo con una
arquitectura físicamente dañada**.

### Regla de originalidad

No reproducir logos, marcas, numeración característica, interfaces, mallas, props,
tipografías, distribución de gráficos ni composiciones cuadro por cuadro. La identidad
propia nace de la premisa de robots que preservan el básquet y de las reglas siguientes.

## 3. Gramática visual propia

| Elemento | Significado dentro de Basket Multi |
|---|---|
| Blanco y formas limpias | La instalación original: orden, diseño y propósito funcional. |
| Gris oscuro | Estructura muerta, cavidades y sectores fuera de servicio. |
| Naranja | El juego todavía activo: aro, pelota y señales funcionales. Es el acento principal. |
| Grids y marcas | Calibración, medición, testing de robots y distancias. |
| Daño geométrico grande | Fallo físico del mundo real: techo, paredes y módulos que ya no están. |
| Holograma | Reconstrucción de un archivo; no es materia real. |
| Tipografía y vectores | Un sistema automatizado que todavía intenta comunicar información. |

El naranja cumple una función parecida a una señal de navegación: indica **“acá todavía
se juega”**. No debe perder jerarquía usándose como decoración genérica.

### Distribución y densidad

- Como punto de partida se conserva la intención `70% claro / 25% oscuro / 5% naranja`.
- La paleta restringida gobierna la arquitectura y el sistema gráfico.
- La rotura grande se hace con geometría, no únicamente con noise o texturas de suciedad.
- El daño tiene escalas: primero silueta y estructura; después módulos; al final detalle.
- El piso y los elementos de gameplay deben seguir siendo legibles durante un partido.
- No llenar todas las superficies de grids, glitch, scanlines o texto. El espacio vacío
  también forma parte del lenguaje vectorheart.

Los valores de color y presets concretos viven en `STYLEGUIDE.md`.

## 4. Dirección de rendering

### Objetivo

Buscar una imagen estilizada con respuesta material e iluminación creíbles, no un toon
shader global ni una reproducción del renderer propietario de Bungie.

Marathon usa **Tiger**, el motor propietario de Bungie. La referencia de Madison Parker
para Dormitories describe una combinación de iluminación en tiempo real, cubemaps,
luz volumétrica, lens flares y luminarias visibles. La lección es que el resultado sale
de varias disciplinas coordinadas, no de un único shader.

### Decisión técnica de partida

El proyecto ya usa **Godot 4.7 + Forward+**. El primer objetivo es agotar una base
nativa y bien dirigida antes de escribir un renderer o shaders de iluminación complejos.

Herramientas candidatas, según necesidad:

- `StandardMaterial3D` y PBR para separar panel, estructura, metal y acentos.
- `DirectionalLight3D`, `SpotLight3D` y `OmniLight3D` con sombras intencionales.
- `ReflectionProbe` para reflejos/ambiente local, normalmente con actualización `Once`.
- `LightmapGI` como candidato para arquitectura estática una vez estabilizado el blockout.
- `SSAO` moderado para contacto; `SSIL` sólo como complemento si aporta algo medible.
- Fog tradicional y/o volumétrico, con preferencia por atmósfera localizada.
- Tonemapping, exposición, glow y corrección de color como terminación controlada.

No activar SSAO + SSIL + SSR + GI + volumetría en lote. Cada efecto debe responder a
un problema visible y evaluarse por separado, con comparación y costo de performance.

### Emisión y luminarias

Una superficie emisiva no reemplaza automáticamente una luz que ilumine su entorno.
Una luminaria convincente coordina:

1. Geometría visible.
2. Material emisivo.
3. Luz real o contribución mediante GI.
4. Reflejo/respuesta en materiales cercanos.
5. Flare opcional y subordinado a la legibilidad.

Como baseline se mantiene la guía de emisivos moderados: aproximadamente `1.2–2.5`,
no `16`. Glow y bloom no deben borrar el color naranja ni los detalles de los paneles.
La exposición debe ser intencional y estable, no una compensación automática constante.

### Shaders propios

Los shaders tienen sentido para necesidades concretas:

- Grids, paneles, marcas y señalética procedurales.
- Patrones de calibración y gráficos de equipos.
- Variación controlada de roughness.
- Hologramas y transiciones localizadas.
- Materiales especiales como hielo.
- Efectos puntuales del aro o la pelota.

`grid_protos.gdshader` es una base aprovechable: el grid del prototipo puede evolucionar
a un sistema de calibración dentro de la ficción en vez de ocultarse.

No empezar por cel shading global, outlines ni un filtro CRT permanente. Un holograma
no tiene que ocultar con interferencia la iluminación y los materiales que se trabajaron.

## 5. Los dos laboratorios de iluminación

Los primeros escenarios cerrados permiten estudiar dos problemas distintos con control.

### A. Interior nocturno cerrado

Permite controlar íntegramente la luz artificial:

- Reflectores y luminarias visibles.
- Distribución de key/fill/acentos.
- Sombras interiores y exposición.
- Materiales y reflejos sin interferencia del sol.
- Flares y brillo controlado.
- Simetría y lectura de arena.

### B. Interior con techo roto

Permite controlar la entrada de luz exterior:

- Una `DirectionalLight3D` como sol principal.
- Cielo/HDRI como relleno, sin aplanar el interior.
- Aberturas diseñadas junto con la dirección solar.
- Sombras del techo usadas como composición, como un gobo cinematográfico.
- Rebote evaluado primero de forma simple y luego, si conviene, con GI.
- Atmósfera localizada para hacer visibles algunos haces sin tapar la escena.

La arquitectura y el sol se diseñan juntos. No se hace un techo arbitrario para después
intentar arreglar la iluminación con bloom.

### C. Exterior abierto, posterior

Un exterior no es necesariamente más fácil: suma horizonte, fondo, escala, cielo,
reflejos, distancia y atmósfera. Se ataca después de aprender en los dos espacios
controlados.

## 6. Escenarios

### 6.1 `TEST COURT` — instalación de calibración dañada

**Decidido como destino conceptual del prototipo:** la cancha de prueba puede convertirse
en una instalación donde se calibraban locomoción, coordinación y lanzamiento de robots.
Esto justifica dentro de la ficción el grid típico de un prototipo.

**Propuesta de producción:** unir esta transformación con el laboratorio de techo roto,
evolucionando `court_01` en vez de descartar su identidad actual.

Elementos candidatos:

- Grid convertido en sistema de calibración de distancias y trayectorias.
- Cruces, ejes, numeración y marcas funcionales propias.
- Paneles blancos modulares faltantes.
- Estructura interna oscura visible.
- Techo parcialmente colapsado y luz solar entrante.
- Sectores todavía activos junto a otros completamente muertos.
- Aro naranja como elemento mejor conservado y foco del ritual.
- Escombros grandes fuera del área útil; piso jugable legible.

El grid no debe convertirse automáticamente en una regla de puntuación o física. Primero
es lenguaje visual y de ficción; cualquier uso jugable requiere su propia tarea.

### 6.2 `ARCHIVE ARENA` — arena holográfica nocturna

Una reconstrucción idealizada de una arena de básquet profesional. Es la excepción
limpia y ceremonial entre escenarios arruinados.

- Interior cerrado y nocturno, con control total de iluminación artificial.
- Geometría precisa, repetitiva y simétrica.
- Líneas impecables y reflectores organizados.
- Piso con respuesta especular/reflejos más presente, sin convertirlo en espejo absoluto.
- Proyectores visibles para explicar qué elementos son holográficos.
- Tribunas vacías o público representado de forma abstracta; no presentar humanos vivos.
- Efectos holográficos localizados en bordes, proyectores y transiciones.
- Flares como parte del lenguaje de estadio, siempre subordinados a pelota y rival.

Es la memoria idealizada del deporte, no simplemente “el mapa NBA lindo”. No requiere un
filtro CRT/scanline sobre toda la imagen para comunicar que es una simulación.

### 6.3 `OPEN ICE` — cancha exterior congelada

Escenario posterior, de contraste orgánico con las instalaciones artificiales.

- Sol y cielo abierto.
- Arquitectura residual y siluetas de entorno a distancia.
- Hielo como material protagonista.
- Marcas de juego preservadas sobre o bajo la superficie.
- Aro naranja como punto cálido en un entorno frío.

El user encontró materiales de hielo de interés, pero todavía no se evaluaron archivos,
licencia ni apariencia dentro del proyecto. Al evaluarlos revisar:

- Licencia y posibilidad de redistribución.
- Mapas incluidos, color space e importación.
- Escala respecto del jugador y tiling.
- Normales: evitar apariencia de olas o plástico arrugado.
- Roughness variable entre hielo pulido, escarcha y roturas.
- Reflejos coherentes con cielo y arquitectura.
- Profundidad, grietas y contacto con líneas/estructura.
- Exposición para conservar detalle en altas luces.

No depender únicamente de transparencia o SSR. Reflection probes, normales y roughness
pueden sostener gran parte del efecto; los materiales transparentes tienen limitaciones
con algunas técnicas de reflejo en Godot.

**Decisión pendiente y separada:** hielo sólo visual o cambio de fricción/movimiento.
El deslizamiento es gameplay y no se mezcla con el pase de lookdev.

## 7. Organización editable de una cancha

La estructura exacta del repo puede cambiar. Como principio, separar visual, iluminación,
atmósfera y gameplay sin romper referencias existentes. Una jerarquía orientativa para
el contenido nuevo:

```text
Basket_field
├── CourtVisuals
│   ├── Shell
│   ├── StructuralDamage
│   ├── CourtMarkings
│   ├── Background
│   └── Fixtures
├── Lighting
│   ├── Sun_Key
│   ├── Sky_Fill
│   ├── Bounce_Hints
│   └── Practicals
├── Atmosphere
│   ├── WorldEnvironment
│   ├── LocalFog
│   └── Dust
└── Probes
    ├── ReflectionProbe
    └── LightmapGI
```

No es necesario crear un plugin o un sistema procedural para lograr esto. Tampoco hay
que mover pelota, aro, actores, score, HUD o cámaras sólo para ordenar el árbol:
`court.gd` y otros nodos tienen `NodePath` que no deben romperse durante lookdev.

Usar cámaras fijas existentes para comparar antes/después desde los mismos encuadres.

### Materiales compartidos

Preferir una biblioteca pequeña de recursos compartidos antes que duplicar subresources
por mesh: panel claro, estructura oscura, cavidad, metal expuesto, acento naranja y aro.
Los materiales especiales de un mapa se agregan como excepciones explícitas.

### Escena reutilizable de reflector

```text
Reflector
├── MeshInstance3D
├── SpotLight3D
└── FlareBillboard
```

Esto evita lámparas apagadas que iluminan, luces sin soporte físico o flares separados.
El billboard de flare es suficiente como primera solución; no hace falta una óptica
compleja. Debe tener textura suave, depth test, atenuación por distancia y fade angular.
No puede aparecer a través de paredes ni tapar aro, pelota o rival.

## 8. Sistemas diegéticos e interfaz del mundo

Ideas del user para desarrollar en tareas propias. **No están implementadas y no son la
tarea activa.** La interfaz diegética debe pertenecer al robot, su visor, una herramienta,
un proyector o la instalación; no asumir que “diegético” significa simplemente otro HUD.

### Brújula / rumbo de 360°

- Medición angular `0–360°` con norte, sur, este y oeste.
- Evaluar también puntos intercardinales y ticks si ayudan a orientarse.
- Pendiente de diseño: referencia de yaw, sentido de giro, punto cero y comportamiento
  al mirar hacia arriba/abajo.
- Pendiente de presentación: visor del robot, instrumento físico, proyección o marcas
  de la instalación.
- Debe ser legible sin competir con mira, pelota y timer.

### Medidores de distancia

- Medición en metros para objetivos relevantes del juego o calibración.
- Pendiente de diseño: origen (cámara/cuerpo/herramienta), objetivo (aro, pelota, bot,
  punto del mundo), alcance máximo, precisión y actualización.
- Definir si requiere línea de visión y cómo representa un objetivo ocluido.
- Puede compartir lenguaje con los grids de `TEST COURT`, sin asumir todavía una función
  para tiro o puntuación.

### Reacciones de bots a golpes

- Feedback visual, físico y sonoro frente a impactos.
- Considerar dirección del golpe, intensidad, pérdida de equilibrio y recuperación.
- Distinguir reacción cosmética de efectos jugables como stun, knockback o pérdida de
  posesión: ninguno de esos efectos queda decidido por esta idea.
- No implica por defecto salud, daño o combate; requiere diseño y tests propios.

## 9. Orden propuesto de trabajo

Una tarea por sesión; no construir todos los mapas en paralelo.

1. Convertir conceptualmente `court_01` en `TEST COURT` y conservar su grid.
2. Blockout cerrado con daño arquitectónico grande + rig sol/cielo + exposición.
3. Materiales compartidos y daño estructural, cuidando el piso jugable.
4. Probes, SSAO/fog/GI sólo donde resuelvan problemas observados.
5. Luminarias reutilizables y flares cuando exista una necesidad concreta.
6. `ARCHIVE ARENA` como laboratorio nocturno independiente.
7. `OPEN ICE`, después de validar identidad, pipeline de materiales y exteriores.

No crear todavía una arquitectura genérica de “skins de mapas”. Con dos escenarios
reales se podrá decidir qué conviene compartir sin adivinar abstracciones.

### Criterios de validación visual

- Comparaciones desde cámaras idénticas, no impresiones con encuadres distintos.
- Pelota, aro y jugadores legibles en todas las zonas jugables.
- Blancos con detalle; naranja saturado sin convertirse en una mancha de glow.
- Materiales distinguibles por respuesta, no sólo por color.
- Daño grande visible en silueta antes de agregar detalle menor.
- Performance comparada contra un baseline en la misma máquina y cámara.
- Flujo `main.tscn` y tubería de tests en verde al cerrar cada tarea de implementación.

## 10. Decisiones todavía abiertas

- Si `TEST COURT` absorbe definitivamente el mapa de techo roto o conviven como mapas
  separados. La unión es una propuesta de scope, no una orden cerrada.
- Nomenclatura final de mapas, instalaciones y señalética.
- Balance exacto entre desgaste procedural y daño modelado por escenario.
- GI definitiva por mapa; `LightmapGI` es candidata, no una decisión global.
- Cantidad y ubicación de probes, luces, volumen de niebla y partículas.
- Tratamiento cromático específico del hielo y excepciones a la paleta gráfica.
- Hielo visual versus física resbaladiza.
- Soporte diegético concreto de brújula y distancia.
- Reglas jugables de las reacciones a golpes.

## 11. Fuentes de estudio

- [Advances in Real-Time Rendering in Games](https://advances.realtimerendering.com/):
  cursos SIGGRAPH sobre técnicas reales, limitaciones y tradeoffs de producción.
- [Lighting and Material of Halo 3](https://advances.realtimerendering.com/s2008/SIGGRAPH-Lighting%20of%20Halo%203.pdf).
- [Destiny SIGGRAPH 2013](https://advances.realtimerendering.com/s2013/Tatarchuk-Destiny-SIGGRAPH2013.pdf):
  paleta, composición y mood por encima del fotorealismo; física hasta donde ayuda y
  controles artísticos donde hace falta.
- [Madison Parker — Marathon, Dormitories](https://www.artstation.com/artwork/oJnwGq):
  referencia de look development e iluminación en Tiger.
- [Godot — Environment and post-processing](https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html).
- [Godot — Global illumination](https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/introduction_to_global_illumination.html).
- [Godot — Volumetric fog](https://docs.godotengine.org/en/stable/tutorials/3d/volumetric_fog.html).

La regla de estudio es entender directo/indirecto/reflejos, materiales, exposición,
atmósfera y controles artísticos antes de intentar reproducir técnicas específicas de
otro motor.
