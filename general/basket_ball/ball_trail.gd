extends Node3D
## Color del trail según el equipo que tiró.
## Quién tiró sale de la pelota: phisic_link_body emite `launched` con su
## last_touched_by. El color de cada equipo vive en TeamColors.
## El BallPlayerTrail se prende al tirar y se apaga al agarrar la pelota.

@export var trail: GPUTrail3D ## BallPlayerTrail

func _ready() -> void:
	trail.emitting = false

func _on_launched(shooter: Node) -> void:
	trail.color_ramp = _make_ramp(TeamColors.color_for(shooter))
	trail.emitting = true

func _on_grabbed() -> void:
	trail.emitting = false

## Gradiente del color del equipo que se desvanece a lo largo del trail.
func _make_ramp(color: Color) -> GradientTexture1D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 1.0])
	gradient.colors = PackedColorArray([color, Color(color, 0.0)])
	var ramp := GradientTexture1D.new()
	ramp.gradient = gradient
	return ramp
