extends Node3D
## Monta proceduralmente o visual da sala 2.5D (chao texturizado, pilares,
## paredes com colisao e braseiros com luz quente estilo Octopath Traveler).
## Assim o prototipo ja abre pronto e bonito sem depender de assets pesados.

@export var arena_half_size: float = 11.0
@export var wall_height: float = 3.2


func _ready() -> void:
	_build_floor()
	_build_walls()
	_build_pillars_and_torches()
	_build_center_rune()


func _build_floor() -> void:
	var floor_body := StaticBody3D.new()
	floor_body.name = "Floor"
	add_child(floor_body)

	var mesh_inst := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(arena_half_size * 2.0, 0.5, arena_half_size * 2.0)
	mesh_inst.mesh = box
	mesh_inst.position = Vector3(0.0, -0.25, 0.0)

	# Textura procedural de pedra escura para o chao
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	noise.frequency = 0.08

	var noise_tex := NoiseTexture2D.new()
	noise_tex.width = 512
	noise_tex.height = 512
	noise_tex.seamless = true
	noise_tex.noise = noise

	var color_ramp := Gradient.new()
	color_ramp.set_color(0, Color(0.12, 0.13, 0.18))
	color_ramp.set_color(1, Color(0.20, 0.22, 0.29))
	noise_tex.color_ramp = color_ramp

	var mat := StandardMaterial3D.new()
	mat.albedo_texture = noise_tex
	mat.uv1_scale = Vector3(4.0, 4.0, 1.0)
	mat.roughness = 0.88
	mesh_inst.material_override = mat
	floor_body.add_child(mesh_inst)

	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box.size
	col.shape = shape
	col.position = Vector3(0.0, -0.25, 0.0)
	floor_body.add_child(col)


func _build_walls() -> void:
	var wall_mat := StandardMaterial3D.new()
	wall_mat.albedo_color = Color(0.14, 0.15, 0.21)
	wall_mat.roughness = 0.92

	var thickness := 1.0
	var span := arena_half_size * 2.0 + thickness * 2.0

	var specs := [
		{"name": "WallNorth", "pos": Vector3(0.0, wall_height * 0.5, -arena_half_size - thickness * 0.5), "size": Vector3(span, wall_height, thickness)},
		{"name": "WallSouth", "pos": Vector3(0.0, 0.4, arena_half_size + thickness * 0.5), "size": Vector3(span, 0.8, thickness)},
		{"name": "WallWest", "pos": Vector3(-arena_half_size - thickness * 0.5, wall_height * 0.5, 0.0), "size": Vector3(thickness, wall_height, span)},
		{"name": "WallEast", "pos": Vector3(arena_half_size + thickness * 0.5, wall_height * 0.5, 0.0), "size": Vector3(thickness, wall_height, span)},
	]

	for s in specs:
		var body := StaticBody3D.new()
		body.name = s["name"]
		body.position = s["pos"]
		add_child(body)

		var mesh_inst := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = s["size"]
		mesh_inst.mesh = box
		mesh_inst.material_override = wall_mat
		body.add_child(mesh_inst)

		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = s["size"]
		col.shape = shape
		body.add_child(col)


func _build_pillars_and_torches() -> void:
	var pillar_mat := StandardMaterial3D.new()
	pillar_mat.albedo_color = Color(0.22, 0.24, 0.31)
	pillar_mat.roughness = 0.85

	var flame_mat := StandardMaterial3D.new()
	flame_mat.albedo_color = Color(1.0, 0.65, 0.2)
	flame_mat.emission_enabled = true
	flame_mat.emission = Color(1.0, 0.48, 0.12)
	flame_mat.emission_energy_multiplier = 3.2

	var torch_script: Script = load("res://scripts/torch_flicker.gd")

	var positions := [
		Vector3(-6.5, 0.0, -6.5),
		Vector3(6.5, 0.0, -6.5),
		Vector3(-6.5, 0.0, 6.5),
		Vector3(6.5, 0.0, 6.5),
	]

	for i in range(positions.size()):
		var pos: Vector3 = positions[i]
		var pillar := StaticBody3D.new()
		pillar.name = "Pillar_%d" % i
		pillar.position = pos
		add_child(pillar)

		# Coluna de pedra
		var col_mesh := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.55
		cyl.bottom_radius = 0.68
		cyl.height = 2.4
		col_mesh.mesh = cyl
		col_mesh.position.y = 1.2
		col_mesh.material_override = pillar_mat
		pillar.add_child(col_mesh)

		# Colisao do pilar
		var col_shape := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = 0.68
		shape.height = 2.4
		col_shape.shape = shape
		col_shape.position.y = 1.2
		pillar.add_child(col_shape)

		# Chama brilhante no topo (ativa Bloom/Glow)
		var flame := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.26
		sphere.height = 0.55
		flame.mesh = sphere
		flame.position.y = 2.65
		flame.material_override = flame_mat
		flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pillar.add_child(flame)

		# Luz dinamica quente com sombras
		var light := OmniLight3D.new()
		light.name = "TorchLight_%d" % i
		light.position.y = 2.9
		light.light_color = Color(1.0, 0.62, 0.28)
		light.light_energy = 3.2
		light.omni_range = 11.5
		light.omni_attenuation = 1.35
		light.shadow_enabled = true
		light.set_script(torch_script)
		light.set("base_energy", 3.2)
		light.set("flicker_amount", 0.45)
		pillar.add_child(light)


func _build_center_rune() -> void:
	# Anel decorativo sutil no centro da arena para leitura espacial estilo FFXIV
	var ring := MeshInstance3D.new()
	ring.name = "CenterRune"
	var torus := TorusMesh.new()
	torus.inner_radius = 3.7
	torus.outer_radius = 3.95
	ring.mesh = torus
	ring.position = Vector3(0.0, 0.02, 0.0)
	ring.scale = Vector3(1.0, 0.08, 1.0)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.35, 0.28, 0.55)
	mat.emission_enabled = true
	mat.emission = Color(0.45, 0.25, 0.85)
	mat.emission_energy_multiplier = 0.8
	ring.material_override = mat
	add_child(ring)
