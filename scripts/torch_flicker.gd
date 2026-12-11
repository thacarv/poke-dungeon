extends OmniLight3D
## Tremulacao organica para tochas, braseiros e a chama do Charmander.

@export var base_energy: float = 2.6
@export var flicker_amount: float = 0.35
@export var flicker_speed: float = 7.5

var _time_offset: float = 0.0


func _ready() -> void:
	_time_offset = randf() * 100.0


func _process(delta: float) -> void:
	_time_offset += delta * flicker_speed
	var wave := sin(_time_offset) * 0.6 + sin(_time_offset * 2.37) * 0.4
	light_energy = max(0.1, base_energy + wave * flicker_amount)
