extends Node3D
## Der Host entscheidet über die Stellung der Möbel. Beide Rechner animieren lokal.

const Target = preload("res://game/crime_scene/furniture_target.gd")
const HOST := 1
const BRIGHTNESS := [1.0, 0.45, 0.0]

var _states := {}
var _targets := {}
var _animations := {}
var _guest := 0


func _register(key: String, labels: Array, animate: Callable) -> Target:
	var target := Target.new()
	target.name = key
	add_child(target)
	_targets[key] = {"body": target, "labels": labels, "animate": animate}
	_states[key] = 0
	target.prompt = "[E] " + labels[0]
	target.used.connect(_use.bind(key))
	return target


func _use(key: String) -> void:
	if multiplayer.is_server():
		_request(key)
	else:
		_request.rpc_id(HOST, key)


@rpc("any_peer", "reliable")
func _request(key: String) -> void:
	if not multiplayer.is_server() or not _states.has(key):
		return
	var next: int = (_states[key] + 1) % _targets[key].labels.size()
	_apply(key, next)
	if _guest:
		_apply.rpc_id(_guest, key, next)


@rpc("authority", "reliable")
func _apply(key: String, index: int, instant := false) -> void:
	var item: Dictionary = _targets[key]
	_states[key] = index
	item.body.prompt = "[E] " + item.labels[index]
	if _animations.has(key):
		_animations[key].kill()
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	_animations[key] = tween
	item.animate.call(tween, index)
	if instant:
		tween.custom_step(2.0)


@rpc("any_peer", "reliable")
func _sync() -> void:
	if not multiplayer.is_server():
		return
	_guest = multiplayer.get_remote_sender_id()
	for key in _states:
		_apply.rpc_id(_guest, key, _states[key], true)


func _disconnect_peer(id: int) -> void:
	if id == _guest:
		_guest = 0


func _ready() -> void:
	for i in 2:
		_drawer($Table, i, false)
		_pillow(i)
	for i in 3:
		_drawer($Sideboard, i, true)
	_curtains()
	_rug()
	_lights()
	multiplayer.peer_disconnected.connect(_disconnect_peer)
	if not multiplayer.is_server():
		_sync.rpc_id(HOST)


func _drawer(unit: StaticBody3D, i: int, large: bool) -> void:
	var key := ("CabinetDrawer" if large else "DeskDrawer") + str(i)
	var front: MeshInstance3D = unit.get_node(("Door" if large else "Drawer") + str(i))
	var start := unit.position + front.position
	var direction := Vector3.LEFT if large else Vector3.BACK
	var travel := 0.46 if large else 0.36
	var target := _register(key, ["Schublade öffnen", "Schublade schließen"],
		_slide.bind(key, start, direction * travel))
	target.position = start
	# Beide Schubladentypen öffnen entlang ihrer lokalen Z-Achse.
	if large:
		target.rotation.y = -PI / 2
	var parts := ["Door%d", "Handle%d", "Mount%d_0", "Mount%d_2"] if large else ["Drawer%d", "Knob%d"]
	for part in parts:
		unit.get_node(part % i).reparent(target)
	var width := 0.71 if large else 0.54
	var height := 0.55 if large else 0.085
	target.add_box(Vector3(width + 0.04, height + 0.04, travel + 0.1),
		Vector3(0, 0, 0.05 - travel / 2))
	# Offener Kasten hinter der Front.
	var depth := travel + 0.055
	var wood: Mesh = $Table/Top.mesh
	_board(target, wood, Vector3(0, -height / 2, -depth / 2), Vector3(width, 0.014, depth))
	for side in [-1, 1]:
		_board(target, wood, Vector3(side * (width / 2 - 0.01), 0, -depth / 2),
			Vector3(0.018, height, depth))


func _board(parent: Node3D, wood: Mesh, center: Vector3, size: Vector3) -> void:
	var board := MeshInstance3D.new()
	board.mesh = wood
	board.position = center
	board.scale = size
	parent.add_child(board)


func _slide(tween: Tween, index: int, key: String, start: Vector3, delta: Vector3) -> void:
	tween.tween_property(_targets[key].body, "position", start + delta * index, 0.42)


