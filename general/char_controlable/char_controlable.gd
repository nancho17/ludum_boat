extends Node3D
class_name CharControlable
## Personaje controlable: el objeto único que manejan TODOS los controladores.
## Input de PC (game_char), bot (bot.gd), multiplayer futuro: todos hablan
## con esta API, nunca con el body ni con la pelota directo.
##
## Contrato del controlador:
##   movimiento -> move_towards(), move_dir(), stop()
##   pelota     -> grab_ball(), release_ball(), shoot_to()
##   robo       -> try_steal()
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
signal steal_started(direction: Vector3)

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

@export_group("Robo")
## mano que hace el barrido de robo; si es null se usa holder
@export var steal_hand: Node3D
## alcance del barrido en la dirección de la mira (metros)
@export var steal_reach: float = 1.2
## radio del área de la mano que detecta la pelota durante el barrido
@export var steal_radius: float = 0.5
## duración del barrido (ida y vuelta); también es el cooldown natural
@export var steal_duration: float = 0.3
## impulso que saca la pelota del rango del portador al ser robada
@export var steal_knock: float = 3.0

var stealing: bool = false
var _steal_area: Area3D = null
var _steal_rest: Vector3 = Vector3.ZERO
var _steal_dir: Vector3 = Vector3.ZERO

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
	ball.oblique_bullet_speed = speed
	ball.apply_oblique_launch_to(holder.global_position, target)
	shot.emit(target, speed)

## Tiro directo: la pelota sale RECTA hacia target con la velocidad dada, sin
## parábola ni compensación de gravedad. El error es un cono gaussiano
## (desviación estándar en grados) alrededor de la línea de tiro.
## No hace nada si este personaje no tiene la pelota.
func shoot_direct(target: Vector3, speed: float, spread_degrees: float = 0.0) -> void:
	if not has_ball() or holder == null:
		return
	ball.last_touched_by = actor if actor != null else self
	var direction := (target - holder.global_position).normalized()
	direction = _apply_spread(direction, spread_degrees)
	ball.apply_direct_launch(direction, speed)
	shot.emit(target, speed)

## Cono de error gaussiano: dos desvíos normales (pitch y yaw) alrededor de la
## dirección de tiro. Con spread_degrees = 0 no hay error.
func _apply_spread(direction: Vector3, spread_degrees: float) -> Vector3:
	if spread_degrees <= 0.0:
		return direction
	var side := direction.cross(Vector3.UP)
	if side.length() < 0.001:
		side = direction.cross(Vector3.RIGHT)
	side = side.normalized()
	var up := side.cross(direction).normalized()
	var pitch := deg_to_rad(randfn(0.0, spread_degrees))
	var yaw := deg_to_rad(randfn(0.0, spread_degrees))
	return direction.rotated(side, pitch).rotated(up, yaw).normalized()

# --- robo de pelota ----------------------------------------------------

## Robo: barrido físico de la mano en la dirección dada (default: hacia donde se
## apunta). La mano arrastra un Area3D: si el barrido toca la pelota, esta sale
## del rango del portador y la agarra este personaje (transferencia atómica: la
## pelota nunca queda en dos manos). El barrido gana solo contra la pelota, no
## contra el portador: robo legal sin falta (docs/RULES.md).
## Devuelve true si el barrido arrancó (false si ya tiene la pelota o está robando).
func try_steal(direction: Vector3 = Vector3.ZERO) -> bool:
	if stealing or ball == null or has_ball():
		return false
	var hand: Node3D = steal_hand if steal_hand != null else holder
	if hand == null:
		return false
	var dir := Vector3(direction.x, 0.0, direction.z)
	if dir.length() < 0.01 and aim_ref != null:
		dir = aim_ref.global_transform.basis * Vector3.FORWARD
		dir.y = 0.0
	if dir.length() < 0.01:
		return false
	_steal_dir = dir.normalized()
	_steal_rest = hand.position
	stealing = true
	_ensure_steal_area(hand)
	_steal_area.monitoring = true
	steal_started.emit(_steal_dir)
	var local_dir: Vector3 = hand.get_parent().global_transform.basis.inverse() * _steal_dir
	var tween := create_tween()
	tween.tween_property(hand, ^"position", _steal_rest + local_dir * steal_reach, steal_duration * 0.5)
	tween.tween_property(hand, ^"position", _steal_rest, steal_duration * 0.5)
	tween.finished.connect(_end_steal)
	return true


func _end_steal() -> void:
	stealing = false
	if _steal_area != null:
		_steal_area.monitoring = false


## El barrido gana por polling + body_entered: el área recién activada puede no
## avisar overlaps preexistentes, y la pelota se mueve rápido.
func _physics_process(_delta: float) -> void:
	if not stealing or _steal_area == null:
		return
	for body in _steal_area.get_overlapping_bodies():
		_try_take_ball(body)


func _on_steal_body_entered(body: Node3D) -> void:
	_try_take_ball(body)


func _try_take_ball(body: Node3D) -> void:
	if not stealing or body != ball or has_ball():
		return
	if ball.is_linked:
		# La pelota se va del rango del portador antes de pasar de mano.
		ball.released()
		ball.apply_central_impulse(_steal_dir * ball.mass * steal_knock)
	grab_ball()


func _ensure_steal_area(hand: Node3D) -> void:
	if _steal_area != null:
		return
	_steal_area = Area3D.new()
	_steal_area.name = "StealArea"
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = steal_radius
	shape.shape = sphere
	_steal_area.add_child(shape)
	_steal_area.body_entered.connect(_on_steal_body_entered)
	_steal_area.monitoring = false
	hand.add_child(_steal_area)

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
