extends StaticBody3D
## Eigene Trefferfläche, die beim Öffnen mit dem Möbelstück mitwandert.

signal used

var prompt: String


func _init() -> void:
	collision_layer = 2
	collision_mask = 0


func add_box(size: Vector3, center := Vector3.ZERO) -> CollisionShape3D:
	var box := BoxShape3D.new()
	box.size = size
	var hit := CollisionShape3D.new()
	hit.shape = box
	hit.position = center
	add_child(hit)
	return hit


func interact() -> void:
	used.emit()
