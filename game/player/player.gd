class_name Player
extends CharacterBody3D
## Ego-Steuerung: laufen, umsehen und Dinge vor sich benutzen.
## Der Spieler des Partners wird nur angezeigt und folgt den empfangenen Bewegungen.

## Meldet den Hinweistext des angesehenen Objekts, leer wenn nichts da ist.
signal prompt_changed(text: String)

const SPEED := 3.0
const ACCELERATION := 18.0
const MOUSE_SENSITIVITY := 0.0025
const MAX_PITCH := deg_to_rad(85.0)
## Wie schnell der Partner zur empfangenen Position gleitet.
const REMOTE_SMOOTHING := 15.0

## Während einer Rückblende auf false: keine Bewegung, kein Umsehen, kein Benutzen.
var controls_enabled := true:
	set(value):
		controls_enabled = value
		_update_target()

## Netzwerk-ID des Partners, 0 solange keiner bereit ist.
var partner_id := 0

var _is_local := true
var _remote_position := Vector3.ZERO
var _remote_yaw := 0.0
var _remote_pitch := 0.0
var _target: Node = null
var _prompt := ""

@onready var _head: Node3D = $Head
@onready var _ray: RayCast3D = $Head/InteractionRay


func _ready() -> void:
	_is_local = is_multiplayer_authority()
	_remote_position = position
	set_process_unhandled_input(_is_local)
	if not _is_local:
		collision_layer = 0
		_ray.enabled = false
		return
	$Body.hide()
	$Head/HeadMesh.hide()
	activate_camera()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("release_mouse"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif not controls_enabled:
		return
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		look(event.relative)
	elif event.is_action_pressed("interact") and _target:
		get_viewport().set_input_as_handled()
		_target.interact()


func _physics_process(delta: float) -> void:
	if not _is_local:
		_follow_partner(delta)
		return
	var input := Vector2.ZERO
	if controls_enabled:
		input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := global_basis * Vector3(input.x, 0.0, input.y)
	velocity.x = move_toward(velocity.x, direction.x * SPEED, ACCELERATION * delta)
	velocity.z = move_toward(velocity.z, direction.z * SPEED, ACCELERATION * delta)
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	_update_target()
	if partner_id in multiplayer.get_peers():
		_receive_state.rpc_id(partner_id, position, rotation.y, _head.rotation.x)


@rpc("authority", "unreliable_ordered")
func _receive_state(new_position: Vector3, yaw: float, pitch: float) -> void:
	_remote_position = new_position
	_remote_yaw = yaw
	_remote_pitch = pitch


func _follow_partner(delta: float) -> void:
	var weight := 1.0 - exp(-REMOTE_SMOOTHING * delta)
	position = position.lerp(_remote_position, weight)
	rotation.y = lerp_angle(rotation.y, _remote_yaw, weight)
	_head.rotation.x = lerp_angle(_head.rotation.x, _remote_pitch, weight)


func activate_camera() -> void:
	$Head/Camera.make_current()


func look(relative: Vector2) -> void:
	rotate_y(-relative.x * MOUSE_SENSITIVITY)
	_head.rotation.x = clampf(
		_head.rotation.x - relative.y * MOUSE_SENSITIVITY, -MAX_PITCH, MAX_PITCH
	)


## Benutzbar ist jedes Objekt auf Ebene 2 mit `prompt` und `interact()`.
func _update_target() -> void:
	if not is_node_ready():
		return
	var hit := _ray.get_collider() as Node
	_target = hit if controls_enabled and hit and hit.has_method("interact") else null
	var text: String = _target.prompt if _target else ""
	if text != _prompt:
		_prompt = text
		prompt_changed.emit(text)
