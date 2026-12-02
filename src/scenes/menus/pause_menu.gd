class_name PauseMenu
extends CanvasLayer

@onready var resume_button : Button = %ResumeButton
@onready var options_button : Button = %OptionsButton
@onready var main_menu_button : Button = %MainMenuButton

func _ready() -> void:
	hide()
	resume_button.pressed.connect(resume)
	options_button.pressed.connect(_on_options_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)

func _unhandled_input(event : InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if visible:
			resume()
		else:
			pause()
		get_viewport().set_input_as_handled()

func pause() -> void:
	get_tree().paused = true
	show()
	resume_button.grab_focus()

func resume() -> void:
	GameManager.close_options()
	get_tree().paused = false
	hide()

func _on_main_menu_pressed() -> void:
	GameManager.close_options()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")

func _on_options_pressed():
	if not GameManager.options_menu.closed.is_connected(_on_options_closed):
		GameManager.options_menu.closed.connect(_on_options_closed, CONNECT_ONE_SHOT)
	GameManager.open_options()

func _on_options_closed() -> void:
	if visible:
		options_button.grab_focus()
