extends Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var properthiger = $"../Label".scale.x
	properthiger = remap(properthiger,0, 3.335, 3.335, 0)
	properthiger = clamp(properthiger,0,3.335)
	scale.x = properthiger
	pass
