extends Area2D
@export var speed = 700
func _ready(): add_to_group("bullets")
func _process(d):
	position.y -= speed * d
	if position.y < -20: queue_free()
