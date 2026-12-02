extends Node

class_name Player


var current_health: float
var current_stamina: float

var inputHandler: InputHandler													#function that handles player input
var playerState: GameStates.playerStates = GameStates.playerStates.IDLE			#current player state (used here to determine parry/dodge interaction)

@export var player_character_stats: player_stats										#statistics of a chosen player character
@export var current_weapon_stats: weapon_stats											#statistics of a chosed weapon

var elapsed_time: float = 0														#used to calculate ticks
var elapsed_ticks: int = 0														#used to detemine when current player state ands and to determie what type of parry/dodge player will do

var possible_attacks: Array														#list of all possible player attacks


signal backToIdle()																#signals InputHandler that the player state is back to idle

signal perfrctParry()															#signals GameMaster that player did a perfect parry
signal parry()																	#signals GameMaster that player did a normal parry
signal block()																	#signals GameMaster that player did a block

signal dodge()																	#signals GameMaster that player did a dodge (could add dodge effect inside)

signal idle()																	#signals GameMaster thta player did nothing


func _init() -> void:
	possible_attacks.append(Slam.new())
	possible_attacks.append(Slash.new())
	possible_attacks.append(Pierce.new())
	
	inputHandler = InputHandler.new(self)										#creates new InputHandler and connects the needed signals
	inputHandler.playerDefense.connect(_change_state)
	add_child(inputHandler)
	
	
	player_character_stats = preload("res://Player/characters/Stats/PlayerStats.tres").duplicate()
	current_weapon_stats = preload("res://Player/weapons/Stats/weaponStats.tres").duplicate()
	
	current_health = player_character_stats.original_health
	current_stamina = player_character_stats.original_stamina

func _change_state(newState):
	if newState != playerState and newState != GameStates.playerStates.IDLE: 							#changes player state from IDLE to PARRY, DODGE or ATTACKING
		playerState = newState
		elapsed_ticks = 0
	elif playerState == GameStates.playerStates.PARRY and newState == GameStates.playerStates.IDLE: 	#changes player state from PARRY to IDLE when player stops holding parry key
		playerState = newState
		elapsed_ticks = 0
		print("Just stopped blocking")
	elif newState == playerState and newState == GameStates.playerStates.PARRY: pass					#keeps player state PARRY if parry button is being held


func compare_states(damage):													#compare player state to determine what will the player reaction be to enemy attack
	if playerState	== GameStates.playerStates.IDLE:
		check_idle(damage)
	elif playerState == GameStates.playerStates.DODGE:
		check_dodge()
	elif playerState == GameStates.playerStates.PARRY:
		check_parry()

func check_idle(damage):														#player was in IDLE state so he is damaged and the function generates idle signal for GameMaster
	print("YOU GOT DAMAGED: ", damage)
	idle.emit()

func check_dodge():																#player was in DODGE state so he dodges and sends dodge signal for GameMaster
	var dodgeBonus: float = player_character_stats.dodge_curve.sample_baked(elapsed_ticks/player_character_stats.dodge_ticks)
	print("DODGE BONUS: ", dodgeBonus)
	dodge.emit()

func check_parry():																#player was in PARRY state so he parries and depending on the timing gets perfect parry, normal parry or block and sends corresponding signal for GameMaster
	if elapsed_ticks <= current_weapon_stats.p_parry_ticks:
		print("You did a perfect parry")
		perfrctParry.emit()
	elif elapsed_ticks <= current_weapon_stats.parry_ticks:
		print("You did a parry")
		parry.emit()
	else:
		print("You did a block")
		block.emit()


func check_end_state():															#checks if the player state can end right now (used for DODGE and ATTACKING state as for now)
	if playerState == GameStates.playerStates.DODGE:
		if elapsed_ticks > player_character_stats.dodge_ticks:
			playerState = GameStates.playerStates.IDLE
			backToIdle.emit()

func _process(delta: float) -> void:											#calculates for how many ticks the current state is being held
	elapsed_time += delta
	if elapsed_time*60 >= 1:
		elapsed_ticks += 1
		elapsed_time = 0
	check_end_state()
