extends Node

var fade_layer = null
var fade_rect = null
var is_changing = false

const FADE_TIME = 0.4

const MUSIC_BY_SCENE = {
	"main": "res://audios/musics/MainMusic.mp3",
	"level_1": "res://audios/musics/MainMusic.mp3",
	"level_2": "res://audios/musics/MainMusic.mp3",
	"level_3": "res://audios/musics/president_room.mp3",
	"button_minigame": "res://audios/musics/president_room.mp3",
	"end_scene": "res://audios/musics/president_room.mp3",
	"defeat_menu": "res://audios/musics/MainMusic.mp3",
	"victory_menu": "res://audios/musics/MainMusic.mp3",
}

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	fade_layer = CanvasLayer.new()
	fade_layer.layer = 100
	fade_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(fade_layer)
	
	fade_rect = ColorRect.new()
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_layer.add_child(fade_rect)


func change_scene(path):
	if is_changing:
		return
	
	is_changing = true
	
	var tween = create_tween()
	tween.tween_property(fade_rect, "color:a", 1.0, FADE_TIME)
	await tween.finished
	
	get_tree().paused = false
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	
	var music = _music_for_scene(path)

	if music != "":
		MusicManager.play_track(music)
	
	var tween2 = create_tween()
	tween2.tween_property(fade_rect, "color:a", 0.0, FADE_TIME)
	await tween2.finished
	
	is_changing = false


func _music_for_scene(path):
	var scene_name = path.get_file().get_basename()
	
	for key in MUSIC_BY_SCENE:
		if scene_name.begins_with(key):
			return MUSIC_BY_SCENE[key]
	
	return ""

func quit_game():
	if is_changing:
		return
	
	is_changing = true
	
	var tween = create_tween()
	tween.tween_property(fade_rect, "color:a", 1.0, FADE_TIME)
	await tween.finished
	
	get_tree().quit()
