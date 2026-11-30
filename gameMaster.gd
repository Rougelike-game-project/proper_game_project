extends Node
class_name Game_Master

var player: Player
var enemies: Array = []															#list af all enemies attacking the player
var enemies_stamina: Array = []													#list that stores enemies stamina for the purpouse of choosing the attacker

var previous_attacker: Enemy													#stores information about which enemy attacked just before(may change to object reference)
var repeat_multiplier: float = 3												#determines how likely the enemy will attack in a row

var frame: int = 0																#tells game master what frame of attack the enemy is on
var elapsed_time: float = 0														#used to get the frame

var current_attack: Attack														#tells game master what attack the enemy is performing
var attacking_enemy: Enemy

var encounter: Encounter
var currentPhase: GameStates.GamePhases

signal phaseChange(newPhase)


func _changePhase(newPhase):
	currentPhase = newPhase

func count_array(array):
	var count = 0.0
	for i in array:
		count = count + i
	return count>0


func attack_player():															#based on enemy stamina levels determines which enemy will attack the player and what attack he will use
	previous_attacker = null
	enemies_stamina.clear()
	for enemy in enemies:
		enemies_stamina.append(max(0, enemy.get_stamina()))
		
	var random = RandomNumberGenerator.new()
	while count_array(enemies_stamina):
		var attacker = enemies[random.rand_weighted(enemies_stamina)]
		var attack = attacker.calculate_points()
		current_attack = attack[1]
		
		var delay = attacker.get_base_delay() / attack[0]
		await get_tree().create_timer(delay).timeout
		
		await attacker.make_attack(attack[1])
		await get_tree().create_timer(attack[1].get_length()/60).timeout	#later will be deleted possibly
		
		previous_attacker = attacker
		
		enemies_stamina.clear()
		for e in enemies:
			enemies_stamina.append(max(0, e.get_stamina()))
		if previous_attacker != null:
			enemies_stamina[enemies_stamina.find(previous_attacker)] *= repeat_multiplier
				
	print("NO STAMINA")
	phaseChange.emit(GameStates.GamePhases.PlayerAttack)
	print("NOW YOU ATTACK")
	await get_tree().create_timer(2).timeout
	print("FUCK YOU ATTACK OVER")
	reset_enemies()
	phaseChange.emit(GameStates.GamePhases.PlayerDefense)


func reset_enemies():															#after the end of a turn all enemies that are alive are going to be reset(chances of an attack, stamina, posture(idk about this one))
	for enemy in enemies:
		await enemy.reset_state()

func connect_to_enemies():
	for enemy in enemies:
		enemy.attack_signal.connect(_on_enemy_making_an_attack)

func _on_enemy_making_an_attack(time_to_hit, damage, enemy):
	await get_tree().create_timer(time_to_hit/60).timeout
	attacking_enemy = enemy
	player.compare_states(damage)

func _player_reaction(effects):
	attacking_enemy.player_reaction(effects)
	
func _player_attack(attack):
	print(attack.getName())


func start_combat() -> void:
	player = Player.new()
	add_child(player)
	
	player.dodge.connect(_player_reaction)
	player.block.connect(_player_reaction)
	player.parry.connect(_player_reaction)
	player.perfrctParry.connect(_player_reaction)
	player.idle.connect(_player_reaction)
	
	player.inputHandler.playerAttack.connect(_player_attack)
	
	encounter = Encounter.new([Bob])
	enemies = encounter.getEnemies()
	connect_to_enemies()
	
	phaseChange.connect(player.inputHandler._changeGamePhase)
	phaseChange.connect(self._changePhase)
	
	phaseChange.emit(GameStates.GamePhases.PlayerDefense)
	for i in range(2):
		await attack_player()
		print("===========")
		await get_tree().create_timer(5).timeout


func _process(delta: float) -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and event.keycode == KEY_SPACE:
			print("SPACE")
