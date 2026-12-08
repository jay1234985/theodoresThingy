extends RigidBody3D
@export var joke = false
@export var controllable = true
# --- Engine & Driving Tuning ---
const ACCELERATION_FORCE = 35000.0 
const BRAKE_FORCE = 15000.0
const STEERING_TORQUE = 4500.0

# --- Tire Grip & Friction Physics ---
const FORWARD_FRICTION = 0.1    
const BASE_SIDEWAYS_FRICTION = 4.5  
const SLIP_SIDEWAYS_FRICTION = 2.2  

# --- MARIO KART DRIFT PHYSICS SLIDERS ---
const DRIFT_SIDEWAYS_FRICTION = 1.0 
const DRIFT_ARC_PULL_FORCE = 2500.0
const DRIFT_LOCK_ANGLE = 45.0

# --- NEW: PROGRESSIVE IN-DRIFT SPEED SETTINGS ---
var drift_accel_multiplier: float = 2.0
const MAX_DRIFT_ACCEL_MULTIPLIER = 1000000 # Can accelerate up to 2.2x faster during a long slide!
const DRIFT_CHARGE_SPEED = 1.5         # How fast the speed builds up per second while sideways

# --- YOUR CUSTOM SUSPENSION SETTINGS ---
const SUSPENSION_REST_DIST = 2.0  
const SPRING_STRENGTH = 6500.0  
const SPRING_DAMPER = 350.0      

# --- STABILIZATION PARAMETERS ---
const CENTER_FORCE_BIAS = 0.60
const BUMP_STOP_THRESHOLD = 0.5 

# --- YOUR CUSTOM FLIP ADJUSTMENT ---
const AUTO_FLIP_SPEED = 7.5

# --- Node References (ShapeCast3D nodes) ---
@onready var ray_fl: ShapeCast3D = $RayFL
@onready var ray_fr: ShapeCast3D = $RayFR
@onready var ray_bl: ShapeCast3D = $RayBL
@onready var ray_br: ShapeCast3D = $RayBR
@onready var ray_roof: ShapeCast3D = $RayRoof

# --- Node References (Visual Wheel Meshes) ---
@onready var front_left_wheel: MeshInstance3D = $FrontLeftWheel
@onready var front_right_wheel: MeshInstance3D = $FrontRightWheel
@onready var back_left_wheel: MeshInstance3D = $BackLeftWheel
@onready var back_right_wheel: MeshInstance3D = $BackRightWheel

# Tracking states
var prev_compressions: Array[float] = [0.0, 0.0, 0.0, 0.0]
var current_drift_direction: float = 0.0 

func _ready() -> void:
	mass = 1000.0             
	lock_rotation = false     
	linear_damp = 0.2         
	angular_damp = 3.5        

