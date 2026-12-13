extends PhisicLinkBody
## Pelota de Basket Multi: la física de link vive en PhisicLinkBody; acá está
## lo propio de la pelota. Las notificaciones al controller de VFX van por
## llamada directa (el padre llama métodos del hijo), sin conexiones de señal.

@onready var trail_controller: BallTrailController = $BallTrailController

func _ready() -> void:
	super()
	# GPUTrail3D reinicia la emisión en su _ready; el _ready del padre corre
	# después de todos los hijos, así que acá el trail queda apagado de verdad.
	trail_controller.stop()

func dominated() -> void:
	super()
	trail_controller.on_grabbed()

func apply_oblique_launch_to(this_pos: Vector3, obj_pos: Vector3) -> void:
	super(this_pos, obj_pos)
	trail_controller.on_launched(last_touched_by)

func apply_direct_launch(direction: Vector3, speed: float) -> void:
	super(direction, speed)
	trail_controller.on_launched(last_touched_by)
