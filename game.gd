extends Node2D

enum S { TITLE, INSTRUCTIONS, PLAYING, GAME_OVER }

@export var bullet_scene: PackedScene
@export var freighter_scene: PackedScene
@export var status_beam_scene: PackedScene

var state = S.TITLE
var score = 0
var ships = 5
var freighter: Node = null
var beam: Node = null
var p: CharacterBody2D
var fspd = 180.0

@onready var sl: Label = $UI/ScoreLabel
@onready var hl: Label = $UI/ShipsLabel
@onready var ct: Label = $UI/CenterText
@onready var st: Label = $UI/SubText
@onready var bt: Label = $UI/StatusBeamText


func _ready():
	p = $Player
	_set_player(false)
	show_title()


func _process(d):
	var space = Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("ui_select")

	match state:
		S.TITLE:
			if space:
				show_instructions()

		S.INSTRUCTIONS:
			if space:
				start_game()

		S.PLAYING:
			_update(d)

		S.GAME_OVER:
			if space:
				show_title()


func _set_player(on: bool, pos := Vector2.ZERO):
	p.visible = on
	p.set_process(on)
	p.set_physics_process(on)

	if on:
		p.position = pos
		p.in_status_beam = false


func _hud():
	sl.text = "SCORE " + str(score)
	hl.text = "SHIPS " + str(ships)


func _cleanup():
	if freighter and is_instance_valid(freighter):
		freighter.queue_free()
		freighter = null

	_clear_beam()

	for c in get_children():
		if c.is_in_group("bullets"):
			c.queue_free()


func _clear_beam():
	if beam and is_instance_valid(beam):
		beam.queue_free()
		beam = null


func show_title():
	state = S.TITLE
	score = 0
	ships = 5

	_cleanup()
	_set_player(false)
	_hud()

	sl.visible = false
	hl.visible = false
	bt.visible = false

	ct.text = "BLASTAR"
	ct.visible = true

	st.text = "BY E.R.MUSK\n\nPRESS SPACE TO START"
	st.visible = true


func show_instructions():
	state = S.INSTRUCTIONS

	ct.text = "MISSION"

	st.text = "USE ARROW KEYS FOR CONTROL\nAND SPACE BAR TO SHOOT\n\nDESTROY ALIEN FREIGHTER\nCARRYING DEADLY HYDROGEN BOMBS\nAND STATUS BEAM MACHINES\n\nPRESS SPACE TO BEGIN"


func start_game():
	state = S.PLAYING
	score = 0
	ships = 5

	ct.visible = false
	st.visible = false
	bt.visible = false

	sl.visible = true
	hl.visible = true

	_hud()

	_set_player(true, Vector2(576, 500))
	_spawn()


func show_game_over():
	state = S.GAME_OVER

	_cleanup()
	_set_player(false)

	bt.visible = false
	st.visible = false

	ct.text = "BLASTAR\n\nFLEET DESTROYED\n\nFINAL SCORE: " + str(score) + "\n\nPRESS SPACE FOR ANOTHER GAME"
	ct.visible = true


func _spawn():
	if freighter and is_instance_valid(freighter):
		freighter.queue_free()

	freighter = freighter_scene.instantiate()
	freighter.position = Vector2(50, 40 + randi_range(0, 180))
	freighter.freighter_destroyed.connect(_on_kill)

	add_child(freighter)


func _update(d):
	if state != S.PLAYING or not freighter or not is_instance_valid(freighter):
		return

	if beam and is_instance_valid(beam):
		return

	if abs(freighter.position.x - p.position.x) < 5:
		_fire_beam()
		return

	freighter.position.x += fspd * d

	if freighter.position.x > 1100:
		freighter.position.x = 50


func _fire_beam():
	if beam and is_instance_valid(beam):
		return

	bt.visible = true
	
	clean_bullets()

	p.beam_anchor_x = freighter.position.x
	p.in_status_beam = true

	beam = status_beam_scene.instantiate()
	beam.position = Vector2(freighter.position.x, freighter.position.y + 20)

	beam.beam_missed.connect(_on_miss)
	beam.beam_hit_player.connect(_on_hit)

	add_child(beam)


func clean_bullets():
	for c in get_children():
		if c.is_in_group("bullets"):
			c.queue_free()

func _end_beam():
	bt.visible = false
	p.in_status_beam = false
	_clear_beam()


func _on_miss():
	_end_beam()


func _on_hit():
	_end_beam()
	_lose()


func _on_kill():
	score += 80
	_hud()
	_end_beam()
	freighter = null

	await get_tree().create_timer(0.5).timeout

	if state == S.PLAYING:
		_spawn()


func _lose():
	ships -= 1
	_hud()

	if ships <= 0:
		show_game_over()
		return

	if freighter and is_instance_valid(freighter):
		freighter.queue_free()
		freighter = null

	_set_player(false)

	await get_tree().create_timer(1.0).timeout

	if state == S.PLAYING:
		_set_player(true, Vector2(576, 500))
		_spawn()


func shoot_rocket():
	if state != S.PLAYING:
		return
	
	clean_bullets()
	
	var r = bullet_scene.instantiate()
	r.global_position = p.global_position + Vector2(0, -25)

	add_child(r)
