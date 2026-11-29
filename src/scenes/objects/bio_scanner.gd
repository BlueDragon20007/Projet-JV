class_name BioScanner
extends Area2D

@export var active: bool = true

@onready var beam: ColorRect = $Visual/Beam
@onready var scan_line: ColorRect = $Visual/ScanLine
@onready var status_light: ColorRect = $Visual/StatusLight
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var _triggered: bool = false
var _scan_time: float = 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_update_visuals()

func _process(delta: float) -> void:
	if not active or _triggered or scan_line == null:
		return
	_scan_time += delta * 2.4
	var t := 0.5 + 0.5 * sin(_scan_time)
	var y_pos := lerpf(-106.0, -14.0, t)
	scan_line.position.y = y_pos

func _physics_process(_delta: float) -> void:
	if not active or _triggered:
		return

func _on_body_entered(body: Node2D) -> void:
	if not active or _triggered:
		return
	_check_body(body)

func _check_body(body: Node2D) -> void:
	if body is Parasite:
		_trigger_alarm(body)
	elif body is Host:
		if body.state_machine and body.state_machine.current_state is HostPossessed:
			var parasite := _find_parasite()
			if parasite:
				_trigger_alarm(parasite)

func _find_parasite() -> Parasite:
	for node in get_tree().get_nodes_in_group("interactor"):
		if node.get_parent() is Parasite:
			return node.get_parent() as Parasite
	return get_tree().current_scene.find_child("Parasite", true, false) as Parasite

func _trigger_alarm(parasite: Parasite) -> void:
	_triggered = true
	beam.color = Color(1.0, 0.12, 0.12, 0.55)
	
	if scan_line:
		scan_line.color = Color(1.0, 0.35, 0.35, 0.95)
		
	status_light.color = Color(1.0, 0.1, 0.1, 1.0)
	
	await get_tree().create_timer(0.2).timeout
	if is_instance_valid(parasite):
		parasite.die()

func set_active(is_active: bool) -> void:
	active = is_active
	collision_shape.set_deferred("disabled", not active)
	_update_visuals()

func deactivate() -> void:
	set_active(false)

func _update_visuals() -> void:
	if not is_node_ready():
		return
		
	beam.visible = active
	
	if scan_line:
		scan_line.visible = active
		
	status_light.color = Color(0.2, 0.9, 1.0, 1.0) if active else Color(0.25, 0.3, 0.35, 1.0)
