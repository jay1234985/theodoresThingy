extends CharacterBody2D


const SPEED = 150.0
const slow = 75.0
const JUMP_VELOCITY = -350.0
var mult = 1.0
var is_actually_attacking = false
@export var max_jump = 4
@export var particals: PackedScene
@export var pocketsand: PackedScene
@export var jumping = false
@export var falling = false
@export var falling_far = false
@export var locked = false
func _ready() -> void:
	pass

func textbox(text_data):
	var lines: Array = []
	
	# Check if the data is a single String or a JSON Array, and format it
	if typeof(text_data) == TYPE_STRING:
		lines = [text_data]
	elif typeof(text_data) == TYPE_ARRAY:
		lines = text_data
		
	$Camera2D/Node2D/Sprite2D.talk(lines)

func lock_and_move_to_point(pos: Vector2, time = 1, unlock = true, hide = false):
	locked = true
	velocity = Vector2.ZERO
	var tween = create_tween()
	tween.tween_property($".","position", pos, time )
	await tween.finished
	if hide:
		visible = false
	if unlock:
		locked = false


func _physics_process(delta: float) -> void:
	if not locked:
		if Input.is_action_just_pressed("ui_home"):
			SM.deathscreen("killbinded")
		
			# $Node2D/RayCast2D.enabled = false
		# Add the gravity.
		if not is_on_floor():
			if $"sprite handler".scale.y > 0.3:
				velocity += get_gravity() * delta
			else:
				velocity += get_gravity() * delta / 3
		# Handle jump.

		if velocity.y > 500 and not is_on_floor():
			falling = false
			falling_far = true
		elif velocity.y > 0 and not is_on_floor():
			falling = true
			falling_far = false
		else:
			falling = false
			falling_far = false
		if is_on_floor():
			jumping = false
			if Input.is_action_pressed("ui_accept") or Input.is_action_pressed("jump"):
				mult += 0.01 * (mult * (mult/5))
				mult = clamp(mult, 1, max_jump)
			elif not mult == 1 and not Input.is_action_pressed("ui_accept") or Input.is_action_pressed("jump"):
				jumping = true
				velocity.y = JUMP_VELOCITY * mult
				mult = 1.0        
		if mult > 1.1 and mult < 1.105 or Input.is_action_pressed("ui_end"):
			var particaler = particals.instantiate() as CPUParticles2D
			particaler.color = Color.DARK_GREEN
			particaler.global_position = $"sprite handler".global_position
			add_sibling(particaler)
		elif mult > 2 and mult < 2.005 or Input.is_action_pressed("ui_end"):
			var particaler = particals.instantiate() as CPUParticles2D
			particaler.color = Color.DARK_OLIVE_GREEN
			particaler.global_position = $"sprite handler".global_position
			add_sibling(particaler)
		elif mult > max_jump - 0.5 and mult < max_jump - 0.1 or Input.is_action_pressed("ui_end"):
			for i in range(10):
				var particaler = particals.instantiate() as CPUParticles2D
				particaler.color = Color.RED
				particaler.global_position = $"sprite handler".global_position
				add_sibling(particaler)
		if Input.is_action_just_pressed("click"):
			is_actually_attacking = true
			var fx = pocketsand.instantiate() as GPUParticles2D
			fx.global_position = $Node2D.global_position
			fx.global_rotation = $Node2D.global_rotation
			add_sibling(fx)
			fx.finished.connect(fx.queue_free)
		else:
			is_actually_attacking = false
		if Input.is_action_just_pressed("click"):
			if $Node2D/RayCast2D.get_collider() != null:
				if $Node2D/RayCast2D.get_collider().is_in_group("killable"):
					var thingy = $Node2D/RayCast2D.get_collider()
					print("killing " + str(thingy))
					var dis = $Node2D/RayCast2D.global_position.distance_to($Node2D/RayCast2D.get_collision_point())
					dis = remap(dis, 0, 100, 0, 1)
					print(dis)
					await get_tree().create_timer(dis).timeout
					if thingy:
						thingy.death()
		# Get the input direction and handle the movement/deceleration.
		# As good practice, you should replace UI actions with custom gameplay actions.
		var direction := Input.get_axis("ui_left", "ui_right")
		if direction:
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			
		if direction and not jumping:
			$"sprite handler/GPUParticles2D".emitting = true
		else:
			$"sprite handler/GPUParticles2D".emitting = false
	move_and_slide()
