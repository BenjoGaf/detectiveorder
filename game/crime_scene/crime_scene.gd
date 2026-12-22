extends Node3D
## Verbindet Spieler, Blutspur, Rückblende und Anzeige am Tatort.

@onready var _player: Player = $Player
@onready var _blood_trace: BloodTrace = $BloodTrace
@onready var _flashback: Flashback = $Flashback
@onready var _hud: Hud = $Hud


func _ready() -> void:
	_player.prompt_changed.connect(_hud.show_prompt)
	_blood_trace.activated.connect(_on_blood_trace_activated)
	_flashback.finished.connect(_on_flashback_finished)


func _on_blood_trace_activated() -> void:
	_player.controls_enabled = false
	_flashback.start()


func _on_flashback_finished() -> void:
	_player.controls_enabled = true
