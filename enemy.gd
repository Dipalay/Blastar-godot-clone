extends Area2D
signal freighter_destroyed
func _ready(): add_to_group("freighters")
func _on_area_entered(a):
	if a.is_in_group("bullets"):
		a.queue_free(); freighter_destroyed.emit()
		$ColorRect.color = Color(1, 1, 1, 1)
		await get_tree().create_timer(0.1).timeout
		queue_free()
