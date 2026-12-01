extends CanvasLayer

@onready var label: Label = $MarginContainer/Label

func _process(delta: float) -> void:
	label.text = "%.2f s" % GameManager.time
