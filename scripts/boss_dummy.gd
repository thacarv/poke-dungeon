extends CharacterBody3D
## Gengar Mini-Boss (versao inicial do Prototipo 0):
## Acompanha o jogador com o olhar em 8 direcoes enquanto circula pela arena.
## Na Parte 2 do Prototipo 0, recebera HP, barra de Stagger/Break e telegraficos FFXIV.

@export var player_path: NodePath

var _player: Node3D = null
@onready var _sprite: PMDSprite3D = $PMDSprite3D


func _ready() -> void:
	if player_path != NodePath(""):
		_player = get_node_or_null(player_path)


func _process(_delta: float) -> void:
	if _player == null:
		return
	var to_player := _player.global_position - global_position
	to_player.y = 0.0
	if to_player.length_squared() > 0.01:
		_sprite.set_facing_direction(to_player.normalized())
