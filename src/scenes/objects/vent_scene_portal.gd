class_name VentScenePortal
extends Node2D

## Vent portal that transitions to a dedicated duct scene instead of teleporting.
## Only the bare Parasite (not possessing a host) can use it.

@export_file("*.tscn") var target_scene: String = ""

@onready var interactable_component: Node2D = $InteractableComponent

func _ready() -> void:
	interactable_component.interact.connect(_on_interacted)

func _process(_delta: float) -> void:
	var parasite := _find_parasite()
	if parasite:
		interactable_component.activated = (parasite.current_host == null)
	else:
		interactable_component.activated = false

func _on_interacted(interactor) -> void:
	if not interactor or not (interactor is Parasite):
		return
	if interactor.current_host != null:
		return
	if target_scene.is_empty():
		return

	get_tree().change_scene_to_file(target_scene)

func _find_parasite() -> Parasite:
	var scene := get_tree().current_scene
	if scene == null:
		return null
	return scene.find_child("Parasite", true, false) as Parasite
