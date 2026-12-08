extends Node2D

@onready var sprite: Sprite2D = $Sprite2D

@export var max_distance := 100.0

@warning_ignore("unused_signal")
signal interact

var activated := true

func _ready() -> void:
	sprite.visible = false
	
	if GameManager.is_on_arcade():
		sprite.texture = load("res://assets/ui/key_x.tres")
