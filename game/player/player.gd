class_name Player
extends CharacterBody3D
## Ego-Steuerung: laufen, umsehen und Dinge vor sich benutzen.

## Meldet den Hinweistext des angesehenen Objekts, leer wenn nichts da ist.
signal prompt_changed(text: String)

const SPEED := 3.0
const ACCELERATION := 18.0
const MOUSE_SENSITIVITY := 0.0025
const MAX_PITCH := deg_to_rad(85.0)

## Während einer Rückblende auf false: keine Bewegung, kein Umsehen, kein Benutzen.
var controls_enabled := true:
	set(value):
		controls_enabled = value
		_update_target()

var _target: Node = null
var _prompt := ""

@onready var _head: Node3D = $Head
@onready var _ray: RayCast3D = $Head/InteractionRay


func _ready() -> void:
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
