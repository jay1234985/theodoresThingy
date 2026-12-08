extends Area2D
@export var player = CharacterBody2D
@export var text = "temp"
@export var amout_of_triggers = 1
@export var lock =  false
@export var hide = true
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	if amout_of_triggers > 0:
		player.textbox(text)
		amout_of_triggers = amout_of_triggers - 1
		amout_of_triggers = clamp(amout_of_triggers, 0 , amout_of_triggers)
		player.lock_and_move_to_point(global_position, 1, lock, hide)
	pass # Replace with function body.aa
