extends Node2D

@export_file("*.tscn") var target_scene: String = ""
@export var required_role: String = "president"
@export var max_distance := 100.0

@onready var interactable_component: Node2D = $InteractableComponent

func _ready() -> void:
	interactable_component.interact.connect(_on_interacted)
	interactable_component.max_distance = max_distance

func _on_interacted(interactor) -> void:
	if not interactor:
		return

	if required_role == "" or interactor.current_host and interactor.current_host.role == required_role:
		get_tree().change_scene_to_file(target_scene)
