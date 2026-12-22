class_name Flashback
extends Node3D
## Rückblende: Der Mord läuft ab, gesehen durch die Augen des Täters oder des Opfers.
## Auf beiden Rechnern läuft derselbe Ablauf, nur Kamera und Texte unterscheiden sich.
## Ablauf und Texte sind Platzhalter, bis die Story feststeht.

## Der Moment der Tat, ab hier gibt es Blut.
signal victim_struck
signal finished

enum Role { KILLER, VICTIM }

const DURATION := 10.0
const TINT := 0.15

const ROLE_NAMES := {
	Role.KILLER: "Du bist der Täter",
	Role.VICTIM: "Du bist das Opfer",
}
## Zeitpunkt in Sekunden und Text, je nach Rolle.
const CAPTIONS := {
	Role.KILLER: {
		1.0: "Da steht jemand. Man hat dich noch nicht bemerkt.",
		3.2: "Dein Opfer dreht sich um.",
		6.2: "Nur weg hier.",
	},
	Role.VICTIM: {
		1.0: "Schritte hinter dir.",
		3.2: "Wer ist da?",
		5.6: "Du erkennst kein Gesicht.",
	},
}

var role := Role.KILLER

var _tween: Tween

@onready var _killer: Node3D = $Killer
@onready var _victim: Node3D = $Victim
@onready var _overlay: CanvasLayer = $Overlay
@onready var _tint: ColorRect = $Overlay/Tint
@onready var _fade: ColorRect = $Overlay/Fade
@onready var _caption: Label = $Overlay/Caption


## `at` ist die Stelle der Blutspur, dort fällt das Opfer.
func start(new_role: Role, at: Vector3) -> void:
	role = new_role
	global_position = at
	_prepare(_killer, Vector3(0, 0, 3.6), role == Role.KILLER)
	_prepare(_victim, Vector3(0, 0, 0.8), role == Role.VICTIM)
	$Overlay/Role.text = ROLE_NAMES[role]
	_caption.text = ""
	_tint.modulate.a = TINT
	_fade.modulate.a = 1.0
	show()
	_overlay.show()
	_play()


func _prepare(figure: Node3D, start_position: Vector3, is_own: bool) -> void:
	figure.position = start_position
	figure.rotation = Vector3.ZERO
	figure.get_node("Head").rotation = Vector3.ZERO
	figure.get_node("Body").visible = not is_own
	figure.get_node("Head/Mesh").visible = not is_own
	if is_own:
		figure.get_node("Head/Camera").make_current()


func _play() -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel()
	_animate(_fade, "modulate:a", 1.0, 0.0, 0.0, 0.8)

	# Der Täter nähert sich, das Opfer dreht sich um.
	_animate(_killer, "position:z", 3.6, 1.7, 0.5, 3.5)
	_animate(_victim, "rotation:y", 0.0, PI, 3.2, 0.8)

	# Der Angriff, das Opfer fällt nach hinten.
	_animate(_killer, "position:z", 1.7, 1.5, 4.4, 0.2)
	_animate(_tint, "modulate:a", 0.8, TINT, 4.6, 0.8)
	_animate(_victim, "rotation:x", 0.0, deg_to_rad(75.0), 4.7, 0.9)
	_animate(_victim, "position:y", 0.0, 0.28, 4.7, 0.9)
	_animate(_victim.get_node("Head"), "rotation:x", 0.0, -0.9, 5.2, 0.6)
	_tween.tween_callback(victim_struck.emit).set_delay(4.7)
	_animate(_killer.get_node("Head"), "rotation:x", 0.0, -0.7, 4.9, 0.7)

	# Der Täter flieht.
	_animate(_killer.get_node("Head"), "rotation:x", -0.7, 0.0, 6.2, 0.8)
	_animate(_killer, "rotation:y", 0.0, PI, 6.2, 1.0)
	_animate(_killer, "position:z", 1.5, 3.4, 7.2, 1.8)

	_animate(_fade, "modulate:a", 0.0, 1.0, DURATION - 0.9, 0.8)
	for time: float in CAPTIONS[role]:
		_tween.tween_callback(_caption.set_text.bind(CAPTIONS[role][time])).set_delay(time)
	_tween.tween_callback(_finish).set_delay(DURATION)


func _animate(
	object: Object, property: NodePath, from: float, to: float, delay: float, duration: float
) -> void:
	(
		_tween.tween_property(object, property, to, duration)
		.from(from)
		.set_delay(delay)
		.set_trans(Tween.TRANS_SINE)
	)


func _finish() -> void:
	hide()
	_overlay.hide()
	finished.emit()
