extends Label

@export var thinger = Node2D
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var properthiger = thinger.global_position.x - global_position.x
	properthiger = remap(properthiger,0, 192, 0, 3.335)
	properthiger = clamp(properthiger,0,3.335)
	scale.x = properthiger
	pass
