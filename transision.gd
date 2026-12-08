extends Node2D
var scnene = "res://temp.tscn"
var video = ""
func playvideo():
	$VideoStreamPlayer.stop()
	var newvideo = load(video) as VideoStreamTheora
	$VideoStreamPlayer.stream = newvideo
	$VideoStreamPlayer.play()
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	playvideo()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_video_stream_player_finished() -> void:
	get_tree().change_scene_to_file(scnene)
	pass # Replace with function body.
