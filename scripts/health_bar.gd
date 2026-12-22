class_name HealthBar
extends Control
## Barra de vida reutilizavel: mostra o Health atribuido em "health" (pelo Inspector).
## So escuta o sinal changed; nao sabe quem e o dono da vida (boss, mob, aliado...).

@export var health: Health
@export var display_name: String = "Gengar"

@onready var _bar: ProgressBar = $ProgressBar
@onready var _label: Label = $HpLabel


func _ready() -> void:
	_bar.show_percentage = false
	if health == null:
		push_warning("HealthBar: health não é um valor válido. Atribua um valor em HealthBar seguindo o caminho: (%s)" % get_path())
		return
	# Primeiro conecta, depois le: assim funciona em qualquer ordem de _ready.
	health.changed.connect(_on_health_changed)
	_on_health_changed(health.current_hp, health.max_hp)


func _on_health_changed(current: int, maximum: int) -> void:
	_bar.max_value = maximum
	_bar.value = current
	_label.text = "%s HP: %d/%d" % [display_name, current, maximum]
