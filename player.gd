extends CharacterBody2D
@export var speed_x = 400.0
@export var speed_y = 300.0
var in_status_beam = false
var beam_anchor_x = 0.0
var beam_dodge_offset = 18.0

func _ready(): $Hitbox.add_to_group("player_hitbox")

func _physics_process(d):
	var dy = int(Input.is_action_pressed("ui_down")) - int(Input.is_action_pressed("ui_up"))
	if in_status_beam:
		if Input.is_action_pressed("ui_left"): position.x = beam_anchor_x - beam_dodge_offset
		elif Input.is_action_pressed("ui_right"): position.x = beam_anchor_x + beam_dodge_offset
		else: position.x = beam_anchor_x
		velocity = Vector2(0, dy * speed_y)
	else:
		var dx = int(Input.is_action_pressed("ui_right")) - int(Input.is_action_pressed("ui_left"))
		velocity = Vector2(dx * speed_x, dy * speed_y)
	move_and_slide()
	var vp = get_viewport_rect()
	position.x = clamp(position.x, 25, vp.size.x - 25)
	position.y = clamp(position.y, 100, vp.size.y - 25)

func _process(_d):
	if Input.is_action_just_pressed("ui_accept") and not in_status_beam:
		get_parent().shoot_rocket()
