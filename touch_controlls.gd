extends Node2D
@export var mobile = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	mobile = OS.has_feature("mobile")
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if mobile:
		$"../Node2D/Sprite2D/Label".visible = true
		scale.y = 1
	else:
		$"../Node2D/Sprite2D/Label".visible = false
		scale.y = 0
	if Input.is_key_pressed(KEY_L):
		mobile = not mobile
	pass
