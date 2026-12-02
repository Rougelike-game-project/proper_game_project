extends Node

class_name InputHandler


var currentGamePhase: GameStates.GamePhases
var currentPlayerState: GameStates.playerStates

var connectedPlayer: Player
var playerAttacks: Array

signal playerDefense(state)														#sends signal to player that he is in chosen defensive state
signal playerAttack(attack)														#sends signal to GameMaster that player will do a certain attack


func _init(player) -> void:
	connectedPlayer= player
	playerAttacks = connectedPlayer.possible_attacks
	playerStateBackToIdle()
	connectToPlayer()

func connectToPlayer():
	connectedPlayer.backToIdle.connect(playerStateBackToIdle)
	
func _changeGamePhase(newGamePhase):
	currentGamePhase = newGamePhase


func playerStateBackToIdle():
	currentPlayerState = GameStates.playerStates.IDLE

func _process(_delta: float) -> void:
	if currentGamePhase == GameStates.GamePhases.PlayerDefense:																	#this pary only happens when player is defending
		if Input.is_action_pressed("dodge") and currentPlayerState == GameStates.playerStates.IDLE:								#if player is IDLE and clicks dodge he has a DODGE state
			currentPlayerState = GameStates.playerStates.DODGE
			playerDefense.emit(currentPlayerState)
			
		elif Input.is_action_pressed("parry") and currentPlayerState != GameStates.playerStates.DODGE:							#if player is IDLE or is in PARRY state he goes into PARRY state or continues this state
			currentPlayerState = GameStates.playerStates.PARRY
			playerDefense.emit(currentPlayerState)
			
		elif Input.is_action_just_released("parry") and currentPlayerState == GameStates.playerStates.PARRY:					#if player releases parry his state chenges into IDLE
			currentPlayerState = GameStates.playerStates.IDLE
			playerDefense.emit(currentPlayerState)
	
	elif currentGamePhase == GameStates.GamePhases.PlayerAttack and currentPlayerState != GameStates.playerStates.ATTACKING:	#this part only happens when player phase is attack and he is not in ATTACKING state
		if Input.is_action_pressed("attack1"):																					#player attacks with attack1
			currentPlayerState = GameStates.playerStates.ATTACKING
			playerAttack.emit(playerAttacks[0])
			
		elif Input.is_action_pressed("attack2"):																					#player attacks with attack2
			currentPlayerState = GameStates.playerStates.ATTACKING
			playerAttack.emit(playerAttacks[1])
			
		elif Input.is_action_pressed("attack3"):																					#player attacks with attack3
			currentPlayerState = GameStates.playerStates.ATTACKING
			playerAttack.emit(playerAttacks[2])
