extends CharacterBody2D
@export var area: Area2D
@export var shape_cast: ShapeCast2D
@export var sprite: Sprite2D
@export var speed: float = 100.0

var direction: int = 1

func _physics_process(delta: float) -> void:
	for body in area.get_overlapping_bodies():
		if body.is_in_group("player"):
			body.hurt(1,"Evil Guy")
			print("dead")
			
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		if is_on_wall() or not shape_cast.is_colliding():
			flip()
		velocity.x = direction * speed

	move_and_slide()

func flip() -> void:
	direction *= -1
	sprite.flip_h = direction < 0
	shape_cast.target_position.x = abs(shape_cast.target_position.x) * direction
