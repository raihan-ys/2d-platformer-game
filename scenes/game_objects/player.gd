extends CharacterBody2D

@export var hearts: Array[Node]

# For dash forward.
@export var dash_speed: float = 1100.0
@export var dash_duration: float = 0.2
@export var double_tap_time: float = 0.3

@onready var sprite_2d: AnimatedSprite2D = $Sprite2D
@onready var jump_sound: AudioStreamPlayer = $JumpSound
@onready var dash_sound: AudioStreamPlayer = $DashSound
@onready var hurt_sound: AudioStreamPlayer = $HurtSound
@onready var death_sound: AudioStreamPlayer = $DeathSound

const SPEED: float = 400.0
const JUMP_VELOCITY: float = -900.0

# For double jump
var max_jumps: int = 1
var jumps_left: int = max_jumps
var lives: int = 3
var alive: bool = true

# For dash forward.
var dash_enabled: bool = false
var is_dashing: bool = false
var dash_timer: float = 0.0
var dash_direction: float = 0.0
var last_right_press = -1.0
var last_left_press = -1.0

func jump_side(x):
	velocity.y = JUMP_VELOCITY
	velocity.x = x

func decrease_health():
	lives -= 1
	hurt_sound.play()
	
	# Decrease heart images
	for h in 3:
		if (h < lives):
			hearts[h].show()
		else:
			hearts[h].hide()
	if (lives == 0):
		alive = false
		
func start_dash(direction):
	if is_dashing:
		return
	
	is_dashing = true
	dash_sound.play()
	dash_direction = direction
	dash_timer = dash_duration

# Check if right or left input is clicked twice to dash
func check_double_tap():
	if !dash_enabled:
		return
	var current_time = Time.get_ticks_msec() / 1000.0
	
	if Input.is_action_just_pressed("right"):
		if current_time - last_right_press <= double_tap_time:
			start_dash(1)
			
		last_right_press = current_time
		
	if Input.is_action_just_pressed("left"):
		if current_time - last_left_press <= double_tap_time:
			start_dash(-1)
			
		last_left_press = current_time

# Called every frame. Delta is representing the time that has passed since the previous frame
func _physics_process(delta: float) -> void:
	# Should the player move normally or dash.
	if is_dashing:
		velocity.x = dash_direction * dash_speed
		
		# Decrease timer as time goes on
		dash_timer -= delta
		if dash_timer <= 0:
			is_dashing = false
	else:
		var direction := Input.get_axis("left", "right")
		if direction:
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, 12)
		move_and_slide()
	
	# Check if player alive
	if (!alive) :
		sprite_2d.animation = "dying"
		death_sound.play()
		await get_tree().create_timer(2.0).timeout
		get_tree().reload_current_scene()
		
	# Animations
	if (velocity.x > 1 || velocity.x < -1) :
		sprite_2d.animation = "running"
	else :
		sprite_2d.animation = "default"
		
	# Add the gravity. ERROR: DON'T FORGET TO DISABLE DOUBLE JUMP
	if not is_on_floor():
		# Disable jumps if player just fell off a platform
		if jumps_left == max_jumps:
			jumps_left -= 2
		velocity += get_gravity() * delta
		sprite_2d.animation = "jumping"
	else:
		# Reset jumps when grounded
		jumps_left = max_jumps

	# Handle jump. 
	if Input.is_action_just_pressed("jump") and jumps_left > 0:
		velocity.y = JUMP_VELOCITY
		jump_sound.play()
		jumps_left -= 1
	
	# Flip sprite if player is facing left.
	var isLeft = velocity.x < 0
	sprite_2d.flip_h = isLeft
