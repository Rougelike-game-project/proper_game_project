extends Node

class_name Encounter


var enemies: Array


func _init(enemyTypeList) -> void:
	for i in range(2):
		enemies.append(enemyTypeList[0].new())
		

func getEnemies(): return enemies
