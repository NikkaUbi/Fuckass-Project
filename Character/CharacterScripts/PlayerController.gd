extends CharacterBody2D

@export var maxspeed = 300.0
@export var maxdashspeed = 600.0
@export var jump_speed = -300.0
@export var acceleration_time = 0.25
@export var acceleration_time_dash = 0.05
@export var jump_accel_time = 0.08
@export var decceleration_time = 0.15
@export var unlock_double_jump = false
@export var unlock_dash = false
@export var dash_time = 0.1

var dash_timer

var eps = 0.01
var g = ProjectSettings.get_setting("physics/2d/default_gravity")

var max_jump_count = 1;
var jumpcount
var is_jumping

var facing = 1.0
var facing_dash = 1.0

var is_dashing = false

var acceleration = maxspeed/acceleration_time
var dash_accel = maxdashspeed/acceleration_time_dash
var jump_accel = -jump_speed/jump_accel_time
var friction = maxspeed/decceleration_time

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	is_jumping = false
	dash_timer = dash_time
	if unlock_double_jump == true:
		max_jump_count = 2
	pass # Replace with function body.

	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	
	
	#Jumping Mechanics
	if is_on_floor():
		jumpcount = max_jump_count
	elif not is_dashing:
		velocity.y += g*delta
	if is_dashing and Input.is_action_pressed("Jump"):
		velocity.y = 0
		velocity.y += g*delta	
	if Input.is_action_just_pressed("Jump") and jumpcount > 0 and Input.is_anything_pressed():
		jumpcount -= 1
		is_jumping= true
		if velocity.y > 0:
			velocity.y = 0
			
	if jumpcount == 2 and not is_on_floor():
		jumpcount = 1		
	if Input.is_action_pressed("Jump")  and is_jumping:
		velocity.y = move_toward(velocity.y, jump_speed, jump_accel*delta)
		if velocity.y <= jump_speed +eps:
			is_jumping = false
			
			
	if Input.is_action_just_released("Jump") :
		is_jumping = false	
	
	if is_on_ceiling():
		is_jumping = false
	#Jumping Mechanics
	
	var direction = Input.get_axis("Left","Right")
	
	#Dashing
	if unlock_dash:
		if Input.is_action_just_pressed("Dash") and not is_dashing:
			
			is_dashing = true
			facing_dash = facing
		
		if is_dashing and facing == facing_dash:
			dash_timer -= delta
			velocity.x = move_toward(velocity.x, facing*maxdashspeed, dash_accel*delta)
			velocity.y = 0
			
		if dash_timer > 0 and facing != facing_dash:
			is_dashing = false
		if dash_timer <= 0  and (not Input.is_action_pressed("Dash") or not is_on_floor()) :
			is_dashing = false	
			dash_timer = dash_time
		if is_on_floor():
				
			if Input.is_action_pressed("Dash") and is_dashing and facing == facing_dash:
				velocity.x = move_toward(velocity.x, facing*maxdashspeed, dash_accel*delta)
				
		if not is_dashing or facing != facing_dash:
			facing_dash = 0.0		
	#Dashing		

	if direction:
		facing = direction
		velocity.x = move_toward(velocity.x, direction*maxspeed, acceleration*delta)
	else:
		velocity.x = move_toward(velocity.x,0,acceleration*delta)
			
	move_and_slide()
	
	print("direction:  ",direction, "  ","velocity X: ",velocity.x, "  ", "facing:  ", facing, "  ", "facing dash:  " , facing_dash)
	print("is _dashing:  ", is_dashing,"  ", "dash timer:  ", dash_timer)
	print("is jumping:  ", is_jumping,"  ", "jumps left:  ", jumpcount)
	print("gravity:  ",g,"  ","velocity.y:  ", velocity.y)
