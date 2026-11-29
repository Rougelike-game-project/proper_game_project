extends Node

class_name InputHandler


var currentGamePhase: GameStates.GamePhases
var currentPlayerState: GameStates.playerStates

var connectedPlayer: Player
var playerAttacks: Array

signal playerDefense(state)
signal playerAttack(attack)


func _init(player) -> void:
	connectedPlayer= player
	playerAttacks = connectedPlayer.possible_attacks
	connectToPlayer()

func connectToPlayer():
	connectedPlayer.backToIdle.connect(playerStateBackToIdle)
	
func _changeGamePhase(newGamePhase):
	currentGamePhase = newGamePhase

	
func playerStateBackToIdle():
	currentPlayerState = GameStates.playerStates.IDLE

func _process(delta: float) -> void:
	if currentGamePhase == GameStates.GamePhases.PlayerDefense:
		if Input.is_action_pressed("dodge") and currentPlayerState == GameStates.playerStates.IDLE:
			currentPlayerState = GameStates.playerStates.DODGE
			playerDefense.emit(currentPlayerState)
			
		elif Input.is_action_pressed("parry") and currentPlayerState != GameStates.playerStates.DODGE:
			currentPlayerState = GameStates.playerStates.PARRY
			playerDefense.emit(currentPlayerState)
			
		elif Input.is_action_just_released("parry") and currentPlayerState == GameStates.playerStates.PARRY:
			currentPlayerState = GameStates.playerStates.IDLE
			playerDefense.emit(currentPlayerState)
	
	elif currentGamePhase == GameStates.GamePhases.PlayerAttack and currentPlayerState != GameStates.playerStates.ATTACKING:
		if Input.is_action_pressed("attack1"):
			currentPlayerState = GameStates.playerStates.ATTACKING
			playerAttack.emit(playerAttacks[0])
			
		elif Input.is_action_pressed("attack2"):
			currentPlayerState = GameStates.playerStates.ATTACKING
			playerAttack.emit(playerAttacks[1])
			
		elif Input.is_action_pressed("attack3"):
			currentPlayerState = GameStates.playerStates.ATTACKING
			playerAttack.emit(playerAttacks[2])
