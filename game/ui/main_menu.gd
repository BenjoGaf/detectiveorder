extends Control
## Startmenü: hosten, beitreten oder allein ausprobieren.

@onready var _address: LineEdit = %Address
@onready var _message: Label = %Message
@onready var _buttons: Array[Button] = [%Host, %Join, %Alone]


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_message.text = Network.menu_message
	Network.menu_message = ""
	Network.join_failed.connect(_on_join_failed)
	%Host.pressed.connect(_on_host_pressed)
	%Join.pressed.connect(_on_join_pressed)
	%Alone.pressed.connect(Network.play_alone)
	_address.text_submitted.connect(func(_text: String) -> void: _on_join_pressed())


func _on_host_pressed() -> void:
	if Network.host() != OK:
		_message.text = "Hosten geht nicht. Läuft das Spiel hier schon als Host?"


func _on_join_pressed() -> void:
	if %Join.disabled:
		return
	var address := _address.text.strip_edges()
	if address.is_empty():
		_message.text = "Bitte die Adresse des Hosts eingeben."
	elif Network.join(address) != OK:
		_message.text = "Diese Adresse ist ungültig."
	else:
		_message.text = "Verbinde …"
		_set_busy(true)


func _on_join_failed(text: String) -> void:
	_message.text = text
	_set_busy(false)


func _set_busy(busy: bool) -> void:
	for button in _buttons:
		button.disabled = busy
