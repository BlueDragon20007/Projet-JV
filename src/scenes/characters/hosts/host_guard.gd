class_name HostGuard
extends Host

@export var stationary := false
@export var facing_left := false

@onready var gunshot_player: AudioStreamPlayer = $GunshotPlayer

func _ready():
	super._ready()
	
	if facing_left:
		sprite.scale.x = -abs(sprite.scale.x)
	if stationary:
		interactable_component.activated = false
		state_machine.on_child_transition(state_machine.current_state, "idle")

func _physics_process(delta: float) -> void:
	super._physics_process(delta)

	_update_shoot_target()

func _visible_threat():
	if stationary:
		return _visible_stationary_threat()

	return _visible_parasite()

func _visible_stationary_threat():
	for body in vision_area.get_overlapping_bodies():
		if body is Parasite:
			return body
		
		if body is Host:
			if body.role == "guard":
				continue
			if body.state_machine.current_state is HostPossessed:
				return get_tree().get_first_node_in_group("parasite")
	return null

func _update_shoot_target() -> void:	
	var current = state_machine.current_state
	
	if current is HostPossessed or current is HostShoot:
		return

	if _visible_threat() != null:
		state_machine.on_child_transition(current, "shoot")

func _update_panic(_delta: float) -> void:
	return

func _flee_from(_pos: Vector2) -> void:
	return

func _on_panic_shout(_shout_pos: Vector2) -> void:
	return
	
func play_gunshot() -> void:
	gunshot_player.play()
