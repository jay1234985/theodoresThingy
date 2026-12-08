extends CharacterBody2D
var climbing = false
var jumping = false
const SPEED = 300.0
@export var health = 3.0
@export var max_health = 3.0
@export var airSpeed = 1200.0
@export var JUMP_VELOCITY = -400.0
@export var walljump_velocity = 350.0
@export var wallfriction = 2500.0
var goob = 1
@export var heart_container: HBoxContainer
@export var heart_image: Texture2D
@export var dead_heart_image: Texture2D
@export var run_particals: GPUParticles2D
@export var climbDetector: Area2D
@export var spritehandler: Node2D
@export var camera: Camera2D
@export var camera_sens = 5.0
@export var drop_in = false
var spawn_pos = Vector2.ZERO
var is_invincible: bool = false

func hurt(amount: int = 1, reason: String = "death") -> void:
	if is_invincible:
		return
		
	health = max(0, health - amount)
	if heart_container and heart_image and dead_heart_image:
		# Clear old hearts first so they don't stack up when health updates
		for child in heart_container.get_children():
			child.queue_free()
		
		# Create a new heart for each point of health
		for i in health:
			var heart := TextureRect.new()
			heart.texture = heart_image
			heart_container.add_child(heart)
		for i in max_health - health:
			var dead_heart := TextureRect.new()
			dead_heart.texture = dead_heart_image
			heart_container.add_child(dead_heart)
	if health == 0:
		SM.deathscreen(reason)
	elif amount == 0:
		pass
	else:
		is_invincible = true
		await get_tree().create_timer(1.0).timeout # 1 second of invincibility
		is_invincible = false
	

func _ready() -> void:
	spawn_pos = global_position
	if drop_in:
		position.y -= 100
	hurt(0)
func _physics_process(delta: float) -> void:
	#climbing phy
	if climbing:
		if not climbDetector.has_overlapping_bodies():
			climbing = false
			jumping = true
		if Input.is_action_just_pressed("ui_accept") and not jumping or Input.is_action_just_pressed("jump") and not jumping:
			velocity.y += JUMP_VELOCITY
			if spritehandler.fliped:
				goob = 1
			else:
				goob = -1
			velocity.x = walljump_velocity * goob
			spritehandler.fliped = not spritehandler.fliped
	# Add the gravity and do some of the climbing stuffs.
	if not is_on_floor():
		if climbDetector.has_overlapping_bodies():
			velocity.y = move_toward(velocity.y,0,delta*wallfriction)
			climbing = true
			jumping = false
		if not climbing:
			velocity += get_gravity() * delta
	else:
		jumping = false
	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and not jumping and not climbing or Input.is_action_just_pressed("jump") and not jumping and not climbing:
		velocity.y = JUMP_VELOCITY
		climbing = false
		jumping = true
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	if not drop_in:
		if Input.is_action_pressed("click"):
			if global_position.x > get_global_mouse_position().x:
				spritehandler.fliped = true
			else:
				spritehandler.fliped = false
		else:
			if direction < 0:
				spritehandler.fliped = true
			elif direction > 0:
				spritehandler.fliped = false
		run_particals.amount_ratio = abs(direction)
	if direction and not drop_in:
		if is_on_floor():
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x,direction*SPEED,delta*airSpeed)
		
	else:
		if is_on_floor():
			velocity.x = move_toward(velocity.x, 0, SPEED)
		else:
			velocity.x = move_toward(velocity.x, 0, delta*airSpeed/2)
	move_and_slide()
 	# peak camera smoothment
	if drop_in:
		camera.global_position = spawn_pos
		if global_position.y > camera.global_position.y and velocity.y < 1:
			print("AH")
			drop_in = false
	else:
		camera.position_smoothing_enabled = true
		camera.position_smoothing_speed = 10
		camera.position.y = clamp(velocity.y, 0,350) / camera_sens
		camera.position.x = clamp(velocity.x,-175,175) / camera_sens
		heart_container
