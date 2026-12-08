extends Area3D

# Drag your target scene file here from the FileSystem panel into the Inspector
@export_file("*.tscn") var next_scene_path: String



func _on_area_shape_entered(area_rid: RID, incoming_area: Area3D, area_shape_index: int, local_shape_index: int) -> void:
		# Check if the incoming area node belongs to your specific group
	if incoming_area.is_in_group("camera_group"):
		print("Camera area entered the black hole! Switching scenes...")
		
		if next_scene_path != "":
			get_tree().change_scene_to_file(next_scene_path)
		else:
			print("Warning: No next scene path assigned in the Inspector!")
	pass # Replace with function body.
