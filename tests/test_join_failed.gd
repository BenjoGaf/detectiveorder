extends SceneTree
## Prüft das Menü, wenn unter der Adresse kein Host antwortet.
## Start: godot --headless --path . -s tests/test_join_failed.gd

var _failures := 0


func _initialize() -> void:
	# Nach einem Skriptfehler endet _run() nie, deshalb ein Zeitlimit.
	create_timer(30.0).timeout.connect(func() -> void:
		print("FEHLER  Zeitlimit erreicht")
		quit(1)
	)
	_run()


func _run() -> void:
	await process_frame
	change_scene_to_file("res://game/ui/main_menu.tscn")
	await create_timer(0.3).timeout
	var join: Button = current_scene.get_node("%Join")
	var message: Label = current_scene.get_node("%Message")
	join.pressed.emit()
	_check(message.text != "" and not join.disabled, "Ohne Adresse kommt ein Hinweis")

	# 127.0.0.2 statt 127.0.0.1, damit ein gleichzeitig laufender Host nicht antwortet.
	current_scene.get_node("%Address").text = "127.0.0.2"
	join.pressed.emit()
	_check(join.disabled, "Beim Verbinden sind die Knöpfe gesperrt")
	await root.get_node("Network").join_failed
	await process_frame
	_check(message.text.begins_with("Keine Verbindung"), "Fehlschlag wird gemeldet")
	_check(not join.disabled, "Danach geht ein neuer Versuch")
	print("Fehlgeschlagen: %d" % _failures)
	quit(1 if _failures else 0)


func _check(ok: bool, what: String) -> void:
	print("%s  %s" % ["OK    " if ok else "FEHLER", what])
	if not ok:
		_failures += 1
