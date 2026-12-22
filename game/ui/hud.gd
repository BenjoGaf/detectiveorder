class_name Hud
extends CanvasLayer
## Fadenkreuz und Hinweistext.

@onready var _prompt: Label = $Prompt


func show_prompt(text: String) -> void:
	_prompt.text = text