func _physics_process(delta: float) -> void:
	var rays = [ray_fl, ray_fr, ray_bl, ray_br]
	var is_grounded = false
	# $"cam holder/Camera3D/Label3D".text = str(drift_accel_multiplier)
	# Interactive Auto-Flip Logic
	if ray_roof and ray_roof.is_colliding():
		apply_central_force(Vector3.UP * 12000.0)
		var local_forward = -global_transform.basis.z.normalized()
		angular_velocity = local_forward * AUTO_FLIP_SPEED

	# 1. PROCESS 4-WHEEL SUSPENSION WITH STRAIGHT VERTICAL DISTANCE CHECK
	for i in range(rays.size()):
		var ray = rays[i]
		if ray and ray.is_colliding():
			is_grounded = true
			
			var collision_point = ray.get_collision_point(0) 
			var distance = abs(ray.global_position.y - collision_point.y)
			var compression = SUSPENSION_REST_DIST - distance
			
			if compression > 0.0:
				var wheel_global_pos = ray.global_position
				
				var compression_speed = (compression - prev_compressions[i]) / delta
				prev_compressions[i] = compression 
				
				var spring_force_mag = (compression * SPRING_STRENGTH) + (compression_speed * SPRING_DAMPER)
				
				if distance < BUMP_STOP_THRESHOLD:
					var bottom_out_severity = (BUMP_STOP_THRESHOLD - distance) / BUMP_STOP_THRESHOLD
					spring_force_mag += bottom_out_severity * (SPRING_STRENGTH * 3.0)
				
				if spring_force_mag < 0.0: 
					spring_force_mag = 0.0
				
				var force_vector = Vector3.UP * spring_force_mag
				
				var wheel_offset = wheel_global_pos - global_position
				var center_spine_offset = Vector3(0.0, wheel_offset.y, wheel_offset.z)
				var blended_push_point = wheel_offset.lerp(center_spine_offset, CENTER_FORCE_BIAS)
				
				apply_force(force_vector, blended_push_point)
		else:
			prev_compressions[i] = 0.0

	# 2. RUN DRIVING MOTOR PHYSICS
	var forward_direction = -global_transform.basis.z.normalized()
	var right_direction = global_transform.basis.x.normalized()
	var current_forward_speed = linear_velocity.dot(forward_direction)

	if is_grounded:
		if joke:
			handle_driving_inputs(forward_direction, right_direction, current_forward_speed, delta, true)
		else:
			handle_driving_inputs(forward_direction, right_direction, current_forward_speed, delta, false)
	else:
		current_drift_direction = 0.0 

	# 3. RUN WHEEL MESH ANIMATIONS
	animate_visual_wheels(current_forward_speed, delta)

func handle_driving_inputs(forward_dir: Vector3, right_dir: Vector3, forward_speed: float, delta: float, goof: bool) -> void:
	var lateral_speed = linear_velocity.dot(right_dir)
	
	# Capture steering inputs
	var turn_input = 0.0
	if Input.is_action_pressed("ui_left"): turn_input += 1.0
	if Input.is_action_pressed("ui_right"): turn_input -= 1.0
	if not controllable:
		turn_input = 0
	var wants_forward = Input.is_action_pressed("car_forward")
	if goof:
		wants_forward = true
	elif not controllable:
		wants_forward = false
	
	var wants_backward = Input.is_action_pressed("car_backward")
	if not controllable:
		wants_backward = false
	var current_sideways_friction = BASE_SIDEWAYS_FRICTION
	
	# RUN DYNAMIC SLIP ANGLE TRACTION TRACKING
	var horizontal_velocity = Vector3(linear_velocity.x, 0.0, linear_velocity.z)
	if horizontal_velocity.length() > 2.0 and current_drift_direction == 0.0: 
		var flat_forward = Vector3(forward_dir.x, 0.0, forward_dir.z).normalized()
		var travel_direction = horizontal_velocity.normalized()
		var slip_angle_radians = acos(clamp(flat_forward.dot(travel_direction), -1.0, 1.0))
		var slip_angle_degrees = rad_to_deg(slip_angle_radians)
		if slip_angle_degrees > 35.0:
			current_sideways_friction = SLIP_SIDEWAYS_FRICTION

	# --- IN-DRIFT PROGRESSIVE ACCELERATION PIPELINE ---
	if wants_forward and wants_backward:
		current_sideways_friction = DRIFT_SIDEWAYS_FRICTION
		
		if current_drift_direction == 0.0 and turn_input != 0.0:
			current_drift_direction = sign(turn_input)
		
		drift_accel_multiplier = move_toward(drift_accel_multiplier, MAX_DRIFT_ACCEL_MULTIPLIER, DRIFT_CHARGE_SPEED * delta)
		apply_central_force(forward_dir * (ACCELERATION_FORCE * drift_accel_multiplier))
		
		if current_drift_direction != 0.0:
			var drift_steering_factor = 1.0
			if sign(turn_input) == -current_drift_direction:
				drift_steering_factor = 0.4 
			elif turn_input == 0.0:
				drift_steering_factor = 0.7 
			else:
				drift_steering_factor = 1.4 
			
			apply_torque(global_transform.basis.y * current_drift_direction * STEERING_TORQUE * drift_steering_factor)
			
			var slide_angle_radians = deg_to_rad(DRIFT_LOCK_ANGLE * -current_drift_direction)
			var target_drift_vector = forward_dir.rotated(Vector3.UP, slide_angle_radians).normalized()
			apply_central_force(target_drift_vector * (DRIFT_ARC_PULL_FORCE * drift_accel_multiplier))
	else:
		# --- RELEASE DRIFT System ---
		if current_drift_direction != 0.0:
			current_drift_direction = 0.0
		
		drift_accel_multiplier = move_toward(drift_accel_multiplier, 1.0, 2.0 * delta)
		
		if wants_forward:
			apply_central_force(forward_dir * ACCELERATION_FORCE * drift_accel_multiplier)
		elif wants_backward:
			apply_central_force(-forward_dir * BRAKE_FORCE)
			
		if abs(forward_speed) > 1.0: 
			var directional_modifier = -1.0 if forward_speed < 0.0 else 1.0
			apply_torque(global_transform.basis.y * turn_input * STEERING_TORQUE * directional_modifier)

	# Apply final friction updates
	apply_central_force(-right_dir * lateral_speed * current_sideways_friction * mass)
	
	# --- TRACKMANIA MOMENTUM + DRIFT SAFEGUARD ---
	var is_drifting = wants_forward and wants_backward
	var is_coasting = not wants_forward and not wants_backward
	
	if not is_drifting and not is_coasting:
		apply_central_force(-forward_dir * forward_speed * FORWARD_FRICTION * mass)

