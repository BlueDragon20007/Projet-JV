class_name DuctExit
extends Node2D

## Exit portal at the end of a duct crawl scene.
## Press E to transition to the next level scene.

@export_file("*.tscn") var target_scene: String = ""

@onready var interactable_component: Node2D = $InteractableComponent

func _ready() -> void:
	interactable_component.interact.connect(_on_interacted)

func _on_interacted(interactor) -> void:
	if not interactor:
		return
	if target_scene.is_empty():
		return
	get_tree().change_scene_to_file(target_scene)
