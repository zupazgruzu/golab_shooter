extends CharacterBody2D

signal shoot

const NORMAL_SHOT : float = 0.5
const FAST_SHOT : float = 0.1
const START_SPEED : int = 200
const BOOST_SPEED : int = 400
var speed : int
var can_shoot : bool
var screen_size : Vector2
var facing : Vector2

func _ready():
	screen_size = get_viewport_rect().size

func reset():
	facing[0] = 0
	facing[1] = 1
	can_shoot = true
	position = screen_size / 2
	speed = START_SPEED
	$ShotTimer.wait_time = NORMAL_SHOT

func get_input():
	#keyboard input
	var input_dir = Input.get_vector("left", "right", "up", "down")
	velocity = input_dir.normalized() * speed
	
	if input_dir != Vector2.ZERO:
		facing = input_dir
	if Input.is_key_pressed(KEY_SPACE) and can_shoot:
		shoot.emit(position, facing)
		can_shoot = false
		$ShotTimer.start()
		$ShootSound.play()
	
func _physics_process(_delta: float) -> void:
	#player movement
	get_input()
	move_and_slide()
	
	#limit movement to window size
	position = position.clamp(Vector2.ZERO, screen_size)
	
	#player animation
	var angle = facing.angle() / (PI / 2)
	angle = wrapi(int(angle), 0, 4)
	
	$AnimatedSprite2D.animation = "walk" + str(angle)
	
	if velocity.length() != 0:
		$AnimatedSprite2D.play()
		if !$WalkSound.playing:
			$WalkSound.play()
	else:
		$AnimatedSprite2D.stop()
		$AnimatedSprite2D.frame = 1
		$WalkSound.stop()
		
func boost():
	$BoostTimer.start()
	speed = BOOST_SPEED
	
func fast_fire():
	$FastFireTimer.start()
	$ShotTimer.wait_time = FAST_SHOT

func _on_shot_timer_timeout() -> void:
	can_shoot = true

func _on_boost_timer_timeout() -> void:
	speed = START_SPEED

func _on_fast_fire_timer_timeout() -> void:
	$ShotTimer.wait_time = NORMAL_SHOT
