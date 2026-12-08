extends Sprite2D

@export var talking = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# await get_tree().create_timer(1).timeout
	# talk("man im board of cave diving. ima go look for Scrap Mechanic chapter 2")
	pass # Replace with function body.

func talk(lines: Array = ["temp"]):
	$Label.text = ""
	$RichTextLabel.text = ""
	talking = true
	
	# 1. Wait for the text box background to scale up
	while $"..".scale.y < 1:
		await get_tree().process_frame
		
	# 2. Loop through every line of dialogue in the array
	for i in range(lines.size()):
		var current_line = lines[i]
		
		$RichTextLabel.visible_ratio = 0
		$RichTextLabel.text = current_line
		
		# Start the typing animation
		var tween = create_tween()
		tween.set_process_mode(Tween.TWEEN_PROCESS_IDLE)
		
		# Note: Divide by 15.0 (with a decimal) so Godot doesn't round the time down to 0 seconds!
		tween.tween_property($RichTextLabel, "visible_ratio", 1.0, current_line.length() / 15.0)
		
		var waiting_for_input = true
		
		# 3. Wait for the player to press the button
		while waiting_for_input:
			$Label.text = "(tap)"
			if Input.is_action_just_pressed("text next"):
				
				# IF TYPING: Skip animation and fill the box immediately
				if $RichTextLabel.visible_ratio < 0.99:
					if tween and tween.is_valid():
						tween.kill() # Safely stops the typing tween
					$RichTextLabel.visible_ratio = 1.0
					
				# IF FULLY DISPLAYED: Break this inner loop to move to the NEXT line
				else:
					waiting_for_input = false 
			
			# Wait a frame before checking for input again
			await get_tree().process_frame
			
	# 4. Once all lines are finished, animate the text hiding
	var close_tween = create_tween()
	close_tween.set_process_mode(Tween.TWEEN_PROCESS_IDLE)
	close_tween.tween_property($RichTextLabel, "visible_ratio", 0.0, 0.2)
	
	await close_tween.finished
	$Label.text = ""
	$RichTextLabel.text = ""
	talking = false
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_page_down"):
		talk()
	if talking:
		$"..".scale.y = move_toward($"..".scale.y, 1, delta)
	else:
		$"..".scale.y = move_toward($"..".scale.y, 0, delta)
	pass
