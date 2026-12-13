class_name BallTrailController
extends Node3D
## VFX de la pelota: trail del tiro, fuego y humo.
## Es hijo de la pelota: el padre (basket_pupet.gd) lo maneja por llamada
## directa (on_grabbed, on_launched, on_fire). El color de cada equipo vive
## en TeamColors y sale del last_touched_by de la pelota.
## El BallPlayerTrail se prende al tirar y se apaga al agarrar la pelota.

@export var trail: GPUTrail3D ## BallPlayerTrail

@export_group("Fuego")
@export var fire_particle: GPUParticles3D ## FireOnFireParticle
@export var ball_fire: GPUTrail3D ## BallFire
@export var ball_smoke: GPUTrail3D ## BallSmoke

func on_grabbed() -> void:
	stop()

## Apaga el trail. El padre lo llama en el spawn (después del _ready de todos
## los hijos) y al agarrar la pelota.
func stop() -> void:
	trail.emitting = false

func on_launched(shooter: Node) -> void:
	trail.color_ramp = _make_ramp(TeamColors.color_for(shooter))
	trail.emitting = true

func on_fire() -> void:
	fire_particle.visible = true
	ball_fire.visible = true
	ball_smoke.visible = true

## Gradiente del color del equipo que se desvanece a lo largo del trail.
func _make_ramp(color: Color) -> GradientTexture1D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 1.0])
	gradient.colors = PackedColorArray([color, Color(color, 0.0)])
	var ramp := GradientTexture1D.new()
	ramp.gradient = gradient
	return ramp
