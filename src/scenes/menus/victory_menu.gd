class_name VictoryMenu
extends Control

@onready var play_again_button: Button = %RetryButton
@onready var main_menu_button: Button = %MainMenuButton
@onready var quit_button: Button = %QuitButton
@onready var time_label: Label = $TimeLabel

func _ready() -> void:
	get_tree().paused = false
	play_again_button.pressed.connect(_on_play_again_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

	play_again_button.grab_focus()
	
	for button in find_children("*", "Button", true, false):
		button.pressed.connect(_on_button_clicked)
	
	time_label.text = "Temps : %.2f s" % GameManager.time

func _on_play_again_pressed() -> void:
	GameManager.change_scene("res://scenes/levels/level_1.tscn")

func _on_main_menu_pressed() -> void:
	GameManager.change_scene("res://scenes/menus/main_menu.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_button_clicked() -> void:
	GameManager.play_click()
