class_name Health
extends Node
## Componente reutilizavel de vida (Player, Gengar, mobs...).
## Avisa por sinais: quem se importa (HUD, boss, drops) escuta, o Health nao conhece ninguem.

signal changed(current: int, maximum: int)
signal died

@export_range(1, 9999, 1, "or_greater") var max_hp: int = 100

var current_hp: int


func _ready() -> void:
	current_hp = max_hp
	
	changed.emit(current_hp, max_hp)


func take_damage(amount: int) -> void:
	# Valor negativo = bug em quem calculou o dano (ex.: formula de defesa). Avisa e ignora.
	if amount < 0:
		push_warning("take_damage recebeu valor menor que zero: %d" % amount)
		return

	# Ja esta morto: ignora, para o sinal died sair uma unica vez.
	if current_hp == 0:
		return

	current_hp = maxi(current_hp - amount, 0)
	changed.emit(current_hp, max_hp)

	if current_hp == 0:
		died.emit()
