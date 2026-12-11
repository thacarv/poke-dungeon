extends CanvasLayer
## HUD minimalista para o Prototipo 0 (controles + status do Dash).

@export var player_path: NodePath

@onready var _dash_bar: ProgressBar = $Control/MarginContainer/VBoxContainer/DashBar
@onready var _dash_label: Label = $Control/MarginContainer/VBoxContainer/DashLabel


func _ready() -> void:
	if player_path != NodePath(""):
		var player := get_node_or_null(player_path)
		if player != null and player.has_signal("dash_state_changed"):
			player.connect("dash_state_changed", _on_dash_state_changed)
	_dash_bar.value = 100.0
	_dash_label.text = "Dash [Espaco]: Pronto"


func _on_dash_state_changed(cooldown_left: float, cooldown_total: float) -> void:
	if cooldown_left <= 0.01:
		_dash_bar.value = 100.0
		_dash_label.text = "Dash [Espaco]: Pronto"
	else:
		var pct := (1.0 - (cooldown_left / maxf(0.01, cooldown_total))) * 100.0
		_dash_bar.value = pct
		_dash_label.text = "Dash [Espaco]: %.1fs" % cooldown_left
