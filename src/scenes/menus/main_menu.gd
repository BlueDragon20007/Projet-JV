class_name MainMenu
extends Control

@onready var start_button: Button = %StartButton
@onready var instructions_button: Button = %InstructionsButton
@onready var options_button: Button = %OptionsButton
@onready var rank_button: Button = %RankButton
@onready var quit_button: Button = %QuitButton
@onready var leaderboard_close_button: Button = %LeaderboardCloseButton
@onready var leaderboard_panel: PanelContainer = $CenterContainer/LeaderboardPanel
@onready var time_labels: Array[Label] = [%Time1, %Time2, %Time3, %Time4, %Time5]
@onready var dim: ColorRect = $Dim
@onready var menu_buttons_box: VBoxContainer = $CenterContainer/VBoxContainer

func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	instructions_button.pressed.connect(_on_instructions_pressed)
	options_button.pressed.connect(_on_options_pressed)
	rank_button.pressed.connect(_on_ranked_pressed)
	leaderboard_close_button.pressed.connect(_on_leaderboard_closed)
	quit_button.pressed.connect(_on_quit_pressed)
	start_button.grab_focus()
	
	for button in find_children("*", "Button", true, false):
		button.pressed.connect(_on_button_clicked)

func _on_start_pressed():
	GameManager.change_scene("res://scenes/levels/level_1.tscn")
"res://scenes/menus/main_menu.gd"

func _on_instructions_pressed():
	GameManager.change_scene("res://scenes/menus/instructions_menu.tscn")

func _on_options_pressed():
	if not GameManager.options_menu.closed.is_connected(_on_options_closed):
		GameManager.options_menu.closed.connect(_on_options_closed, CONNECT_ONE_SHOT)
	GameManager.open_options()

func _on_options_closed() -> void:
	options_button.grab_focus()

func _on_ranked_pressed():
	var times = GameManager.leaderboard_data.best_times
	
	for i in range(5):
		if times[i] >= 9999.0:
			time_labels[i].text = "%d - --" % [i + 1]
		else:
				time_labels[i].text = "%d - %.2f s" % [i + 1, times[i]]
	
	dim.visible = true
	menu_buttons_box.visible = false
	leaderboard_panel.visible = true
	leaderboard_close_button.grab_focus()
	
func _on_leaderboard_closed():
	dim.visible = false
	menu_buttons_box.visible = true
	leaderboard_panel.visible = false
	rank_button.grab_focus()

func _on_quit_pressed():
	exit()

func exit() -> void:
	get_tree().quit()

func _on_button_clicked() -> void:
	GameManager.play_click()
