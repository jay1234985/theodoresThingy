extends Node
var current_level = "res://temp.tscn"
var starting_level = "res://temp.tscn"
func level_select():
	get_tree().change_scene_to_file("res://level_select.tscn")
func respawn():
	get_tree().change_scene_to_file(current_level)
func start():
	get_tree().change_scene_to_file(starting_level)
func cutSceneToLevel(level = "", cutScene = ""):
	if cutScene == "":
		get_tree().change_scene_to_file(level)
	else:
		var cut = load('res://transision.tscn')
		var cuti = cut.instantiate()
		cuti.video = cutScene
		cuti.scnene = level
		get_tree().root.add_child(cuti)
		get_tree().current_scene.queue_free()
		get_tree().current_scene = cuti
func deathscreen(reason: String) -> void:
	# 1. Load the scene file
	current_level = get_tree().current_scene.scene_file_path
	var death_screen_scene = load("res://death_screen.tscn")
	
	# 2. Create an instance of it in memory
	var death_screen_instance = death_screen_scene.instantiate()
	
	# 3. Set the variable on its root node
	death_screen_instance.death_reason = reason
	
	# 4. Clear the current level and switch to the death screen
	get_tree().root.add_child(death_screen_instance)
	get_tree().current_scene.queue_free()
	get_tree().current_scene = death_screen_instance
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("quit to level select"):
		SM.level_select()
	pass
