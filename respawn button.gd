extends TextureButton


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	grab_focus()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_pressed() -> void:
	var tween = create_tween()
	
	# 2. Smoothly animate the opacity (modulate:a) of the parent node to 0 over 0.5 seconds
	tween.tween_property($"..", "modulate:a", 0.0, 0.5)
	await tween.finished
	SM.respawn()
	pass # Replace with function body.
