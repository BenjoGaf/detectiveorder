class_name Hud
extends CanvasLayer
## Fadenkreuz, Hinweistext, Verbindungsstatus und Weg zurück ins Menü.

@onready var _prompt: Label = $Prompt
@onready var _status: Label = $Status
@onready var _leave: Button = $Leave


func _ready() -> void:
	_leave.pressed.connect(Network.leave)


func _process(_delta: float) -> void:
	_leave.visible = Input.mouse_mode != Input.MOUSE_MODE_CAPTURED


func show_crosshair(shown: bool) -> void:
	$Crosshair.visible = shown


func show_prompt(text: String) -> void:
	_prompt.text = text


func show_status(text: String) -> void:
	_status.text = text
