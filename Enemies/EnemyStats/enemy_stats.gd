extends Resource
class_name enemy_stats

@export var original_health: float
@export var original_stamina: float
@export var original_posture: float
@export var original_delay: float
@export var original_timings : int
@export var gap_curve: Curve											#probability of gaps before attack
@export var original_speed: float = 0.0
