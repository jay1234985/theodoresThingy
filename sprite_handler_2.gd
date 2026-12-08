extends Node2D

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	# Fetch the attack status directly from the main player script
	var attacking = false
	if has_node("../../../.."):
		attacking = $"../../../..".is_actually_attacking

	# 1. Handle animations based on states
	if attacking:
		$"pocket sand".visible = true
		$Guy.visible = false
		$"jump up".visible = false
		$"jump down".visible = false
		$"jump down2".visible = false
	elif $"../../../..".jumping and not $"../../../..".falling and not $"../../../..".falling_far:
		$"pocket sand".visible = false
		$Guy.visible = false
		$"jump up".visible = true
		$"jump down".visible = false
		$"jump down2".visible = false
	elif $"../../../..".falling:
		$"pocket sand".visible = false
		$Guy.visible = false
		$"jump up".visible = false
		$"jump down".visible = true
		$"jump down2".visible = false
	elif $"../../../..".falling_far:
		$"pocket sand".visible = false
		$Guy.visible = false
		$"jump up".visible = false
		$"jump down".visible = false
		$"jump down2".visible = true
	else:
		$"pocket sand".visible = false
		$Guy.visible = true
		$"jump up".visible = false
		$"jump down".visible = false
		$"jump down2".visible = false
		
	# 2. Only flip the sprite if they aren't interacting with the mobile controls
	var touching_ui = false
	for button in get_tree().get_nodes_in_group("touch_buttons"):
		if button is TouchScreenButton and button.is_pressed():
			touching_ui = true
			break
			
	if not touching_ui:
		if global_position.x > get_global_mouse_position().x:
			scale.x = -9.475
		else:
			scale.x = 9.475
