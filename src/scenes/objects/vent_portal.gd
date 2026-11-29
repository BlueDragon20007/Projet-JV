class_name VentPortal
extends Node2D

## Hidden air vent that only the bare Parasite (not possessing a host) can use.
## The interaction prompt is hidden while the parasite is in a host.

@export var destination_vent: NodePath

@onready var interactable_component: Node2D = $InteractableComponent

func _ready() -> void:
	interactable_component.interact.connect(_on_interacted)

func _process(_delta: float) -> void:
	# Only show interaction when parasite is NOT inside a host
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

	var dest := get_node_or_null(destination_vent) as Node2D
	if dest == null:
		return

	interactor.global_position = dest.global_position + Vector2(0, 8)
	interactor.velocity = Vector2.ZERO

func _find_parasite() -> Parasite:
	var scene := get_tree().current_scene
	if scene == null:
		return null
	return scene.find_child("Parasite", true, false) as Parasite
