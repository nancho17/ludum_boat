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

## Pendientes de diseño (no se implementan hasta hablarlos)

1. **Steal** — necesario, hoy no existe. Diseñar, plantear y testear.
   Preguntas: ¿robo por contacto o por botón? ¿con cooldown? ¿siempre funciona o
   hay contest/chance? ¿el carrier tiene contra-juego (fake, proteger)?
2. **Pelota suelta del que no limpió:** opción A o B (arriba).
3. **Modo rápido** post-punto.
4. **Verticalidad extrema** (paredes, aro altísimo): regla dicha ("sin límite
   vertical"), diseño de cancha para después.
5. **Toggle del bot** para testear sin que moleste (export + tecla).
6. **Pase** — necesario para mas de 1 jugador por equipo, hoy no existe. Diseñar, plantear y testear.
