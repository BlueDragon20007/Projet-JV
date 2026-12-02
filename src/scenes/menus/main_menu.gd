class_name MainMenu
extends Control

@onready var start_button: Button = %StartButton
@onready var instructions_button: Button = %InstructionsButton
@onready var options_button: Button = %OptionsButton
@onready var rank_button: Button = %RankButton
@onready var quit_button: Button = %QuitButton

func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	instructions_button.pressed.connect(_on_instructions_pressed)
	options_button.pressed.connect(_on_options_pressed)
	rank_button.pressed.connect(_on_ranked_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	start_button.grab_focus()

func _on_start_pressed():
	GameManager.change_scene("res://scenes/levels/level_1.tscn")

func _on_instructions_pressed():
	GameManager.change_scene("res://scenes/menus/instructions_menu.tscn")

func _on_options_pressed():
	if not GameManager.options_menu.closed.is_connected(_on_options_closed):
		GameManager.options_menu.closed.connect(_on_options_closed, CONNECT_ONE_SHOT)
	GameManager.open_options()

func _on_options_closed() -> void:
	options_button.grab_focus()

func _on_ranked_pressed():
	pass

func _on_quit_pressed():
	exit()

func exit() -> void:
	get_tree().quit()
