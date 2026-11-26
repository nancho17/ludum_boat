extends Node3D
class_name CharControlable
## Personaje controlable: el objeto único que manejan TODOS los controladores.
## Input de PC (game_char), bot (bot.gd), multiplayer futuro: todos hablan
## con esta API, nunca con el body ni con la pelota directo.
##
## Contrato del controlador:
##   movimiento -> move_towards(), move_dir(), stop()
##   pelota     -> grab_ball(), release_ball(), shoot_to()
##   estado     -> has_ball(), ball_is_free(), ball_held_by_other()
##
## Identidad: `actor` es el nodo raíz del personaje (lleva sus grupos, p.ej.
## "bot"); `side` es de qué equipo/jugador es, para las reglas de
## docs/RULES.md (canasta, limpiar, posesión).
##
## Vive como componente del personaje: el body se mueve solo (FPC para el
## humano), esto solo lo empuja vía velocity.

signal charged(force: float)
signal shot(target: Vector3, speed: float)
signal ball_grabbed
signal ball_released

@export_group("Refs")
## cuerpo que se mueve; necesita la property `velocity` (CharacterBody3D)
@export var body: CharacterBody3D
## la pelota (general/physics/phisic_link_body.gd)
@export var ball: RigidBody3D
## mano / punto donde se lleva la pelota
@export var holder: Marker3D
## cabeza / punto desde donde se apunta y se rota la pelota
@export var aim_ref: Node3D
## nodo raíz del personaje (game_char, bot): se usa como last_touched_by
@export var actor: Node

@export_group("Tuning")
@export var move_speed: float = 3.2
@export var stop_distance: float = 0.15

@export_group("Reglas")
## de quién es el personaje; la cancha decide canasta/limpiar con esto
@export var side: StringName = &"player"

# --- pelota -----------------------------------------------------------

func has_ball() -> bool:
	return ball != null and ball.is_linked and ball.to_follow == holder

func ball_is_free() -> bool:
	return ball != null and not ball.is_linked

func ball_held_by_other() -> bool:
	return ball != null and ball.is_linked and ball.to_follow != holder

## Agarra la pelota si está libre. true si la agarró.
func grab_ball() -> bool:
	if not ball_is_free():
		return false
	ball.to_follow = holder
	ball.to_rotate_order = aim_ref
	ball.last_touched_by = actor if actor != null else self
	ball.dominated()
	ball_grabbed.emit()
	return true

## Suelta la pelota si alguien la tiene.
func release_ball() -> void:
	if ball != null and ball.is_linked:
		ball.released()
		ball_released.emit()

## Tira la pelota a un punto con la velocidad dada (phisic_link_body resuelve
## la parábola). No hace nada si este personaje no tiene la pelota.
func shoot_to(target: Vector3, speed: float) -> void:
	if not has_ball():
		return
	ball.last_touched_by = actor if actor != null else self
	ball.bullet_speed = speed
	ball.apply_launch_to(holder.global_position, target)
	shot.emit(target, speed)

# --- movimiento -------------------------------------------------------

## Camina hacia un punto (plano horizontal). Para a < stop_distance.
func move_towards(target: Vector3) -> void:
	if body == null:
		return
	var dir := Vector3(target.x - body.global_position.x, 0.0, target.z - body.global_position.z)
	if dir.length() < stop_distance:
		stop()
		return
	dir = dir.normalized()
	body.velocity.x = dir.x * move_speed
	body.velocity.z = dir.z * move_speed
	body.look_at(body.global_position + dir, Vector3.UP)

## Movimiento por dirección (para input / red). dir se normaliza.
func move_dir(dir: Vector3) -> void:
	if body == null:
		return
	var flat := Vector3(dir.x, 0.0, dir.z)
	if flat.length() < 0.01:
		stop()
		return
	flat = flat.normalized()
	body.velocity.x = flat.x * move_speed
	body.velocity.z = flat.z * move_speed

func stop() -> void:
	if body == null:
		return
	body.velocity.x = 0.0
	body.velocity.z = 0.0
