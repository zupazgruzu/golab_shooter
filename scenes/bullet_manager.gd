extends Node2D

@onready var bullet_scene := preload("res://scenes/bullet.tscn")

func _on_player_shoot(pos, dir) -> void:
	var bullet = bullet_scene.instantiate()
	add_child(bullet)
	bullet.position = pos
	bullet.direction = dir.normalized()
	bullet.add_to_group("bullets")
