extends Node3D
class_name Portal

var random: RandomNumberGenerator = RandomNumberGenerator.new()
var number_of_enemies: int = 3
@export var enemy_scene : PackedScene
var game_master : Game_Master
@export var enemy_line: Curve3D
var spawn_position : Array

func get_spawn_position(enemies):
	var spawn_pos: Array
	var length: float = enemy_line.get_baked_length()
	match enemies: #przypisanie spawn pointów w zależnośći od liczby przeciwników
		1:
			spawn_pos.append(length*0.5*random.randf_range(0.95, 1.05))
		2:
			spawn_pos.append(length*0.3333333333333*random.randf_range(0.95, 1.05))
			spawn_pos.append(length*0.6666666666667*random.randf_range(0.95, 1.05))
		3:
			spawn_pos.append(length*0.25*random.randf_range(0.95, 1.05))
			spawn_pos.append(length*0.5*random.randf_range(0.95, 1.05))
			spawn_pos.append(length*0.75*random.randf_range(0.95, 1.05))
		4:
			spawn_pos.append(max(0, 0.01*random.randf_range(0.95, 1.05)))
			spawn_pos.append(length*0.3333333333333*random.randf_range(0.95, 1.05))
			spawn_pos.append(length*0.6666666666667*random.randf_range(0.95, 1.05))
			spawn_pos.append(min(length, length*random.randf_range(0.95, 1.05)))
		5:
			spawn_pos.append(max(0, 0.01*random.randf_range(0.95, 1.05)))
			spawn_pos.append(length*0.25*random.randf_range(0.95, 1.05))
			spawn_pos.append(length*0.5*random.randf_range(0.95, 1.05))
			spawn_pos.append(length*0.75*random.randf_range(0.95, 1.05))
			spawn_pos.append(min(length, length*random.randf_range(0.95, 1.05)))
	print(spawn_pos)
	return spawn_pos
	
func spawn_enemies(spawn_pos):
	for i in range (0,number_of_enemies):
		print(i, spawn_pos[i])
		var enemy = enemy_scene.instantiate() #utwórz przeciwnika z sceny wgranej w exporcie
		add_child(enemy)
		enemy.position = Vector3(enemy_line.get_point_position(1).x+spawn_pos[i], enemy_line.get_point_position(1).y, enemy_line.get_point_position(1).z) #ustaw pozycje przeciwnika na portal
		print(enemy.position)

func _ready() -> void:  #Przygotowanie i rozpoczęcie timera
	$Timer.start()
	game_master = Game_Master.new()
	add_child(game_master)
	spawn_position = get_spawn_position(number_of_enemies)
	

func _on_timer_timeout() -> void: #Po każdym wykonaniu timera
	spawn_enemies(spawn_position)
	game_master.start_combat()
	
