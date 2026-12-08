extends Area2D

@export var player: CharacterBody2D
@export_file("*.json") var dialogue_file = "res://dialog.json"  # Select your JSON file in the inspector
@export var dialogue_id: String = "sign_01"       # The specific conversation to load
@export var amount_of_triggers: int = 1

var dialogue_lines: Array = [] # This will store our multiple lines of text

func _ready() -> void:
	# Load the JSON data as soon as the node enters the scene
	_load_dialogue()

func _load_dialogue() -> void:
	if dialogue_file == "":
		push_warning("No dialogue file assigned to ", name)
		return
		
	# 1. Open the file
	var file = FileAccess.open(dialogue_file, FileAccess.READ)
	if file:
		# 2. Read the text inside
		var json_string = file.get_as_text()
		file.close()
		
		# 3. Parse the text into Godot data
		var json = JSON.new()
		var error = json.parse(json_string)
		
		if error == OK:
			var data = json.data
			# 4. Check if our ID exists in the file and grab the lines
			if data is Dictionary and data.has(dialogue_id):
				dialogue_lines = data[dialogue_id]
			else:
				push_warning("Dialogue ID '" + dialogue_id + "' not found in JSON.")
		else:
			push_error("JSON Parse Error: ", json.get_error_message())

func _on_body_entered(body: Node2D) -> void:
	# It's good practice to check if the thing entering is actually the player!
	if body == player and amount_of_triggers > 0:
		# Pass the whole ARRAY of lines to your player script
		player.textbox(dialogue_lines) 
		amount_of_triggers -= 1
