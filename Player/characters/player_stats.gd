extends Resource

class_name player_stats

@export 
var original_health: float
@export
var original_stamina: float

@export_range(0, 60, 1)
var dodge_ticks: float
@export 
var dodge_curve: Curve
