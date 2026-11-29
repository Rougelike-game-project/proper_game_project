extends CharacterBody3D

var stats: enemy_stats

var current_speed


func _init() -> void:
	stats = preload("res://Enemies/EnemyStats/BobStats.tres").duplicate() 
	current_speed = stats.original_speed #ustawienie prędkości użytej do "animacji" podejścia (na później)
