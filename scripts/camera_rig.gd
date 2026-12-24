extends Node3D
## Camera 2.5D estilo Octopath / Ragnarok:
## - Inclinacao vertical fixa (nao sobe/desce)
## - Rotacao horizontal com Botao Direito (RMB), DESLIGADA por padrao (rotation_enabled)
## - Zoom suave com a roda do mouse

@export var target_path: NodePath
@export var follow_smoothness: float = 10.0
@export var rotation_sensitivity: float = 0.0065
@export var pitch_degrees: float = -35.0
@export var min_zoom: float = 6.5
@export var max_zoom: float = 20.0
@export var zoom_step: float = 1.2
@export var zoom_smoothness: float = 10.0
@export var start_zoom: float = 16.0
@export var rotation_enabled: bool = false # camera fixa por padrao; ligue para girar com o botao direito


var _target: Node3D = null
var _is_rotating: bool = false
var _target_zoom: float = 10.5
var _current_zoom: float = 10.5

@onready var _pitch_pivot: Node3D = $PitchPivot
@onready var _camera: Camera3D = $PitchPivot/Camera3D


func _ready() -> void:
	_target_zoom = start_zoom
	_current_zoom = start_zoom
	if target_path != NodePath(""):
		_target = get_node_or_null(target_path)
	_pitch_pivot.rotation_degrees.x = pitch_degrees
	_camera.fov = 38.0 # FOV mais fechado cria o efeito "diorama" de HD-2D
	_update_camera_distance()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			_is_rotating = mb.pressed and rotation_enabled
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_target_zoom = clampf(_target_zoom - zoom_step, min_zoom, max_zoom)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_target_zoom = clampf(_target_zoom + zoom_step, min_zoom, max_zoom)
	elif event is InputEventMouseMotion and _is_rotating:
		var mm := event as InputEventMouseMotion
		rotation.y -= mm.relative.x * rotation_sensitivity


func _process(delta: float) -> void:
	if _target != null:
		var desired_pos := _target.global_position
		global_position = global_position.lerp(desired_pos, clampf(follow_smoothness * delta, 0.0, 1.0))

	_current_zoom = lerpf(_current_zoom, _target_zoom, clampf(zoom_smoothness * delta, 0.0, 1.0))
	_update_camera_distance()


func _update_camera_distance() -> void:
	_camera.position = Vector3(0.0, 0.0, _current_zoom)
