extends Node2D
@export var death_reason = "ligma"
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Death/Label.text = death_reason
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
