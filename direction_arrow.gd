extends Node3D

@export var path: Path3D
@export var look_ahead_distance: float = 15.0 # How far ahead on the path the arrow points

func _process(delta: float) -> void:
	if not path or not path.curve:
		return
		
	# 1. Convert the arrow's world position into the Path3D's local space
	var local_pos: Vector3 = path.to_local(global_position)
	
	# 2. Find the exact point on the path closest to the player
	var closest_offset: float = path.curve.get_closest_offset(local_pos)
	
	# 3. Sample a point further ahead along the path (clamped so it stops at the end)
	var target_offset: float = clamp(closest_offset + look_ahead_distance, 0.0, path.curve.get_baked_length())
	var target_world_pos: Vector3 = path.to_global(path.curve.sample_baked(target_offset))
	
	# 4. Point the arrow at that spot smoothly
	if not global_position.is_equal_approx(target_world_pos):
		look_at(target_world_pos, Vector3.UP)
		rotate_y(deg_to_rad(90.0))
