extends Node2D

# FIX 1: Changed '=' to ':' so Godot can safely link these nodes in the Inspector
@export var label1: Label
@export var label2: Label
@export var car: RigidBody3D

# Drag your target scene file here from the FileSystem panel
@export_file("*.tscn") var next_scene_path: String = ""

# FIX 2: Added a safety tracker so the scene switch only tries to run ONCE
var scene_changing: bool = false

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	# Safety check: if you forgot to assign the car in the Inspector, don't crash the game
	if not car:
		return
		
	# Tracks the car's 3D X position and multiplies it to move your 2D canvas horizontally
	position.x = car.global_position.x * 55.0
	
		# Check distance and make sure we aren't already trying to load the next scene
	if global_position.x < -7000.0 and not scene_changing:
		if next_scene_path != "":
			scene_changing = true # Lock the transition
			print("Threshold hit! Switching scenes...")
			
			# THE FIX: Forces Godot to execute the scene change safely 
			# at the root tree level on the next frame gap.
			get_tree().change_scene_to_file(next_scene_path)
		else:
			print("Warning: You forgot to assign a next_scene_path in the Inspector!")
