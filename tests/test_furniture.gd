extends SceneTree
## Alle Möbel aus der Ego-Perspektive bedienen und wieder zurückstellen.

var _failures := 0
var _room: Node
var _player: Player


func _initialize() -> void:
	create_timer(40.0).timeout.connect(func() -> void: quit(1))
	_run()


func _run() -> void:
	await process_frame
	var scene: Node = load("res://game/crime_scene/crime_scene.tscn").instantiate()
	root.add_child(scene)
	_room = scene.get_node("Room/Furniture")
	_player = scene.get_node("Players/1")
	for key in ["DeskDrawer0", "DeskDrawer1", "CabinetDrawer0", "CabinetDrawer1",
			"CabinetDrawer2", "Cushion0", "Cushion1"]:
		var body: StaticBody3D = _room.get_node(key)
		var start := body.position
		var offset := Vector3.LEFT if key.begins_with("Cabinet") else Vector3.BACK
		_player.position = Vector3(start.x, 0, start.z) + 1.65 * offset
		await _use(body, body.global_position)
		_check(start.distance_to(body.position) > 0.3, key + " bewegt")
		await _use(body, body.global_position)
		_check(start.is_equal_approx(body.position), key + " zurück")

	_player.position = Vector3(2.4, 0, -0.9)
	var curtain := _room.get_node("Curtains")
	await _use(curtain, _room.get_node("CurtainLeft").position)
	_check(_room.get_node("WindowLight").light_energy < 0.2, "Vorhang verdunkelt das Fenster")
	await _use(curtain, _room.get_node("CurtainRight").position)
	_check(_room.get_node("WindowLight").light_energy > 1.4, "Vorhänge wieder offen")

	_player.position = Vector3(-1.0, 0, 1.2)
	for value in [1.0, 0.0]:
		await _use(_room.get_node("Carpet"), _room.get_node("Rug").position)
		var rolled: float = _room.get_node("Rug").get_instance_shader_parameter("rolled")
		_check(is_equal_approx(rolled, value), "Teppichstellung %s" % value)

	_player.position = Vector3(-3.42, 0, -0.85)
	await _cycle(_room.get_node("LampControl"), _room.get_node("Lamp/Light"))
	_player.position = Vector3(-1.11, 0, -1.25)
	await _cycle(_room.get_node("CeilingControl"), scene.get_node("CeilingLight"))
	print("Fehlgeschlagen: %d" % _failures)
	quit(1 if _failures else 0)


func _cycle(target: Node3D, light: Light3D) -> void:
	var full := light.light_energy
	for power in [0.45, 0.0, 1.0]:
		await _use(target, target.position)
		_check(is_equal_approx(light.light_energy, full * power), "%s Stufe %s" % [target.name, power])


func _use(target: Node, point: Vector3) -> void:
	_player.get_node("Head").look_at(point)
	for i in 5:
		await physics_frame
	var hit: Node = _player.get_node("Head/InteractionRay").get_collider()
	_check(hit == target, "%s im Blick, getroffen %s" % [target.name, hit.name if hit else "-"])
	if hit != target:
		return
	var before: String = target.prompt
	for pressed in [true, false]:
		var event: InputEventKey = InputMap.action_get_events("interact")[0].duplicate()
		event.pressed = pressed
		Input.parse_input_event(event)
		await process_frame
	await create_timer(0.9 if target.name in ["Carpet", "Curtains"] else 0.5).timeout
	_check(before != target.prompt, "E ändert die Aktion")


func _check(ok: bool, what: String) -> void:
	if not ok:
		print("FEHLER  " + what)
		_failures += 1
