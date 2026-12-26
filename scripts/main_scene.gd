extends Node

const gifts_scene = preload("res://scenes/gifts.tscn")
const pipes_scene = preload("res://scenes/pipes.tscn")
const heal_scene = preload("res://scenes/heal.tscn")
const SPACING = 450.0
const SPAWN_AHEAD = 1500.0
const SPACING_HEAL = 9000.0
const GAP_Y_MIN = 205.0
const GAP_Y_MAX = 435.0

var heal_list = []
var gift_list = []
var next_heal_x = 4275.0
var next_gift_x = 675.0
var next_pipe_x = 900.0
var pipe_list = []
var score = 0
var lives = 1
var game_over = false
var can_restart = false

@onready var player = $Node2D/Player
@onready var borders = $Borders
@onready var lives_counter_label = $UI/LivesCounter
@onready var score_label = $UI/Scorelabel
@onready var high_score_label = $UI/HighScore
@onready var message_label = $UI/MessageLabel

func _ready() -> void:
	player.lost_life.connect(_on_player_lost_life)

func _process(_delta: float) -> void:
	if player.invincibility_frames != 0:
		player.invincibility_frames -= 1.0
	high_score_label.text = "High score: " + str(High_score.high_score)
	borders.position.x = player.position.x

	if player.started and not game_over:
		message_label.hide()
		
	while next_pipe_x < player.position.x + SPAWN_AHEAD:
		spawn_pipes(next_pipe_x)
		next_pipe_x += SPACING
		
	while next_gift_x < player.position.x + SPAWN_AHEAD:
		spawn_gifts(next_gift_x)
		next_gift_x += SPACING
		
	while next_heal_x < player.position.x + SPACING_HEAL:
		spawn_heal(next_heal_x)
		next_heal_x += SPACING_HEAL

	if pipe_list.size() > 0 and pipe_list[0].position.x < player.position.x - 1000.0:
		pipe_list.pop_front().queue_free()
		
	if gift_list.size() > 0 and gift_list[0].position.x < player.position.x - 1000.0:
		gift_list.pop_front().queue_free()
		
	if heal_list.size() > 0 and heal_list[0].position.x < player.position.x - 1000.0:
		heal_list.pop_front().queue_free()
		
	if can_restart and Input.is_action_just_pressed("jump"):
		get_tree().reload_current_scene()

func spawn_pipes(x: float) -> void:
	var pipes = pipes_scene.instantiate()
	pipes.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))
	pipes.scored.connect(_on_scored)
	add_child(pipes)
	pipe_list.append(pipes)

func spawn_gifts(x: float) -> void:
	var gifts = gifts_scene.instantiate()
	gifts.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))
	gifts.scored.connect(_on_scored)
	gifts.scored.connect(on_gift_del.bind(gifts))
	add_child(gifts)
	gift_list.append(gifts)
	
func spawn_heal(x: float) -> void:
	var heals = heal_scene.instantiate()
	heals.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))
	heals.healed.connect(_on_healed.bind(heals))
	add_child(heals)
	heal_list.append(heals)
	
func _on_scored() -> void:
	score += 1
	if score > High_score.high_score:
		High_score.high_score = score
	score_label.text = str(score)
	
	
func _on_player_died() -> void:
	player.alive = false
	game_over = true
	message_label.text = "You crashed! :(\nPress space to try again"
	message_label.show()
	await get_tree().create_timer(0.5).timeout
	can_restart = true
	
func on_gift_del(gift: Node2D) -> void:
	if is_instance_valid(gift):
		gift_list.erase(gift)
		gift.queue_free()
		
func _on_healed(heal: Node2D) -> void:
	lives += 1
	lives_counter_label.text = "Lives: " + str(lives)
	if is_instance_valid(heal):
		heal_list.erase(heal)
		heal.queue_free()
	
func _on_player_lost_life() -> void:
	player.invincibility_frames = 100.0
	lives -= 1
	lives_counter_label.text = "Lives: " + str(lives)
	if lives == 0:
		_on_player_died()
