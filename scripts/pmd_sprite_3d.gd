class_name PMDSprite3D
extends Sprite3D
## Carregador universal de sprites 8 direcoes no padrao PMDCollab/SpriteCollab.
## Le AnimData.xml automaticamente e escolhe a linha do spritesheet conforme
## o angulo relativo entre a direcao do Pokemon e a camera 2.5D giratoria.

@export_dir var sprite_folder: String = ""
@export var default_anim: String = "Idle"
@export var sprite_pixel_size: float = 0.045
@export var ground_offset_y: float = 0.72
@export var anim_speed_scale: float = 1.0

var facing_dir: Vector3 = Vector3(0.0, 0.0, 1.0)

var _anims: Dictionary = {} # nome -> {width, height, durations: Array[float], texture: Texture2D}
var _current_anim: String = ""
var _frame_index: int = 0
var _frame_timer: float = 0.0
var _loop: bool = true
var _is_playing_oneshot: bool = false

signal oneshot_finished(anim_name: String)


func _ready() -> void:
	# Configuracao visual HD-2D (estilo Octopath Traveler)
	pixel_size = sprite_pixel_size
	billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	shaded = true
	texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	region_enabled = true
	position.y = ground_offset_y

	if sprite_folder != "":
		load_sprite_folder(sprite_folder)
		play(default_anim)


func load_sprite_folder(folder_path: String) -> void:
	sprite_folder = folder_path
	_anims.clear()

	var xml_path := folder_path.path_join("AnimData.xml")
	var parsed := _parse_anim_data(xml_path)

	# Resolve CopyOf e carrega texturas disponiveis na pasta
	for anim_name in parsed.keys():
		var entry: Dictionary = parsed[anim_name]
		var target_name: String = anim_name
		if entry.has("copy_of") and parsed.has(entry["copy_of"]):
			target_name = entry["copy_of"]
			entry = parsed[target_name]

		var tex_path := folder_path.path_join("%s-Anim.png" % target_name)
		if ResourceLoader.exists(tex_path):
			var tex: Texture2D = load(tex_path)
			if tex != null:
				_anims[anim_name] = {
					"width": entry["width"],
					"height": entry["height"],
					"durations": entry["durations"],
					"texture": tex,
				}


func play(anim_name: String, loop: bool = true, force_restart: bool = false) -> void:
	if not _anims.has(anim_name):
		if anim_name != default_anim and _anims.has(default_anim):
			anim_name = default_anim
		else:
			return

	if _current_anim == anim_name and not force_restart:
		return

	_current_anim = anim_name
	_loop = loop
	_is_playing_oneshot = not loop
	_frame_index = 0
	_frame_timer = 0.0
	texture = _anims[anim_name]["texture"]
	_update_region()


func is_playing_oneshot() -> bool:
	return _is_playing_oneshot


func set_facing_direction(world_dir: Vector3) -> void:
	var flat := Vector3(world_dir.x, 0.0, world_dir.z)
	if flat.length_squared() > 0.0001:
		facing_dir = flat.normalized()


func _process(delta: float) -> void:
	if _current_anim == "" or not _anims.has(_current_anim):
		return

	var data: Dictionary = _anims[_current_anim]
	var durations: Array = data["durations"]
	if durations.is_empty():
		return

	_frame_timer += delta * anim_speed_scale
	var current_duration: float = max(0.016, float(durations[_frame_index]))

	if _frame_timer >= current_duration:
		_frame_timer -= current_duration
		_frame_index += 1
		if _frame_index >= durations.size():
			if _loop:
				_frame_index = 0
			else:
				_frame_index = durations.size() - 1
				_is_playing_oneshot = false
				var finished_name := _current_anim
				oneshot_finished.emit(finished_name)

	_update_region()


func _update_region() -> void:
	if _current_anim == "" or not _anims.has(_current_anim):
		return

	var data: Dictionary = _anims[_current_anim]
	var fw: int = data["width"]
	var fh: int = data["height"]
	var dir_row := _compute_direction_row()

	# Protecao caso o spritesheet tenha menos de 8 linhas (ex.: animacoes especiais)
	if texture != null:
		var max_rows := maxi(1, int(texture.get_height() / fh))
		dir_row = clampi(dir_row, 0, max_rows - 1)
		var max_cols := maxi(1, int(texture.get_width() / fw))
		var col := clampi(_frame_index, 0, max_cols - 1)
		region_rect = Rect2(col * fw, dir_row * fh, fw, fh)


func _compute_direction_row() -> int:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return 0

	# Eixos horizontais da camera no plano XZ
	var cam_back := cam.global_transform.basis.z
	cam_back.y = 0.0
	if cam_back.length_squared() < 0.0001:
		return 0
	cam_back = cam_back.normalized()

	var cam_right := cam.global_transform.basis.x
	cam_right.y = 0.0
	cam_right = cam_right.normalized()

	var dot_south := facing_dir.dot(cam_back)
	var dot_east := facing_dir.dot(cam_right)

	# Ordem PMDCollab: 0=S, 1=SE, 2=E, 3=NE, 4=N, 5=NW, 6=W, 7=SW
	var angle := atan2(dot_east, dot_south)
	var sector := int(round(angle / (PI / 4.0)))
	return posmod(sector, 8)


func _parse_anim_data(xml_path: String) -> Dictionary:
	var result: Dictionary = {}
	var parser := XMLParser.new()
	if parser.open(xml_path) != OK:
		push_warning("PMDSprite3D: Nao foi possivel abrir %s" % xml_path)
		return result

	var in_anim := false
	var current_tag := ""
	var anim_name := ""
	var copy_of := ""
	var fw := 32
	var fh := 32
	var durations: Array[float] = []

	while parser.read() == OK:
		var node_type := parser.get_node_type()
		if node_type == XMLParser.NODE_ELEMENT:
			var tag := parser.get_node_name()
			current_tag = tag
			if tag == "Anim":
				in_anim = true
				anim_name = ""
				copy_of = ""
				fw = 32
				fh = 32
				durations = []
		elif node_type == XMLParser.NODE_TEXT and in_anim:
			var text := parser.get_node_data().strip_edges()
			if text == "":
				continue
			match current_tag:
				"Name":
					anim_name = text
				"CopyOf":
					copy_of = text
				"FrameWidth":
					fw = int(text)
				"FrameHeight":
					fh = int(text)
				"Duration":
					# PMDCollab guarda duracao em ticks de 60 FPS
					durations.append(float(text) / 60.0)
		elif node_type == XMLParser.NODE_ELEMENT_END:
			var end_tag := parser.get_node_name()
			if end_tag == "Anim" and in_anim:
				if anim_name != "":
					if copy_of != "":
						result[anim_name] = {"copy_of": copy_of}
					else:
						result[anim_name] = {
							"width": fw,
							"height": fh,
							"durations": durations.duplicate(),
						}
				in_anim = false
			current_tag = ""

	return result
