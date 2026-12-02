class_name BrokenElevatorScene
extends Node2D

@export var repair_role: String = "engineer"
@export_file("*.tscn") var target_scene: String = ""

@onready var interactable_component: Node2D = $InteractableComponent
@onready var fixed_sign: ColorRect = $FixedSign
@onready var sparks: Node2D = $Sparks

var is_broken: bool = true

func _ready() -> void:
	interactable_component.interact.connect(_on_interacted)
	if fixed_sign:
		fixed_sign.visible = false
	if sparks:
		sparks.visible = true

func _on_interacted(interactor) -> void:
	if not interactor:
		return

	if is_broken:
		if interactor.current_host and interactor.current_host.role == repair_role:
			_repair()
		return
		
	GameManager.change_scene(target_scene)

func _repair() -> void:
	is_broken = false
	
	if sparks:
		sparks.visible = false
	
	if fixed_sign:
		fixed_sign.visible = true
		fixed_sign.modulate = Color(1, 1, 1, 0)
		var tween = create_tween()
		tween.tween_property(fixed_sign, "modulate:a", 1.0, 0.15)
