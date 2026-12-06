# Reglas del juego — Basket Multi

> Diseño de juego puro: qué pasa y cuándo. El lore (robots, cámaras, sensores) vive en
> `docs/CHARACTERS.md` / lore, no acá. La ficción justifica las reglas perfectas, pero
> las reglas se escriben solas.

## Prototipo — 1 vs 1, un aro

### Partido
- Sets de 10 minutos.(editable pre partido) Canasta = 2 puntos (valor de debug, se tunea). Triple 3 puntos.
- El humano siempre empieza con la pelota, en media cancha → ya puede anotar.
  (Lo normal sería moneda al aire; se decide cuando haya multiplayer.)
- Mismas reglas para bot y humano. La única diferencia es el inicio.

### ESCENARIOS DE 1 SOLA CANASTA - Limpiar
- Para que tu canasta valga, la pelota tiene que cruzar media cancha antes del tiro.
  **Cómo cruza no importa**: llevándola, tirándola, como sea.
- Si anotás sin haber limpiado: no vale.

### Canasta
- Vale solo si la pelota cruza de arriba hacia abajo (detector superior → inferior).
- Al cruzar, arranca un **timer público de 500 ms–1 s**: en esa ventana un jugador
  puede **sacarla**. Si nadie la saca y el timer termina → **punto definitivo**.

### ESCENARIOS DE 1 SOLA CANASTA - Canasta 
- Pelota suelta que entra: el punto es del que limpió y la metió.
  Si la mete el que **no** limpió → **decisión pendiente**:
  - A) punto para el que sí limpió, o
  - B) no hay punto y se sigue jugando.

### Después del punto
- La pelota pasa al otro jugador.
- Hay un **respiro entre punto y siguiente round**: jugadores idle, festejos, rants,
  ruiditos, feedback de la cancha. No es instantáneo.
- Secuencia: punto confirmado → respiro/feedback → la pelota rebota un poco →
  se mueve **con física** al punto base → reset cuando está cerca → el otro arranca.
- Si la física la traba, un **timeout** la resetea igual.
- Futuro: modo rápido para saltear el respiro cuando ambos quieren seguir ya.

### Pelota afuera
- Out of bounds **solo horizontal**. Vertical no hay límite: paredes saltables y
  aros altísimos son terreno abierto para el diseño.
- La recibe el que **no** la mandó afuera, y arranca desde el punto donde salió.

### Empate
- Empate al final del set → otro set, y la pelota arranca para el otro jugador
  (se alterna el inicio).
- Máximo **5 sets**; si sigue empatado, se declara empate.

## Prototipo — 1 vs 1, dos aros

- Cada uno anota en el aro contrario. **No hay limpiar.**
- El resto igual: canasta con ventana para sacarla, out horizontal,
  respiro post-punto, sets con inicio alternado.

## Posesión y robo

### Botones del jugador

| Botón | Acción |
|---|---|
| Click izquierdo (mantener/soltar) | **Tiro oblicuo**: la fuerza carga mientras se mantiene y al soltar la pelota sale en arco. Es el tiro para lanzar lejos. |
| Click derecho | **Tiro directo**: si tenés la pelota, sale instantáneo y plano hacia donde apuntás. Si la pelota está libre, la agarrás. |
| G | **Agarre / suelta**: agarra la pelota si está libre; si la tenés, la suelta sin tirar (suelta pasiva, poco usada en partido real). |
| E | **Robo**: barrido de la mano hacia donde apuntás. |

- El tiro directo no tiene carga: es un tiro corto y rápido, combinable con el
  salto. Sale **recto** hacia el punto al que mira la cámara (rayo de puntería),
  con **magnitud fija** (no escala con la distancia) y un **cono de error
  gaussiano**. No hay parábola ni compensación de gravedad: la pelota sale
  recta y después la gravedad la va haciendo caer.
- El cono de error es una propiedad del tirador: el humano tiene poco, un bot
  puede tener más (es la "mano" de cada uno).
- El tiro oblicuo es el Complemento: lento de preparar, pero lanza lejos.
- La suelta pasiva (G) existe para el caso raro de soltar sin tirar; en un
  partido real casi siempre se suelta tirando.

### Robo de pelota (implementado)
- El **botón de robo** activa un barrido físico del brazo en la dirección de la
  mira: el jugador debe hacer coincidir el barrido con la pelota ("apuntar" el robo).
- Detección física + `Area3D` en la mano: si el barrido toca la pelota, esta se
  va del rango del portador y la agarra el que roba. **Transferencia atómica**:
  la pelota no queda "trabada en dos manos" (aun si el portador no la está
  rebotando), porque el link pasa de un holder al otro en el mismo paso.
- Es robo legal: el barrido gana contra la pelota, nunca contra el portador
  (contacto con el portador sería falta; las faltas no existen todavía).
- **Sin** cooldown, **sin** contest/chance y **sin** contra-juego del portador
  por ahora. La duración del barrido (0.3 s) actúa como cooldown natural.
- Mismas reglas para bot y humano (`CharControlable.try_steal()`). La IA del bot
  todavía no *decide* robar: eso es decisión de la IA, no de la regla.

### Flujo de posesión (diseño, sin implementar)
Un jugador con la pelota está en uno de estos estados (FIBA Art. 24 Regate /
Art. 25 Avance ilegal):

| Estado | ¿Puede picar? | ¿Puede mover los pies? | Siguiente estado legal |
|---|---|---|---|
| 1. Estático Inicial | Sí (1 vez) | Solo pivotar | Drible, Pase o Tiro |
| 2. En Drible | Sí (en curso) | Sí, libremente | Estático Final |
| 3. Estático Final | No (bloqueado) | Solo pivotar | Pase o Tiro (fin de jugada) |

- Para iniciar el drible la pelota debe salir de la mano antes de levantar el
  pie de pivote. Al agarrar en carrera vale el "paso cero" + 1, 2 hasta soltar
  hacia el aro.
- Estado 3 instantáneo: si viene picando y la lanza en un solo movimiento
  (bandeja), pasó por Estático Final en el agarre — ahí se define cuántos pasos
  legales le quedan.
- Hoy la pelota se lleva "pegada" al holder sin estados; esto se implementa
  como tarea propia (movimiento del jugador). Cuando exista, revisar el robo
  contra portador en drible.

## Pendientes de diseño (no se implementan hasta hablarlos)

1. **Contra-juego del portador ante el robo** (fake, proteger, alejarse) — el
   robo ya existe; falta el contrajuego. ¿Proteger por botón? ¿posición del
   cuerpo? ¿contest/chance en el robo directo?
2. **Pelota suelta del que no limpió:** opción A o B (arriba).
3. **Modo rápido** post-punto.
4. **Verticalidad extrema** (paredes, aro altísimo): regla dicha ("sin límite
   vertical"), diseño de cancha para después.
5. **Toggle del bot** para testear sin que moleste (export + tecla).
6. **Pase** — necesario para mas de 1 jugador por equipo, hoy no existe. Diseñar, plantear y testear.
