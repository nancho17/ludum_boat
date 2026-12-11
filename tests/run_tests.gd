extends SceneTree
## Tubería de tests de Basket Multi.
##   godot --headless --path . -s res://tests/run_tests.gd
##
## Corre los casos 1 tras otro, cada uno con lab fresco (aislamiento sin
## reiniciar el proceso). Corta en el primer FAIL.
## Salida pipe-friendly: RUN/PASS/FAIL por caso + cierre TESTS PASSED /
## TESTS FAILED. Exit code 0 = todo bien, 1 = hubo fallo.
##
## Los casos viven en tests/cases/*.gd y se registran en CASES (1 línea
## cada uno). Cada caso declara NAME y MAX_FRAMES (default 120, tope 300):
## pasarse del presupuesto de frames es FAIL. Nada de 25 s de física.

const LAB_SCENE := preload("res://tests/test_lab.tscn")

## Catálogo de la tubería: se van agregando los casos acá.
const CASES: Array = [
	preload("res://tests/cases/smoke_lab.gd"),
	preload("res://tests/cases/actor_contract.gd"),
	preload("res://tests/cases/screen_flow_mouse.gd"),
	preload("res://tests/cases/steal.gd"),
	preload("res://tests/cases/trail.gd"),
	preload("res://tests/cases/shots.gd"),
]

## Tope duro de frames por caso, aunque el caso pida más.
const HARD_FRAME_CAP := 300


func _initialize() -> void:
	_run_all()


## Coroutine: se mueve sola por los pump() de cada caso (señal physics_frame).
func _run_all() -> void:
	# El árbol recién está vivo después del primer frame: durante _initialize()
	# los nodos todavía no tienen tree y los _ready no se propagaron.
	await process_frame
	var failed_count := 0
	for case_script in CASES:
		var passed: bool = await _run_case(case_script)
		if not passed:
			failed_count += 1
			break # corta en el primer FAIL
	if failed_count == 0:
		print("TESTS PASSED")
		quit(0)
	else:
		print("TESTS FAILED")
		quit(1)


func _run_case(case_script) -> bool:
	var lab = LAB_SCENE.instantiate()
	root.add_child(lab)
	lab.max_frames = clampi(int(case_script.MAX_FRAMES), 1, HARD_FRAME_CAP)
	lab.reset()
	print("RUN ", case_script.NAME)
	var case = case_script.new()
	await case.run(lab)
	var passed: bool = lab.failures.is_empty()
	if passed:
		print("PASS ", case_script.NAME)
	else:
		print("FAIL ", case_script.NAME, ": ", lab.failures[0])
	lab.queue_free()
	await process_frame
	return passed
