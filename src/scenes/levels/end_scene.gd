extends Control

@onready var video_stream_player: VideoStreamPlayer = $VideoStreamPlayer

var time := 0.0
var stop_time := 0.0

const buffer := 0.7

func _ready() -> void:
	stop_time = video_stream_player.get_stream_length() - buffer

func _process(delta: float) -> void:
	time += delta
	if time >= stop_time:
		GameManager.change_scene("res://scenes/menus/victory_menu.tscn")
