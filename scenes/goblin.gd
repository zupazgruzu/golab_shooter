extends CharacterBody2D

@onready var main = get_node("/root/Main")
@onready var player = get_node("/root/Main/Player")

var explosion_scene := preload("res://scenes/explosion.tscn")
var item_scene := preload("res://scenes/item.tscn")

signal hit_player
signal pickup

var entered : bool
var speed : int = 100
var direction : Vector2
var alive : bool
const DROP_CHANCE : float = 0.2

func _ready() -> void:
	alive = true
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
	if randf() <= DROP_CHANCE:
		drop_item()
	$EnemyDeathSound.play()
	
func drop_item():
	var item = item_scene.instantiate()
	item.picked_up.connect(picked_up_item)
	item.position = position
	item.item_type = randi_range(0, 2)
	main.call_deferred("add_child", item)
	item.add_to_group("items")
	$ItemDropSound.play()

func picked_up_item():
	pickup.emit()
	
func _on_entrance_timer_timeout() -> void:
	entered = true

func _on_area_2d_body_entered(_body) -> void:
	hit_player.emit()
