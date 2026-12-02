class_name InstructionsMenu
extends Control

@onready var back_button: Button = %BackButton

func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)
	back_button.grab_focus()
	
	for button in find_children("*", "Button", true, false):
		button.pressed.connect(_on_button_clicked)

func _on_back_pressed() -> void:
	GameManager.change_scene("res://scenes/menus/main_menu.tscn")

func _on_button_clicked() -> void:
	GameManager.play_click()
