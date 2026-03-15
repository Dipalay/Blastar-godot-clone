extends Area2D
signal beam_missed
signal beam_hit_player
@export var speed = 300.0
func _ready(): add_to_group("status_beams")
func _process(d):
	position.y += speed * d
	if position.y > 700: beam_missed.emit()
func _on_area_entered(a):
	if a.is_in_group("player_hitbox"): beam_hit_player.emit()
