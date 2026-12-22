extends SceneTree
## Prüft die Rückblende aus beiden Sichten.
## Start: godot --headless --path . -s tests/test_flashback.gd
## Mit `-- --shots=<Ordner>` und ohne --headless entstehen zusätzlich Bilder.

var _failures := 0


func _initialize() -> void:
	# Nach einem Skriptfehler endet _run() nie, deshalb ein Zeitlimit.
	create_timer(40.0).timeout.connect(func() -> void:
		print("FEHLER  Zeitlimit erreicht")
		quit(1)
	)
	_run()


func _run() -> void:
	await process_frame
	change_scene_to_file("res://game/crime_scene/crime_scene.tscn")
	await create_timer(0.3).timeout
	await _play(0, "Täter", "Killer", "Victim")
	await _play(1, "Opfer", "Victim", "Killer")
	print("Fehlgeschlagen: %d" % _failures)
	quit(1 if _failures else 0)


func _play(role: int, label: String, own: String, other: String) -> void:
	var flashback: Node3D = current_scene.get_node("Flashback")
	current_scene._start_flashback(role)
	await create_timer(2.5).timeout
	_check(flashback.get_node(own + "/Head/Camera").current, label + ": eigene Sicht")
	_check(not flashback.get_node(own + "/Body").visible, label + ": eigener Körper verdeckt nichts")
	_check(flashback.get_node(other + "/Body").visible, label + ": die andere Figur ist da")
	_check(not current_scene.get_node("BloodTrace").visible, label + ": vor der Tat kein Blut")
	_shot(label.to_lower() + "_1")
	await create_timer(1.7).timeout
	_shot(label.to_lower() + "_2")
	await create_timer(1.6).timeout
	_check(flashback.get_node("Victim").rotation.x > 1.2, label + ": das Opfer ist gefallen")
	_check(current_scene.get_node("BloodTrace").visible, label + ": danach ist Blut da")
	_shot(label.to_lower() + "_3")
	await flashback.finished
	await process_frame
	_check(current_scene.get_node("Players/1/Head/Camera").current, label + ": danach zurück am Tatort")
	_check(current_scene.get_node("Players").visible, label + ": Spieler wieder sichtbar")


func _check(ok: bool, what: String) -> void:
	print("%s  %s" % ["OK    " if ok else "FEHLER", what])
	if not ok:
		_failures += 1


func _shot(shot_name: String) -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			root.get_texture().get_image().save_png(
				arg.trim_prefix("--shots=").path_join(shot_name + ".png")
			)
