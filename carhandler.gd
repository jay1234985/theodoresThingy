extends Node2D
var timer = 1
@export var speed = -1
@export var win = -400

@export var level = "res://level 2.tscn"
@export var cutscene = "res://cut scene 1.ogv"
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not $"../CharacterBody2D".visible:
		$"car empty".visible = false
		$"car thinking".visible = true
		$"car drive".visible = false
		timer += 1
		if win > 0:
			if timer > 100:
				$"car empty".visible = false
				$"car thinking".visible = false
				$"car drive".visible = true
				position.x += speed
				print(position.x)
			if position.x > win:
				SM.cutSceneToLevel(level,cutscene)
		else:
			if timer > 100:
				$"car empty".visible = false
				$"car thinking".visible = false
				$"car drive".visible = true
				position.x += speed
				print(position.x)
			if position.x < win:
				SM.cutSceneToLevel(level,cutscene)
	pass
