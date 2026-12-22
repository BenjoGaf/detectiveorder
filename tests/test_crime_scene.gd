extends SceneTree
## Spielt den Tatort automatisch durch.
## Start: godot --headless --path . -s tests/test_crime_scene.gd
## Mit `-- --shots=<Ordner>` und ohne --headless entstehen zusätzlich Bilder.

var _failures := 0


func _initialize() -> void:
	# Nach einem Skriptfehler endet _run() nie, deshalb ein Zeitlimit.
	create_timer(45.0).timeout.connect(func() -> void:
		print("FEHLER  Zeitlimit erreicht")
		quit(1)
	)
	_run()


func _run() -> void:
	await process_frame
	var scene: Node = load("res://game/crime_scene/crime_scene.tscn").instantiate()
	root.add_child(scene)
	var player: CharacterBody3D = scene.get_node("Players/1")
	var prompt: Label = scene.get_node("Hud/Prompt")
	var flashback: Node3D = scene.get_node("Flashback")
	await _frames(20)
	_check(player.is_on_floor(), "Spieler steht auf dem Boden")
	_check(prompt.text == "", "Ohne Blutspur im Blick kein Hinweis")
	_shot("1_raum")

	var start := player.position
	await _hold("move_forward", 40)
	_check(player.position.z < start.z - 1.0, "W läuft nach vorne")

	player.look(Vector2(0, 400))
	await _frames(5)
	_check(prompt.text != "", "Blutspur im Blick zeigt Hinweis")
	_shot("2_blutspur")

	await _tap("interact")
	_check(flashback.visible, "E startet die Rückblende")
	var before := player.position
	await _hold("move_back", 20)
	_check(player.position.distance_to(before) < 0.05, "In der Rückblende keine Bewegung")
	await flashback.finished
	await _frames(3)
	_check(not flashback.visible, "Die Rückblende endet von selbst")
	_check(player.get_node("Head/Camera").current, "Danach wieder die eigene Sicht")

	await _hold("move_back", 240)
	_check(player.position.z > 2.0 and player.position.z < 3.0, "Wand hält den Spieler auf")

	print("Fehlgeschlagen: %d" % _failures)
	quit(1 if _failures else 0)


func _check(ok: bool, what: String) -> void:
	print("%s  %s" % ["OK    " if ok else "FEHLER", what])
	if not ok:
		_failures += 1


func _frames(count: int) -> void:
	for i in count:
		await physics_frame
	await process_frame


func _hold(action: String, count: int) -> void:
	Input.action_press(action)
	await _frames(count)
	Input.action_release(action)
	await _frames(15)


func _tap(action: String) -> void:
	var event: InputEvent = InputMap.action_get_events(action)[0].duplicate()
	event.pressed = true
	Input.parse_input_event(event)
	await _frames(3)
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	await _frames(3)


func _shot(shot_name: String) -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			root.get_texture().get_image().save_png(
				arg.trim_prefix("--shots=").path_join(shot_name + ".png")
			)
