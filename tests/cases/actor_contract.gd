extends RefCounted
## Contrato común de actores: input, IA y red cambian el controlador, no el árbol.
## La raíz estable contiene un Body móvil, el rig reemplazable y CharControlable.

const NAME := &"actor_contract"
const MAX_FRAMES := 1

func run(h) -> void:
	var scenario: Node = h.load_scenario("res://play_scenarios/court_proto_01/court_proto_01.tscn")
	h.expect(scenario != null, "no se pudo cargar court_01")
	h.expect(h.player != null, "court_01 sin game_char (prop del root)")
	h.expect(h.bot != null, "court_01 sin bot (grupo 'bot')")
	if h.failed:
		return
	_expect_actor_contract(h, h.player, "GameChar")
	_expect_actor_contract(h, h.bot, "Bot")

func _expect_actor_contract(h, actor: Node, label: String) -> void:
	h.expect(actor is Node3D and not actor is CharacterBody3D,
		"%s: la raíz debe ser Node3D, no el body móvil" % label)
	h.expect(actor.get_parent().name == &"Agents",
		"%s: debe estar bajo Agents en court_01" % label)

	var body := actor.get_node_or_null("Body")
	h.expect(body is CharacterBody3D, "%s: falta Body CharacterBody3D" % label)
	var collision := actor.get_node_or_null("Body/CollisionShape3D")
	h.expect(collision is CollisionShape3D, "%s: falta Body/CollisionShape3D" % label)
	var rig := actor.get_node_or_null("Body/BaseChar")
	h.expect(rig is BaseChar, "%s: falta el rig reemplazable Body/BaseChar" % label)
	var controlable := actor.get_node_or_null("CharControlable")
	h.expect(controlable is CharControlable, "%s: falta CharControlable" % label)
	if controlable is CharControlable and body is CharacterBody3D:
		h.expect(controlable.body == body, "%s: CharControlable apunta a otro body" % label)
		h.expect(controlable.actor == actor, "%s: la identidad no está en la raíz" % label)
	if controlable is CharControlable and rig is BaseChar:
		h.expect(controlable.holder == rig.left_holder, "%s: holder no apunta al rig" % label)
		h.expect(controlable.aim_ref == rig.head, "%s: aim_ref no apunta al rig" % label)
		h.expect(controlable.steal_hand == rig.right_holder, "%s: steal_hand no apunta al rig" % label)
