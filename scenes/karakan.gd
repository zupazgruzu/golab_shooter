extends CharacterBody2D

@onready var main = get_node("/root/Main")
@onready var player = get_node("/root/Main/Player")

var explosion_scene := preload("res://scenes/explosion.tscn")
var item_scene := preload("res://scenes/item.tscn")

signal hit_player
#signal pickup

var entered : bool
var speed : int
var direction : Vector2
var alive : bool
var dashing : bool
const DROP_CHANCE : float = 0.2
const BOOST_SPEED : int = 160
const NORMAL_SPEED : int = 80

func _ready() -> void:
	alive = true
	dashing = false
	speed = NORMAL_SPEED
	$AnimatedSprite2D.animation = "run"
	var screen_rect = get_viewport_rect()
	entered = false
	#pick direction for entrance
	var dist = screen_rect.get_center() - position
	#check if need to move horizontally or vertically
	if abs(dist.x) > abs(dist.y):
		#move horizontally
		direction.x = dist.x
		direction.y = 07
	else:
		#move vertically
		direction.x = 0
		direction.y = dist.y
		
func _physics_process(_delta: float) -> void:
	if alive:
		if entered:
			if not dashing:
				direction = player.position - position
		direction = direction.normalized()
		velocity = direction * speed
		move_and_slide()
	else:
		pass
		
func die():
	alive = false
	$AnimatedSprite2D.stop()
	$AnimatedSprite2D.animation = "dead"
	$Area2D/CollisionShape2D.set_deferred("disabled", true)
	var explosion = explosion_scene.instantiate()
	explosion.position = position
	main.call_deferred("add_child", explosion)
	$EnemyDeathSound.play()
	
func _on_entrance_timer_timeout() -> void:
	entered = true

func _on_area_damage_run_body_entered(body: Node2D) -> void:
	if not dashing:
		hit_player.emit()
			
func _on_area_damage_fly_body_entered(body: Node2D) -> void:
	if dashing:
		hit_player.emit()

func _on_area_detection_body_entered(body: Node2D) -> void:
	dashing = true
	speed = BOOST_SPEED
	$DashTimer.start()

func _on_dash_timer_timeout() -> void:
	dashing = false
	speed = NORMAL_SPEED
