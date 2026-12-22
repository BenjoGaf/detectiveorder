extends SceneTree
## Startet zwei Spiele auf diesem Rechner und verbindet sie miteinander.
## Start: godot --headless --path . -s tests/test_multiplayer.gd
## Mit `-- --shots=<Ordner>` und ohne --headless entstehen zusätzlich Bilder.

const TIMEOUT := 15.0
## Hier hinterlegt der Gast seine Rolle, damit der Host sie vergleichen kann.
const ROLE_FILE := "user://test_multiplayer_role.txt"

var _failures := 0
var _role := "Host"
var _network: Node


func _initialize() -> void:
	# Nach einem Skriptfehler endet _run() nie, deshalb ein Zeitlimit.
	create_timer(58.0).timeout.connect(func() -> void:
		print("FEHLER  Zeitlimit erreicht")
		quit(1)
	)
	_run()


func _run() -> void:
	await process_frame
	_network = root.get_node("Network")
	if "--client" in OS.get_cmdline_user_args():
		_role = "Gast"
		await _run_client()
	else:
		await _run_host()
	quit(1 if _failures else 0)


func _run_host() -> void:
	change_scene_to_file("res://game/ui/main_menu.tscn")
	await _seconds(0.3)
	_shot("1_menue")
	_check(_network.host("127.0.0.1") == OK, "Hosten klappt")
	await _until(func() -> bool: return _players().size() == 1, "Host am Tatort")
	current_scene.get_node("Room/Furniture/DeskDrawer0").interact()
	var client := OS.create_process(OS.get_executable_path(), [
		"--headless", "--path", ProjectSettings.globalize_path("res://"),
		"-s", "tests/test_multiplayer.gd", "--", "--client",
	])
	await _until(func() -> bool: return _players().size() == 2, "Gast erscheint")
	await _until(func() -> bool: return current_scene.get_node("Room/Furniture/Cushion0").position.x > -0.5,
		"Host sieht das vom Gast verschobene Polster")
	if _failures:
		OS.kill(client)
		return
	_me().look(Vector2(628, 0))
	await _seconds(0.3)
	_shot("2_partner")
	_me().look(Vector2(-628, 0))
	await _walk("move_forward")
	await _until(func() -> bool: return _partner() and _partner().position.x > 1.2,
		"Host sieht, wie der Gast läuft")
	await _until(func() -> bool: return _flashback().visible,
		"Gast löst die Rückblende auch beim Host aus")
	var role: int = _flashback().role
	await _until(func() -> bool: return not _flashback().visible, "Rückblende endet beim Host")
	await _until(func() -> bool: return _players().size() == 1, "Gast verschwindet beim Verlassen")
	await _until(func() -> bool: return _players().size() == 2, "Gast kann wieder beitreten")
	await _seconds(0.5)
	_network.leave()
	await _until(func() -> bool: return not OS.is_process_running(client), "Gast ist fertig")
	if OS.is_process_running(client):
		OS.kill(client)
	else:
		_check(OS.get_process_exit_code(client) == 0, "Alle Prüfungen beim Gast bestanden")
	_check(FileAccess.get_file_as_string(ROLE_FILE) == str(1 - role),
		"Host und Gast haben verschiedene Rollen")
	DirAccess.remove_absolute(ROLE_FILE)
	print("Fehlgeschlagen: %d" % _failures)


func _run_client() -> void:
	_check(_network.join("127.0.0.1") == OK, "Beitreten startet")
	await _until(func() -> bool: return _players().size() == 2, "Host erscheint")
	await _until(func() -> bool: return current_scene.get_node("Room/Furniture/DeskDrawer0").position.z > -1.3,
		"Gast sieht die vorher geöffnete Schublade")
	current_scene.get_node("Room/Furniture/Cushion0").interact()
	await _until(func() -> bool: return _partner() and _partner().position.z < 1.4,
		"Gast sieht, wie der Host läuft")
	await _walk("move_right")
	await _seconds(0.5)
	current_scene.get_node("BloodTrace").interact()
	await _until(func() -> bool: return _flashback().visible, "Rückblende startet beim Gast")
	var file := FileAccess.open(ROLE_FILE, FileAccess.WRITE)
	file.store_string(str(_flashback().role))
	file.close()
	await _until(func() -> bool: return not _flashback().visible, "Rückblende endet beim Gast")
	await _seconds(0.5)
	_network.leave()
	await _seconds(0.5)
	_check(_network.join("127.0.0.1") == OK, "Zweites Beitreten startet")
	await _until(func() -> bool: return _players().size() == 2, "Host erscheint wieder")
	await _until(func() -> bool: return current_scene.get_node("Room/Furniture/Cushion0").position.x > -0.5,
		"Polster bleibt nach erneutem Beitritt verschoben")
	await _until(func() -> bool: return current_scene and current_scene.name == "MainMenu",
		"Gast landet im Menü, wenn der Host geht")
	if current_scene and current_scene.name == "MainMenu":
		_check(current_scene.get_node("%Message").text != "", "Das Menü nennt den Grund")


func _players() -> Array[Node]:
	if current_scene and current_scene.has_node("Players"):
		return current_scene.get_node("Players").get_children()
	return []


func _flashback() -> Node:
	return current_scene.get_node("Flashback")


func _me() -> Node:
	return _find_player(true)


func _partner() -> Node:
	return _find_player(false)


func _find_player(own: bool) -> Node:
	for player in _players():
		if (player.name == str(root.multiplayer.get_unique_id())) == own:
			return player
	return null


func _walk(action: String) -> void:
	Input.action_press(action)
	await _seconds(0.6)
	Input.action_release(action)


func _seconds(time: float) -> void:
	await create_timer(time).timeout


func _until(condition: Callable, what: String) -> void:
	var end := Time.get_ticks_msec() + int(TIMEOUT * 1000)
	while Time.get_ticks_msec() < end:
		if condition.call():
			_check(true, what)
			return
		await process_frame
	_check(false, what)


func _check(ok: bool, what: String) -> void:
	print("%s  %s: %s" % ["OK    " if ok else "FEHLER", _role, what])
	if not ok:
		_failures += 1


func _shot(shot_name: String) -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			root.get_texture().get_image().save_png(
				arg.trim_prefix("--shots=").path_join(shot_name + ".png")
			)
