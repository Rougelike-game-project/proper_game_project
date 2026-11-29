extends Node

class_name Player


var current_health: float
var current_stamina: float

var inputHandler: InputHandler
var playerState: GameStates.playerStates = GameStates.playerStates.IDLE

var player_character_stats: player_stats
var current_weapon_stats: weapon_stats

var elapsed_time: float = 0
var elapsed_ticks: int = 0

var possible_attacks: Array


signal backToIdle()

signal perfrctParry()
signal parry()
signal block()

signal dodge()

signal idle()


func _init() -> void:
	possible_attacks.append(Slam.new())
	possible_attacks.append(Slash.new())
	possible_attacks.append(Pierce.new())
	
	inputHandler = InputHandler.new(self)
	inputHandler.playerDefense.connect(_change_state)
	
	current_health = player_character_stats.original_health
	current_stamina = player_character_stats.original_stamina

func _change_state(newState):
	if newState != playerState and newState != GameStates.playerStates.IDLE: playerState = newState
	elif playerState == GameStates.playerStates.PARRY and newState == GameStates.playerStates.IDLE: 
		playerState = newState
		print("Just ended blocking")
	elif newState == playerState and newState == GameStates.playerStates.PARRY: pass


func compare_states(damage):
	if playerState	== GameStates.playerStates.IDLE:
		check_idle(damage)
	elif playerState == GameStates.playerStates.DODGE:
		check_dodge()
	elif playerState == GameStates.playerStates.PARRY:
		check_parry()

func check_idle(damage):
	print("YOU GOT DAMAGED: ", damage)
	idle.emit()

func check_dodge():
	var dodgeBonus: float = player_character_stats.dodge_curve.sample_baked(elapsed_ticks/player_character_stats.dodge_ticks)
	print("DODGE BONUS: ", dodgeBonus)
	dodge.emit()

func check_parry():
	if elapsed_ticks <= current_weapon_stats.p_parry_ticks:
		print("You did a perfect parry")
		perfrctParry.emit()
	elif elapsed_ticks <= current_weapon_stats.parry_ticks:
		print("You did a parry")
		parry.emit()
	else:
		print("You did a block")
		block.emit()


func check_end_state():
	if playerState == GameStates.playerStates.DODGE:
		if elapsed_ticks > player_character_stats.dodge_ticks:
			playerState = GameStates.playerStates.IDLE
			backToIdle.emit()

func _process(delta: float) -> void:
	elapsed_time += delta
	if elapsed_time*60 >= 1:
		elapsed_ticks += 1
		elapsed_time = 0
	check_end_state()
