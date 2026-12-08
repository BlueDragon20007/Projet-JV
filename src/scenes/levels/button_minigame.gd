class_name ButtonMinigame
extends Node2D

@onready var hand: Sprite2D = $Hand
@onready var hand_position := hand.position
@onready var press: Sprite2D = $Press

var end_position := 110.0
var defeat_position := -20
var max_shake := 0.6

func _ready() -> void:
	if GameManager.is_on_arcade():
		press.texture = load("res://assets/ui/key_x.tres")

func _physics_process(_delta: float) -> void:
	apply_hand_shake()
	if Input.is_action_just_pressed("interact"):
		hand_position.y += 4
	hand_position.y -= 0.1
	if hand_position.y <= defeat_position:
		GameManager.change_scene("res://scenes/menus/defeat_menu.tscn")
		
	if hand_position.y >= end_position:
		GameManager.finish_run()
		GameManager.change_scene("res://scenes/levels/end_scene.tscn")
		

func apply_hand_shake():
	hand.position = Vector2(hand_position.x + randf_range(-max_shake, max_shake), hand_position.y + randf_range(-max_shake, max_shake))
