extends SceneTree
## Prüft die Hinweise über den Blickstrahl und die echte Tastenbelegung.

var _failures := 0


func _initialize() -> void:
	create_timer(20.0).timeout.connect(func() -> void: quit(1))
	_run()


func _run() -> void:
	await process_frame
	var scene: Node = load("res://game/crime_scene/crime_scene.tscn").instantiate()
	root.add_child(scene)
	var player: Player = scene.get_node("Players/1")
	var head: Node3D = player.get_node("Head")
	var prompt: Label = scene.get_node("Hud/Prompt")
	var clues := scene.get_node("Clues")
	_check(clues.get_child_count() == 3, "Drei Hinweise im Raum")
	for clue: Clue in clues.get_children():
		var panel: Control = clue.get_node("Overlay/Panel")
		var label: Label = panel.get_node("Text")
		player.position = Vector3(clue.position.x, 0, clue.position.z + 1.65)
		if clue.name == "Book":
			player.position = Vector3(1.8, 0, clue.position.z)
		head.look_at(clue.global_position)
		await _frames()
		_check(not panel.visible and prompt.text == clue.prompt, clue.name + " im Blick")
		await _tap()
		_check(panel.visible and not clue.description.is_empty()
			and label.text.contains(clue.description), clue.name + " untersucht")
		head.rotation = Vector3(0.6, 0, 0)
		await _frames()
		_check(panel.visible and prompt.text.is_empty(), "Text bleibt beim Wegschauen")
		await _tap()
		_check(not panel.visible, "E schließt den Text")
	print("Fehlgeschlagen: %d" % _failures)
	quit(1 if _failures else 0)


func _frames() -> void:
	for i in 5:
		await physics_frame
	await process_frame


func _tap() -> void:
	for pressed in [true, false]:
		var event: InputEventKey = InputMap.action_get_events("interact")[0].duplicate()
		event.pressed = pressed
		Input.parse_input_event(event)
		await _frames()


func _check(ok: bool, what: String) -> void:
	print("%s  %s" % ["OK    " if ok else "FEHLER", what])
	if not ok:
		_failures += 1
