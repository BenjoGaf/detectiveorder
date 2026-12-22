class_name Clue
extends StaticBody3D
## Der Untersuchungstext bleibt auch beim Wegschauen offen.

@export var prompt := "[E] Untersuchen"
@export var description: String

@onready var _panel: PanelContainer = $Overlay/Panel


func _ready() -> void:
	set_process_input(false)


func interact() -> void:
	$Overlay/Panel/Text.text = description + "\n[E] Schließen"
	_panel.show()
	set_process_input(true)


func _input(event: InputEvent) -> void:
	# E vor dem Spieler abfangen, damit kein zweites Objekt aktiviert wird.
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_panel.hide()
		set_process_input(false)
