extends Node
## Baut die Verbindung zwischen den zwei Spielern auf (Autoload `Network`).
## Einer hostet, der andere tritt über die Adresse bei.

signal join_failed(message: String)

const PORT := 24565
const JOIN_TIMEOUT := 8.0
const MENU := "res://game/ui/main_menu.tscn"
const CRIME_SCENE := "res://game/crime_scene/crime_scene.tscn"

## Wird im Menü angezeigt, z. B. nach einem Verbindungsabbruch.
var menu_message := ""

var _joining := false
var _join_attempt := 0


func _ready() -> void:
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.connection_failed.connect(_fail_join, CONNECT_DEFERRED)
	multiplayer.server_disconnected.connect(
		leave.bind("Die Verbindung wurde getrennt."), CONNECT_DEFERRED
	)


func is_online() -> bool:
	return not multiplayer.multiplayer_peer is OfflineMultiplayerPeer


func host(bind_ip := "*") -> Error:
	var peer := ENetMultiplayerPeer.new()
	peer.set_bind_ip(bind_ip)
	var error := peer.create_server(PORT, 1)
	if error == OK:
		multiplayer.multiplayer_peer = peer
		get_tree().change_scene_to_file(CRIME_SCENE)
	return error


func join(address: String) -> Error:
	var peer := ENetMultiplayerPeer.new()
	var error := peer.create_client(address, PORT)
	if error != OK:
		return error
	multiplayer.multiplayer_peer = peer
	_joining = true
	_join_attempt += 1
	var attempt := _join_attempt
	get_tree().create_timer(JOIN_TIMEOUT).timeout.connect(
		func() -> void:
			if attempt == _join_attempt:
				_fail_join()
	)
	return OK


func play_alone() -> void:
	get_tree().change_scene_to_file(CRIME_SCENE)


func leave(message := "") -> void:
	_close()
	menu_message = message
	get_tree().change_scene_to_file(MENU)


## Adressen dieses Rechners im Heimnetz.
func local_addresses() -> PackedStringArray:
	var result := PackedStringArray()
	for address in IP.get_local_addresses():
		var parts := address.split(".")
		if parts.size() != 4:
			continue
		var second := int(parts[1])
		if (
			parts[0] == "10"
			or (parts[0] == "192" and second == 168)
			or (parts[0] == "172" and second >= 16 and second <= 31)
		):
			result.append(address)
	return result


func _on_connected() -> void:
	_joining = false
	get_tree().change_scene_to_file(CRIME_SCENE)


func _fail_join() -> void:
	if not _joining:
		return
	_close()
	join_failed.emit("Keine Verbindung. Stimmt die Adresse, und läuft das Spiel beim Host?")


func _close() -> void:
	_joining = false
	multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
