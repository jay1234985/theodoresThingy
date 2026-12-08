extends PathFollow3D

var next_point_index: int = 1
@export var travel_time: float = 2.0
var current_tween: Tween

func _ready() -> void:
	progress_ratio = 0.0

func go_to_next_point() -> void:
	var path_node = get_parent() as Path3D
	if not path_node:
		return
		
	var curve: Curve3D = path_node.curve
	var total_points: int = curve.point_count
	
	# If we run out of points, wrap around or stop
	if next_point_index >= total_points:
		print("Reached the end of the path! Wrapping back to point 0.")
		# next_point_index = 0 # Optional: loops back to the start
		
	var point_position: Vector3 = curve.get_point_position(next_point_index)
	var target_progress: float = curve.get_closest_offset(point_position)
	
	# FIX: If a tween is already running, kill it immediately 
	# so we can switch destinations instantly
	if current_tween and current_tween.is_running():
		current_tween.kill()
	
	# Start the new smooth slide to the updated target point
	current_tween = create_tween()
	current_tween.tween_property(self, "progress", target_progress, travel_time)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_OUT)
	
	# Advance our index tracker
	next_point_index += 1