func animate_visual_wheels(forward_speed: float, delta: float) -> void:
	if not front_left_wheel or not front_right_wheel or not back_left_wheel or not back_right_wheel:
		return 

	var turn_input = 0.0
	if Input.is_action_pressed("ui_left"): turn_input += 1.0
	if Input.is_action_pressed("ui_right"): turn_input -= 1.0
	
	const MAX_WHEEL_TURN_ANGLE = 30.0 
	var target_steer_degrees = turn_input * MAX_WHEEL_TURN_ANGLE
	
	if current_drift_direction != 0.0:
		var base_drift_angle = current_drift_direction * 25.0
		var steering_adjustment = turn_input * 15.0
		target_steer_degrees = base_drift_angle + steering_adjustment

	var wheel_spin_amount = (forward_speed * 10.0) * delta

	var r = [ray_fl, ray_fr, ray_bl, ray_br]
	var w = [front_left_wheel, front_right_wheel, back_left_wheel, back_right_wheel]
	
	const WHEEL_MOUNT_OFFSET = -0.4
	const MAX_ST_TRAVEL = 0.5 

	for i in range(4):
		var wheel = w[i]
		var ray = r[i]
		
		wheel.rotation_degrees.x += wheel_spin_amount

		if wheel == front_left_wheel or wheel == front_right_wheel:
			wheel.rotation_degrees.y = lerp(wheel.rotation_degrees.y, target_steer_degrees, 15.0 * delta)

		if ray and ray.is_colliding():
			var distance = abs(ray.global_position.y - ray.get_collision_point(0).y)
			var half_rest = SUSPENSION_REST_DIST * 0.5
			var calculated_y = (half_rest - distance) + WHEEL_MOUNT_OFFSET
			wheel.position.y = lerp(wheel.position.y, clamp(calculated_y, WHEEL_MOUNT_OFFSET - MAX_ST_TRAVEL, WHEEL_MOUNT_OFFSET + MAX_ST_TRAVEL), 25.0 * delta)
		else:
			if wheel:
				wheel.position.y = lerp(wheel.position.y, WHEEL_MOUNT_OFFSET - MAX_ST_TRAVEL, 10.0 * delta)
