# Personajes — brief de diseño

Estado: **diferido**. El AGDG se entrega con placeholders (cápsula + caja).
Este documento es para cuando se retome el arte, después del 9 nov.

## Estado del sistema

- 4 personajes. El jugador elige uno, la PC elige otro (estilo juego de pelea).
- `player.tscn` = cascarón (input o AI, agarrar/tirar). No sabe qué personaje es.
- El cuerpo (`character_*.tscn`) se engancha como hijo. Cómo, a definir.
- Física (colisión, masa, velocidades) vive en el **character**, no en el cascarón.

## Referencias

| Fuente | Qué se toma |
|---|---|
| **P-Body / Atlas** | lenguaje de materiales, peso visual, legibilidad de silueta |
| **CICADAMATA / vectorheart** | líneas, UI, acentos gráficos |
| `STYLEGUIDE.md` | paleta, materiales, luz |

Los modelos se revisan en Blender (MCP) **para medir proporciones**, no para copiar mallas.

## Lo que tomamos (principios, no geometría)

1. **Silueta legible a 10 m**: cabeza chica, hombros anchos, piernas relativamente cortas.
2. **Peso visual**: masas grandes arriba, articulaciones finas. Se lee "robot que carga cosas".
3. **Material**: paneles blancos + juntas oscuras + un solo acento naranja.
4. **Un único punto emisivo**: el lente/ojo. Nada más brilla.
5. **Manos grandes**: es un personaje que agarra y lanza.

## Lo que NO tomamos (para que sea diseño propio)

- La silueta exacta de P-Body (cabeza ovalada + visor curvo) ni la de Atlas (cuerpo esférico + ojo central).
- La paleta característica: blanco + gris con ojo azul (Atlas). Nuestro acento es naranja `#E8730C`.
- Proporciones 1:1. Se miden para entender el principio, no para replicar.
- Logos, numeración, marcas, detalles de Aperture.
- Geometría copiada, retopología de sus mallas, o UVs derivados.

**Regla práctica:** si poniendo las dos siluetas lado a lado, en gris y a 10 m, alguien
reconoce cuál es cuál por la forma y no por el color, nos parecimos demasiado.

## El diseño nuestro

- Base común: mismo rig/esqueleto para los 4, distinta silueta y masa.
- Acento naranja único, coherente con el aro (elemento signature del STYLEGUIDE).
- Diferenciación por rol sin romper el MVP: mismo control, distinta masa y velocidad.
- Hard-surface: sin curvas orgánicas, sin caras blandas.

## Proceso

1. Revisar los modelos en Blender MCP y anotar **5 medidas**: altura total, ancho de hombros,
   largo de brazo, tamaño de cabeza, relación torso/piernas.
2. Blockout con primitivas (cajas, cilindros, esferas).
3. Comparar siluetas a 10 m, en gris, sin materiales.
4. Recién ahí: paneles, juntas y acento.
5. El mesh final entra como hijo de `player.tscn`.

## Nota sobre GOAP

GOAP queda fuera del MVP (el bot del jam es de 3 estados). Para aprenderlo está
`intentos/goap_lab`, y se retoma después del 9 de noviembre.
