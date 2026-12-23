class_name Hitbox
extends Area3D
## Caixa de dano reutilizavel. Fica desligada; activate() liga por um instante.
## Ela so avisa quem entrou (body_entered). Quem ela enxerga e definido pela Mask.

signal hit(target: Node3D)

@export var damage: int = 10

var _time_left: float = 0.0
var _already_hit: Array[Node3D] = [] # alvos ja atingidos neste golpe


func _ready() -> void:
	monitoring = false
	body_entered.connect(_on_body_entered)


## Liga a hitbox por "duration" segundos. Chamar de novo reinicia a janela.
func activate(duration: float) -> void:
	_already_hit.clear()
	_time_left = duration
	monitoring = true


func _physics_process(delta: float) -> void:
	if _time_left <= 0.0:
		return
	_time_left -= delta
	if _time_left <= 0.0:
		monitoring = false


func _on_body_entered(body: Node3D) -> void:

	if _already_hit.has(body):
		return
	
	var body_health := body.get_node_or_null("Health") as Health

	if body_health == null:
		push_warning("Health não encontrado: (%s) " % get_path())
		return
	
	body_health.take_damage(damage)
	_already_hit.append(body)
	hit.emit(body)
