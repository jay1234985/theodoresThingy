extends ColorRect


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var fade_tween = get_tree().create_tween()
			
	# Fade to black over 1 second
	fade_tween.tween_property($".", "modulate:a", 0.0, 2.0)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_OUT)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
