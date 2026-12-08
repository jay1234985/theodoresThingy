extends Node

@export var radius: float = 200.0
@export var deadzone: float = 0.2
## Offset from the screen center in pixels (e.g., Vector2(0, 13) for 13px down)
@export var center_offset: Vector2 = Vector2(0, 13)
## Optional: assign a Node2D/Control if you want the circle to follow it automatically
@export var follow_target: Node2D = null

var using_controller: bool = false
var last_warped_pos: Vector2 = Vector2.ZERO

func _input(event: InputEvent) -> void:
	if event.is_action("aim_left") or event.is_action("aim_right") or event.is_action("aim_up") or event.is_action("aim_down"):
		if event.get_action_strength("aim_left") > deadzone or event.get_action_strength("aim_right") > deadzone or event.get_action_strength("aim_up") > deadzone or event.get_action_strength("aim_down") > deadzone:
			using_controller = true
	elif event is InputEventJoypadButton:
		using_controller = true
	elif event is InputEventMouseMotion:
		if event.position.distance_to(last_warped_pos) > 5.0:
			using_controller = false

func _process(_delta: float) -> void:
	if not using_controller:
		if has_node("../Node2D/Sprite2D/Label"):
			$"../Node2D/Sprite2D/Label".visible = false
		return
	else:
		if $"../Node2D/Sprite2D/Label":
			$"../Node2D/Sprite2D/Label".visible = true

	var stick_input := Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down", deadzone)
	
	# Use the target's screen position if assigned, otherwise screen center + offset
	var origin: Vector2
	if follow_target != null:
		origin = follow_target.get_global_transform_with_canvas().origin + center_offset
	else:
		origin = (get_viewport().get_visible_rect().size * 0.5) + center_offset

	last_warped_pos = origin + (stick_input * radius)
	get_viewport().warp_mouse(last_warped_pos)
