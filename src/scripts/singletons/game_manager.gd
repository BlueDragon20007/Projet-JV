extends Node

var fade_layer = null
var fade_rect = null
var is_changing = false
var time := 0.0
var game_started := false

const FADE_TIME = 0.4

const VICTORY_SCENE = "res://scenes/menus/victory_menu.tscn"
const DEFEAT_SCENE = "res://scenes/menus/defeat_menu.tscn"

const LEVEL_ORDER = [
	"res://scenes/levels/level_1.tscn",
	"res://scenes/levels/level_2_part1.tscn",
	"res://scenes/levels/level_2_duct.tscn",
	"res://scenes/levels/level_2_part2.tscn",
	"res://scenes/levels/level_2_part3.tscn",
	"res://scenes/levels/level_3.tscn",
	"res://scenes/levels/button_minigame.tscn",
]

const MUSIC_BY_SCENE = {
	"main": "res://audios/musics/MainMusic.mp3",
	"level_1": "res://audios/musics/level_1.mp3",
	"level_2": "res://audios/musics/level_2.mp3",
	"level_3": "res://audios/musics/president_room.mp3",
	"button_minigame": "res://audios/musics/president_room.mp3",
	"end_scene": "res://audios/musics/president_room.mp3",
	"defeat_menu": "res://audios/musics/MainMusic.mp3",
	"victory_menu": "res://audios/musics/president_room.mp3",
}

var save_file_path: String = "user://save/"
var save_file_name: String = "leaderboard_save.tres"
var leaderboard_data: LeaderboardData = LeaderboardData.new()

var hud_scene = preload("res://scenes/ui/hud.tscn")
var hud_instance = null

var options_scene = preload("res://scenes/menus/options_menu.tscn")
var options_layer = null
var options_menu = null

var click_player: AudioStreamPlayer

func verify_save_directory(path: String) -> void:
	var err := DirAccess.make_dir_recursive_absolute(path)
	if err != OK:
		push_error("Erreur lors de la création du répertoire de sauvegarde : " + str(err))

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	verify_save_directory(save_file_path)
	load_leaderboard()
	
	fade_layer = CanvasLayer.new()
	fade_layer.layer = 100
	fade_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(fade_layer)
	
	fade_rect = ColorRect.new()
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_layer.add_child(fade_rect)
	
	hud_instance = hud_scene.instantiate()
	add_child(hud_instance)
	hud_instance.visible = false
	
	options_layer = CanvasLayer.new()
	options_layer.layer = 90
	options_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(options_layer)

	options_menu = options_scene.instantiate()
	options_layer.add_child(options_menu)
	options_menu.visible = false
	
	click_player = AudioStreamPlayer.new()
	click_player.stream = load("res://audios/sounds/click.ogg")
	click_player.bus = "SFX"
	add_child(click_player)
	
func _process(delta: float) -> void:
	manage_end_game()
	
	if game_started and not get_tree().paused:
		time += delta

func is_on_arcade() -> bool:
	return OS.get_executable_path().to_lower().contains("/home/prof/")

func manage_end_game() -> void:
	if is_on_arcade():
		if Input.is_action_pressed("hotkey") and Input.is_action_pressed("quit"):
			get_tree().quit()
	else:
		if Input.is_action_just_pressed("quit"):
			get_tree().quit()

func _input(event):
	if is_changing or event.is_echo():
		return
	
	var scene = get_tree().current_scene
	if scene == null:
		return
		
	if event.is_action_pressed("mute"):
		get_viewport().set_input_as_handled()
		var master_bus = AudioServer.get_bus_index("Master")
		AudioServer.set_bus_mute(master_bus, not AudioServer.is_bus_mute(master_bus))
	
	var current_path = scene.scene_file_path
	if current_path.begins_with("res://scenes/menus/"):
		return
	
	if event.is_action_pressed("debug_victory"):
		get_viewport().set_input_as_handled()
		change_scene(VICTORY_SCENE)
		hud_instance.visible = false
	elif event.is_action_pressed("debug_defeat"):
		get_viewport().set_input_as_handled()
		change_scene(DEFEAT_SCENE)
		hud_instance.visible = false
	elif event.is_action_pressed("debug_next_level"):
		var next_path = _get_next_level(current_path)
		if next_path != "":
			get_viewport().set_input_as_handled()
			change_scene(next_path)

func _get_next_level(path):
	var index = LEVEL_ORDER.find(path)
	if index != -1 and index + 1 < LEVEL_ORDER.size():
		return LEVEL_ORDER[index + 1]
	
	return ""

func open_options() -> void:
	if is_changing:
		return
	options_menu.open()

func close_options() -> void:
	if options_menu and options_menu.visible:
		options_menu.close()

func is_options_open() -> bool:
	return options_menu != null and options_menu.visible
	
func play_click() -> void:
	click_player.play()

func change_scene(path):
	if is_changing:
		return
	
	is_changing = true
	if options_menu:
		options_menu.hide()
	
	var tween = create_tween()
	tween.tween_property(fade_rect, "color:a", 1.0, FADE_TIME)
	await tween.finished
	
	get_tree().paused = false
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	
	if path.begins_with("res://scenes/menus"):
		game_started = false
		hud_instance.visible = false
	
	var music = _music_for_scene(path)
	
	if music != "":
		MusicManager.play_track(music)
	
	var tween2 = create_tween()
	tween2.tween_property(fade_rect, "color:a", 0.0, FADE_TIME)
	await tween2.finished
	
	is_changing = false
	
func start_run():
	time = 0
	game_started = true
	hud_instance.visible = true
	
func finish_run():
	if not game_started:
		return
	game_started = false
	record_completion_time(time)
	hud_instance.visible = false
	
func load_leaderboard() -> void:
	var full_path := save_file_path.path_join(save_file_name)
	
	if not ResourceLoader.exists(full_path):
		return
	
	var loaded_res = ResourceLoader.load(full_path)
	if loaded_res is LeaderboardData:
		leaderboard_data = loaded_res.duplicate(true)
	else:
		push_error("Fichier corrompu ou type de ressource invalide.")
		
func save_leaderboard() -> void:
	verify_save_directory(save_file_path)
	
	var full_path := save_file_path.path_join(save_file_name)
	var err := ResourceSaver.save(leaderboard_data, full_path)
	
	if err != OK:
		push_error("Erreur lors de la sauvegarde : " + str(err))

func record_completion_time(completion_time: float) -> void:
	var is_top_score := leaderboard_data.register_time(completion_time)
	if is_top_score:
		save_leaderboard()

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
