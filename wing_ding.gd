extends Sprite2D

# Set your desired offset range (offsets must be between 0.0 and 1.0)
@export var min_offset: float = 0.0
@export var max_offset: float = 0.2
@export var speed: float = 0.5  # Adjust this to make the random movement faster or slower

var target: float = 0.0
var current: float = 0.0

var grad_texture: GradientTexture2D
var grad: Gradient

func _ready() -> void:
	# Ensure the texture is a GradientTexture2D
	if texture is GradientTexture2D:
		grad_texture = texture as GradientTexture2D
		# Make sure it's unique so it doesn't affect other instances
		grad_texture.resource_local_to_scene = true
		grad = grad_texture.gradient
		
		if grad:
			# Start current and target at the gradient's initial position
			current = grad.get_offset(0)
			target = randf_range(min_offset, max_offset)

func _process(delta: float) -> void:
	if grad:
		# Use is_equal_approx for reliable floating-point comparison
		if is_equal_approx(current, target):
			target = randf_range(min_offset, max_offset)
		
		# Move current toward target using speed * delta
		current = move_toward(current, target, speed * delta)
		
		# Update the 0th control point offset live
		grad.set_offset(0, current)
