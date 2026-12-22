extends Node3D
## Verbindet Spieler, Blutspur, Rückblende und Anzeige am Tatort.
##
## Jeder Rechner legt zuerst nur den eigenen Spieler an. Der Partner kommt über
## _hello() dazu, sobald auch er den Tatort geladen hat. Erst danach werden
## Bewegungen verschickt, sonst gingen sie an einen Spieler, den es noch nicht gibt.

const PLAYER := preload("res://game/player/player.tscn")
const HOST_ID := 1

var _player: Player

@onready var _players: Node3D = $Players
@onready var _blood_trace: BloodTrace = $BloodTrace
@onready var _flashback: Flashback = $Flashback
@onready var _hud: Hud = $Hud


func _ready() -> void:
	_player = _add_player(multiplayer.get_unique_id())
	_player.prompt_changed.connect(_hud.show_prompt)
	_blood_trace.activated.connect(_on_blood_trace_activated)
	_flashback.victim_struck.connect(_blood_trace.show)
	_flashback.finished.connect(_on_flashback_finished)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	if not multiplayer.is_server():
		_hello.rpc_id(HOST_ID)
	elif Network.is_online():
		var addresses := " oder ".join(Network.local_addresses())
		_hud.show_status("Warte auf Partner. Deine Adresse im Heimnetz: " + addresses)


func _add_player(id: int) -> Player:
	var player: Player = PLAYER.instantiate()
	player.name = str(id)
	player.set_multiplayer_authority(id)
	player.position = Vector3(-0.6 if id == HOST_ID else 0.6, 0.0, 2.0)
	_players.add_child(player)
	return player


@rpc("any_peer", "reliable")
func _hello() -> void:
	var partner := multiplayer.get_remote_sender_id()
	if _players.has_node(str(partner)):
		return
	_add_player(partner)
	_hud.show_status("Partner verbunden")
	if multiplayer.is_server():
		_hello.rpc_id(partner)
	else:
		_player.partner_id = partner
		_partner_ready.rpc_id(partner)


@rpc("any_peer", "reliable")
func _partner_ready() -> void:
	_player.partner_id = multiplayer.get_remote_sender_id()


func _on_peer_disconnected(id: int) -> void:
	_player.partner_id = 0
	var partner := _players.get_node_or_null(str(id))
	if partner:
		_players.remove_child(partner)
		partner.queue_free()
	_hud.show_status("Partner hat das Spiel verlassen")


## Nur der Host startet Rückblenden, damit nie zwei gleichzeitig beginnen.
func _on_blood_trace_activated() -> void:
	if multiplayer.is_server():
		_request_flashback()
	else:
		_request_flashback.rpc_id(HOST_ID)


## Lost die Rollen aus. Der Partner bekommt immer die andere.
@rpc("any_peer", "reliable")
func _request_flashback() -> void:
	if not multiplayer.is_server() or _flashback.visible:
		return
	var roles := [Flashback.Role.KILLER, Flashback.Role.VICTIM]
	roles.shuffle()
	if _player.partner_id != 0:
		_start_flashback.rpc_id(_player.partner_id, roles[1])
	_start_flashback(roles[0])


@rpc("authority", "reliable")
func _start_flashback(role: Flashback.Role) -> void:
	_player.controls_enabled = false
	_players.hide()
	_blood_trace.hide()
	_hud.show_crosshair(false)
	_flashback.start(role, _blood_trace.global_position)


func _on_flashback_finished() -> void:
	_players.show()
	_hud.show_crosshair(true)
	_player.activate_camera()
	_player.controls_enabled = true
