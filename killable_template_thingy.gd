extends CharacterBody2D


@export var SPEED = 10.0
const JUMP_VELOCITY = -400.0
func death():
	# play death animation with noise here
	queue_free()

func _physics_process(delta: float) -> void:
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	if $Area2D.has_overlapping_bodies() or $Area2D4.has_overlapping_bodies() or not $Area2D2.has_overlapping_bodies() and is_on_floor():
		scale.x = scale.x * -1
		SPEED = SPEED * -1
		velocity.x = 0
	else:
		velocity.x = SPEED
	move_and_slide()




func _on_area_2d_3_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		SM.deathscreen("a enemy murdered you")
	pass # Replace with function body.
