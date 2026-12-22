extends CharacterBody3D
## Gengar Mini-Boss (versao inicial do Prototipo 0):
## Acompanha o jogador com o olhar em 8 direcoes enquanto circula pela arena.
## Na Parte 2 do Prototipo 0, recebera HP, barra de Stagger/Break e telegraficos FFXIV.

@export var player_path: NodePath

var _player: Node3D = null
@onready var _sprite: PMDSprite3D = $PMDSprite3D
@onready var _health: Health = $Health


func _ready() -> void:
	if player_path != NodePath(""):
		_player = get_node_or_null(player_path)
	
	# Liga os sinais do Health as funcoes abaixo (o morador escutando a campainha).
	_health.changed.connect(_on_health_changed)
	_health.died.connect(_on_health_died)


func _on_health_changed(current: int, maximum: int) -> void:
	print("[TESTE] Gengar HP: %d/%d" % [current, maximum])


func _on_health_died() -> void:
	print("[TESTE] Gengar morreu (died)")


# DEBUG TEMPORARIO (remover depois do teste): T = dano 60, Y = dano negativo
func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.keycode == KEY_T:
		_health.take_damage(60)
	elif key.keycode == KEY_Y:
		_health.take_damage(-10)


func _process(_delta: float) -> void:
	if _player == null:
		return
	var to_player := _player.global_position - global_position
	to_player.y = 0.0
	if to_player.length_squared() > 0.01:
		_sprite.set_facing_direction(to_player.normalized())
