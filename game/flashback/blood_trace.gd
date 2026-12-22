class_name BloodTrace
extends StaticBody3D
## Blutspur am Tatort. Benutzen löst eine Rückblende aus.

signal activated

@export var prompt := "[E] Geschehen wiedererleben"


func interact() -> void:
	activated.emit()
