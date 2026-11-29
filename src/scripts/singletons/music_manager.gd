extends Node2D

@onready var main_music = $MainTheme

@export var transtition_time = 0.5
@export var min_volume = -55
@export var max_volume = -15

func _ready():
	main_music.play()
	main_music.volume_db = max_volume

func play_track(path):
	if not ResourceLoader.exists(path):
		return

	if main_music.playing and main_music.stream and main_music.stream.resource_path == path:
		return

	var tween = create_tween()
	tween.tween_property(main_music, "volume_db", min_volume, transtition_time)
	await tween.finished

	main_music.stream = load(path)
	main_music.play()

	var tween2 = create_tween()
	tween2.tween_property(main_music, "volume_db", max_volume, transtition_time)
