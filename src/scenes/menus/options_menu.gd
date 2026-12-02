class_name OptionsMenu
extends Control

signal closed

@onready var music_volume_slider: HSlider = %MusicVolumeSlider
@onready var sfx_volume_slider: HSlider = %SfxVolumeSlider
@onready var mute_checkbox: CheckBox = %MuteCheckBox
@onready var back_button: Button = %BackButton

var music_bus: int = AudioServer.get_bus_index("Music")
var sfx_bus: int = AudioServer.get_bus_index("SFX")
var master_bus: int = AudioServer.get_bus_index("Master")

func _ready() -> void:
	hide()
	music_volume_slider.value_changed.connect(_on_music_volume_changed)
	sfx_volume_slider.value_changed.connect(_on_sfx_volume_changed)
	mute_checkbox.toggled.connect(_on_mute_toggled)
	back_button.pressed.connect(_on_back_pressed)
	
	for button in find_children("*", "Button", true, false):
		button.pressed.connect(_on_button_clicked)

func open() -> void:
	show()
	music_volume_slider.grab_focus()
	mute_checkbox.set_pressed_no_signal(AudioServer.is_bus_mute(master_bus))

func _on_music_volume_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(music_bus, linear_to_db(value))

func _on_sfx_volume_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(sfx_bus, linear_to_db(value))

func _on_mute_toggled(toggled_on: bool) -> void:
	AudioServer.set_bus_mute(master_bus, toggled_on)

func _on_back_pressed() -> void:
	hide()
	closed.emit()

func _on_button_clicked() -> void:
	GameManager.play_click()
