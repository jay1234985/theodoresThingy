extends Node3D

@export var car: RigidBody3D
@export var rotation_speed: float = 5.0 # Higher = faster camera snap

func _physics_process(delta: float) -> void:
	if not car: 
		return
	global_rotation.x = 0
	global_rotation.z = 0
	var velocity = car.linear_velocity
	var target_angle: float
	
	# 1. Check if the car is moving fast enough to determine a direction
	if velocity.length() > 1.0:
		# Extract the angle on the ground (XZ plane)
		# Negative signs match Godot's forward (-Z) convention
		target_angle = atan2(-velocity.x, -velocity.z)
# 	else:
# 		# Fall back to the car's facing direction when stopped
# 		var car_forward = -car.global_transform.basis.z
# 		target_angle = atan2(car_forward.x, car_forward.z)
		
	# 2. Smoothly rotate the pivot's Y-axis to match the direction
	# lerp_angle is required to prevent 360-degree snapping glitches
	global_rotation.y = lerp_angle(global_rotation.y, target_angle, rotation_speed * delta)
	
	# 3. Keep the pivot locked to the car's position
	global_position = car.global_position
