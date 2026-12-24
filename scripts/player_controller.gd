extends CharacterBody3D
## Controlador do Charmander no Prototipo 0:
## - Movimento WASD relativo a rotacao da camera 2.5D
## - Dash responsivo no Espaco com cooldown
## - Ataque basico de teste no 1 mirando na direcao do mouse no chao

@export var move_speed: float = 5.6
@export var dash_speed: float = 15.0
@export var dash_duration: float = 0.20
@export var dash_cooldown: float = 1.0
@export var attack_offset: float = 1.0 # distancia da hitbox a frente do Charmander
@export var attack_duration: float = 0.2 # quanto tempo a hitbox fica ligada
@export var attack_1_cooldown: float = 1
@export var attack_hit_delay: float = 0.24 # atraso entre apertar a tecla e a hitbox ligar (HitFrame da animacao)
@export var hit_effect: PackedScene # efeito de impacto do ataque 1 (arrastar no Inspector)

var _dash_timer: float = 0.0
var _dash_cd_timer: float = 0.0
var _dash_dir: Vector3 = Vector3.ZERO
var _facing_dir: Vector3 = Vector3(0.0, 0.0, 1.0)
var _attack_1_cd_timer: float = 0.0

@onready var _sprite: PMDSprite3D = $PMDSprite3D
@onready var _attack_hitbox: Hitbox = $AttackHitbox

signal dash_state_changed(cooldown_left: float, cooldown_total: float)


func _ready() -> void:
	_sprite.oneshot_finished.connect(_on_sprite_oneshot_finished)
	_attack_hitbox.hit.connect(_on_attack_hit)


func _physics_process(delta: float) -> void:
	if _dash_cd_timer > 0.0:
		_dash_cd_timer = maxf(0.0, _dash_cd_timer - delta)
		dash_state_changed.emit(_dash_cd_timer, dash_cooldown)
	
	if _attack_1_cd_timer > 0.0:
		_attack_1_cd_timer = maxf(0.0, _attack_1_cd_timer - delta)

    
	var move_dir := _get_camera_relative_input()

	# Dash (Espaco)
	if Input.is_action_just_pressed("dash") and _dash_cd_timer <= 0.0 and _dash_timer <= 0.0:
		_dash_dir = move_dir if move_dir.length_squared() > 0.01 else _facing_dir
		_dash_timer = dash_duration
		_dash_cd_timer = dash_cooldown
		_facing_dir = _dash_dir
		_sprite.set_facing_direction(_facing_dir)
		_sprite.play("Hop", false, true)
		dash_state_changed.emit(_dash_cd_timer, dash_cooldown)

	_attack_1()

	# Movimento horizontal
	if _dash_timer > 0.0:
		_dash_timer -= delta
		velocity.x = _dash_dir.x * dash_speed
		velocity.z = _dash_dir.z * dash_speed
	elif move_dir.length_squared() > 0.01:
		_facing_dir = move_dir
		_sprite.set_facing_direction(_facing_dir)
		velocity.x = move_dir.x * move_speed
		velocity.z = move_dir.z * move_speed
		if not _sprite.is_playing_oneshot():
			_sprite.play("Walk", true)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 10.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 10.0 * delta)
		if not _sprite.is_playing_oneshot():
			_sprite.play("Idle", true)

	# Gravidade simples
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = 0.0

	move_and_slide()


func _on_attack_hit(target: Node3D) -> void:
	if hit_effect == null:
		return # efeito e opcional: sem cena atribuida, o golpe so nao tem visual

	# Direcao horizontal do Charmander ate o alvo (comprimento 1).
	var to_target := target.global_position - global_position
	to_target.y = 0.0
	var dir := to_target.normalized()

	var fx := hit_effect.instantiate() as VFXController
	fx.one_shot = true # toca uma vez, em vez de repetir em loop
	fx.autoplay = false
	get_tree().current_scene.add_child(fx)

	# Caixa de ataque no mundo: centro e metade do tamanho (a caixa nao gira).
	var box := _attack_hitbox.get_node("CollisionShape3D") as CollisionShape3D
	var box_center := box.global_position
	var box_half := (box.shape as BoxShape3D).size / 2.0

	var contact := target.global_position.clamp(box_center - box_half, box_center + box_half) # O ponto de contato está entre o bottom e o top da caixa
	contact.y = box_center.y
	fx.global_position = contact

	fx.rotation.y = atan2(-dir.z, dir.x) + PI # o efeito aponta ao longo do eixo X local
	fx.play()
	get_tree().create_timer(0.5).timeout.connect(fx.queue_free)


func _on_sprite_oneshot_finished(_anim_name: String) -> void:
	if velocity.length_squared() > 0.1:
		_sprite.play("Walk", true)
	else:
		_sprite.play("Idle", true)


func _get_camera_relative_input() -> Vector3:
	var input_x := Input.get_axis("move_left", "move_right")
	var input_y := Input.get_axis("move_forward", "move_back")
	if absf(input_x) < 0.01 and absf(input_y) < 0.01:
		return Vector3.ZERO

	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return Vector3(input_x, 0.0, input_y).normalized()

	var cam_right := cam.global_transform.basis.x
	cam_right.y = 0.0
	cam_right = cam_right.normalized()

	var cam_back := cam.global_transform.basis.z
	cam_back.y = 0.0
	cam_back = cam_back.normalized()

	return (cam_right * input_x + cam_back * input_y).normalized()


func _get_mouse_ground_direction() -> Vector3:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return _facing_dir

	var mouse_pos := get_viewport().get_mouse_position()
	var ray_origin := cam.project_ray_origin(mouse_pos)
	var ray_dir := cam.project_ray_normal(mouse_pos)
	var ground_plane := Plane(Vector3.UP, global_position.y)
	var hit: Variant = ground_plane.intersects_ray(ray_origin, ray_dir)
	if hit is Vector3:
		var delta_vec: Vector3 = hit - global_position
		delta_vec.y = 0.0
		if delta_vec.length_squared() > 0.01:
			return delta_vec.normalized()
	return _facing_dir

func _attack_1():
	# Ataque de teste (tecla 1) mirando no cursor do mouse no chao
	if _attack_1_cd_timer > 0.0:
		return

	if Input.is_action_just_pressed("skill_1"):
		
		_attack_1_cd_timer = attack_1_cooldown
		var aim_dir := _get_mouse_ground_direction()
		if aim_dir.length_squared() > 0.01:
			_facing_dir = aim_dir
			_sprite.set_facing_direction(_facing_dir)
		_sprite.play("Attack", false, true)
		
		_attack_hitbox.position = _facing_dir * attack_offset
		await get_tree().create_timer(attack_hit_delay).timeout
		_attack_hitbox.activate(attack_duration)


	