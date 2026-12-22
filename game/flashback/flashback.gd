class_name Flashback
extends CanvasLayer
## Platzhalter für die Rückblende. Hier kommen später die Sicht des Täters
## und die Sicht des Opfers hinein.

signal finished


func _ready() -> void:
	hide()


func start() -> void:
	show()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		hide()
		finished.emit()
