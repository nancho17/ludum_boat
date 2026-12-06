extends Node3D
class_name BaseChar
## Personaje base compartido: el rig reemplazable que usan TODOS los actores
## (player, IAs y multiplayer futuro). Cuerpo visual + cabeza de puntería +
## manos de gameplay; sus animaciones viven dentro de esta escena.
## Cuelga como Body/BaseChar y no decide nada: es solo cuerpo y puntos.
## Una variante debe conservar este script base y los nodos del contrato de
## abajo; el actor y su CharControlable no cambian al elegir otro personaje.
##
## Puntos de gameplay (el CharControlable los consume):
##   head         -> aim_ref (hacia donde se apunta y rota la pelota)
##   head/CharCam -> cámara del FirstPersonController; GameChar la marca current
##   left_holder  -> holder (donde se acarrea la pelota)
##   left_holder/LeftMesh   -> material de feedback del input del jugador
##   right_holder -> steal_hand (mano del barrido de robo)
##   right_holder/RightMesh -> mesh de la mano de robo

@onready var head: Node3D = $Head
@onready var left_holder: Marker3D = $Head/LeftHolder
@onready var left_mesh: MeshInstance3D = $Head/LeftHolder/LeftMesh
@onready var right_holder: Marker3D = $Head/RightHolder
@onready var right_mesh: MeshInstance3D = $Head/RightHolder/RightMesh

func _ready() -> void:
	# Materiales propios por instancia: pintar una mano no pinta las demás.
	if left_mesh.material_override != null:
		left_mesh.material_override = left_mesh.material_override.duplicate()
	if right_mesh.material_override != null:
		right_mesh.material_override = right_mesh.material_override.duplicate()