func _pillow(i: int) -> void:
	var pillow: MeshInstance3D = $Sofa.get_node("Pillow%d" % i)
	var start: Vector3 = $Sofa.position + pillow.position
	var key := "Cushion%d" % i
	var shift := Vector3(0.61 if i == 0 else -0.61, 0, 0)
	var target := _register(key, ["Polster verschieben", "Polster zurücklegen"],
		_slide.bind(key, start, shift))
	target.position = start
	target.add_box(Vector3(0.42, 0.43, 0.28))
	pillow.reparent(target)


func _curtains() -> void:
	var curtains := _register("Curtains", ["Vorhänge zuziehen", "Vorhänge öffnen"], _draw)
	for panel in [$CurtainLeft, $CurtainRight]:
		curtains.add_box(Vector3(0.48, 2.55, 0.14), panel.position)


func _draw(tween: Tween, index: int) -> void:
	var width := 0.48 if index == 0 else 1.205
	var panels := [$CurtainLeft, $CurtainRight]
	for i in 2:
		var x := 2.41 + (-1 if i == 0 else 1) * (1.18 - width / 2)
		var hit: CollisionShape3D = $Curtains.get_child(i)
		tween.tween_property(panels[i], "position:x", x, 0.8)
		tween.tween_property(panels[i], "scale:x", width / 0.48, 0.8)
		tween.tween_property(hit, "position:x", x, 0.8)
		tween.tween_property(hit.shape, "size:x", width, 0.8)
	tween.tween_property($WindowLight, "light_energy", 1.45 if index == 0 else 0.15, 0.8)


func _rug() -> void:
	var carpet := _register("Carpet", ["Teppich aufrollen", "Teppich ausrollen"], _roll)
	carpet.position = $Rug.position
	carpet.add_box(Vector3(2.48, 0.035, 2.94))
	# Auch die hochstehende Kante muss der Blickstrahl treffen.
	carpet.add_box(Vector3(2.48, 0.01, 0.16), Vector3(0, 0, 1.39))


func _roll(tween: Tween, index: int) -> void:
	var hit: CollisionShape3D = $Carpet.get_child(0)
	var rim: CollisionShape3D = $Carpet.get_child(1)
	tween.tween_property(rim.shape, "size:y", 0.01 + 0.16 * index, 0.75)
	tween.tween_property(rim, "position", Vector3(0, 0.085 * index, 1.39 - 0.8 * index), 0.75)
	tween.tween_property($Rug, "instance_shader_parameters/rolled", float(index), 0.75)
	tween.tween_property(hit.shape, "size:z", 2.94 - 0.79 * index, 0.75)
	tween.tween_property(hit, "position:z", -0.395 * index, 0.75)


func _lights() -> void:
	var lamp := _register("LampControl", ["Stehlampe dimmen", "Stehlampe ausschalten",
		"Stehlampe einschalten"], _dim_lamp)
	lamp.position = $Lamp.position + $Lamp/Shade.position
	lamp.add_box(Vector3(0.58, 0.5, 0.58))
	var ceiling := _register("CeilingControl", ["Deckenlicht dimmen", "Deckenlicht ausschalten",
		"Deckenlicht einschalten"], _dim_ceiling)
	ceiling.position = $Switch.position
	ceiling.add_box(Vector3(0.2, 0.24, 0.09))


func _dim_lamp(tween: Tween, index: int) -> void:
	var power: float = BRIGHTNESS[index]
	tween.tween_property($Lamp/Light, "light_energy", 0.8 * power, 0.22)
	tween.tween_property($Lamp/Downlight, "light_energy", 1.45 * power, 0.22)
	tween.tween_property($Lamp/Uplight, "light_energy", 1.5 * power, 0.22)
	tween.tween_property($Lamp/Shade, "instance_shader_parameters/power", power, 0.22)


func _dim_ceiling(tween: Tween, index: int) -> void:
	tween.tween_property($"../../CeilingLight", "light_energy", 1.12 * BRIGHTNESS[index], 0.22)
	tween.tween_property($Rocker, "rotation:x", (index - 1) * 0.2, 0.22)
