extends Sprite2D

@export var bobdis = 2
@export var speed = 1
@export var audio_sensitivity: float = 15.0
var triggered = false
var up = true
var top = global_position.y + bobdis
var bottom = global_position.y - bobdis
var spectrum: AudioEffectSpectrumAnalyzerInstance
var base_scale: Vector2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	base_scale = scale
	spectrum = AudioServer.get_bus_effect_instance(1, 0)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var lookup_range = spectrum.get_magnitude_for_frequency_range(20.0, 20000.0)
	var current_loudness: float = lookup_range.length()
	var target_scale_modifier = 1.0 + (current_loudness * audio_sensitivity)
	var target_scale = base_scale * target_scale_modifier
	scale = scale.lerp(target_scale, 0.2)
	if up:
		global_position.y = move_toward(global_position.y, top, delta * speed)
		if global_position.y == top:
			up = false
	else:
		global_position.y = move_toward(global_position.y, bottom, delta * speed)
		if global_position.y == bottom:
			up = true
	if not $AudioStreamPlayer2D.playing and triggered:
		queue_free()
	pass





func _on_area_2d_body_entered(body: Node2D) -> void:
	if not $AudioStreamPlayer2D.playing:
		$AudioStreamPlayer2D.play()
	print("playing")
	triggered = true
	pass # Replace with function body.
