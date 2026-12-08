extends Node2D

var timeing: float = 0.0


func _ready() -> void:
	pass

func _process(delta: float) -> void:
	# Increment our frame counter timer
	timeing += 1
	# print(timeing)
	# Move the icon left after 30 ticks
	if timeing == 30:
		var tween = get_tree().create_tween()
		
		# FIX 3: Chain the ease configuration correctly onto the end of the property slide
		tween.tween_property($"../Icon", "position:x", -457.867, 0.5)\
			.set_trans(Tween.TRANS_SINE)\
			.set_ease(Tween.EASE_IN)
		
	# FIX 1: Changed '=' to '==' to properly check if timeing equals 90
	if timeing == 120:
		# FIX 2: Create the tween ONLY ONCE when the condition is met (not every frame)
		var tween2 = get_tree().create_tween()
		
		# FIX 3: Chain the ease configuration correctly onto the end of the property slide
		tween2.tween_property($"../car drive", "position:x", 625.883, 0.5)\
			.set_trans(Tween.TRANS_SINE)\
			.set_ease(Tween.EASE_OUT)
	if timeing > 120 and $"../car drive":
		$"../car drive".rotation_degrees = randf_range(179.0,181.0)
	if timeing == 180:
		var tween3 = get_tree().create_tween()
		var tween4 = get_tree().create_tween()
		var tween5 = get_tree().create_tween()
		# FIX: Changed -0.2 to Vector2 so it shrinks both width and height together uniformly
		tween4.tween_property($"../TileMapLayer", "scale", Vector2(1, 1), 3)\
			.set_trans(Tween.TRANS_SINE)\
			.set_ease(Tween.EASE_IN_OUT)
		# FIX: Changed -0.2 to Vector2 so it shrinks both width and height together uniformly
		tween3.tween_property($"../car drive", "scale", Vector2(-0.2, -0.2), 3)\
			.set_trans(Tween.TRANS_SINE)\
			.set_ease(Tween.EASE_IN_OUT)
		tween5.tween_property($"../car drive", "position:y", 510, 3)\
			.set_trans(Tween.TRANS_SINE)\
			.set_ease(Tween.EASE_IN_OUT)
	if timeing == 390:
		print("im going to try to blast the floor")
		$"../../../../../floor".global_position.y = 90
	if timeing == 391:
		$"../../../../../floor".global_position.y = 50
		$"../../../../../car".freeze = false
		$"../../../../../car".sleeping = false
	if timeing == 392:
		$"../../../../../floor".global_position.y = -4
	if timeing == 930:
		$"../car drive".position.y += 100000000
		var tween6 = get_tree().create_tween()
		tween6.tween_property($"../../../../../wuhu-col", "scale:y", 25, 1)\
			.set_trans(Tween.TRANS_SINE)\
			.set_ease(Tween.EASE_IN_OUT)

		var tween7 = get_tree().create_tween()
		tween7.tween_property($"../../../..", "scale:y", 0, 1)\
			.set_trans(Tween.TRANS_SINE)\
			.set_ease(Tween.EASE_IN_OUT)
	if timeing == 990:
		print("Starting full-screen screen fade...")
		var fade = $"../../../../../CanvasLayer/ColorRect" as ColorRect
		
		if fade:
			var fade_tween = get_tree().create_tween()
			
			# Fade to black over 1.0 second
			fade_tween.tween_property(fade, "modulate:a", 1.0, 1.0)\
				.set_trans(Tween.TRANS_SINE)\
				.set_ease(Tween.EASE_OUT)
				
			# THE FIX: Add a brief 0.2 second pause *while fully black* before changing files
			fade_tween.tween_interval(0.2)
			
			fade_tween.tween_callback(func():
				print("Blackout held. Switching levels now...")
				get_tree().call_deferred("change_scene_to_file", "res://car level.tscn")
			)
