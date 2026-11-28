extends Node

class_name InputHandler


var currentGamePhase: GameStates.GamePhases
var currentPlayerState: GameStates.playerStates


signal playerDefense(state)


func _changeGamePhase(newGamePhase):
	currentGamePhase = newGamePhase

func connectToPlayer(player):
	player.backToIdle.connect(playerStateBackToIdle)
	
func playerStateBackToIdle():
	currentPlayerState = GameStates.playerStates.IDLE

func _process(delta: float) -> void:
	if currentGamePhase == GameStates.GamePhases.PlayerDefense:
		if Input.is_action_pressed("dodge") and currentPlayerState == GameStates.playerStates.IDLE:
			currentPlayerState = GameStates.playerStates.DODGE
			
		elif Input.is_action_pressed("parry") and currentPlayerState != GameStates.playerStates.DODGE:
			currentPlayerState = GameStates.playerStates.PARRY
			
		elif Input.is_action_just_released("parry") and currentPlayerState == GameStates.playerStates.PARRY:
			currentPlayerState = GameStates.playerStates.IDLE
			
		playerDefense.emit(currentPlayerState)
