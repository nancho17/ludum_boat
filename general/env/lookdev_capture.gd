extends SceneTree
## Captura la lookdev de portal_surface.gdshader para verificación visual.
##   godot --path . -s res://general/env/lookdev_capture.gd
## Abre la escena lookdev_surface.tscn, deja renderizar unos frames y guarda
## general/env/lookdev_surface.png. No toca la cancha ni los mecanismos del juego.

const LOOKDEV := "res://general/env/lookdev_surface.tscn"
const OUT := "res://general/env/lookdev_surface.png"

func _initialize() -> void:
	_run()

func _run() -> void:
	var packed := load(LOOKDEV) as PackedScene
	if packed == null:
		print("LOOKDEV FAIL: no existe ", LOOKDEV)
		quit(1)
		return
	root.add_child(packed.instantiate())
	for i in 5:
		await process_frame
	var img := root.get_texture().get_image()
	img.save_png(OUT)
	print("LOOKDEV OK: ", OUT, " ", img.get_size())
	quit(0)
