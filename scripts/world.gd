extends Node3D

var time_of_day := "День"
var weather := "Снегопад"
var vehicle: CharacterBody3D
var camera: Camera3D
var snow_count := 0
var snow_label: Label

func _ready() -> void:
	_build_world()

func _mat(color: Color, roughness := 0.9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	return m

func _box(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.name = node_name
	node.mesh = mesh
	node.material_override = material
	node.position = pos
	parent.add_child(node)
	return node

func _build_world() -> void:
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	var night := time_of_day == "Ночь"
	var evening := time_of_day == "Вечер"
	sky_mat.sky_top_color = Color(0.015, 0.035, 0.09) if night else (Color(0.18, 0.22, 0.38) if evening else Color(0.25, 0.48, 0.72))
	sky_mat.sky_horizon_color = Color(0.10, 0.13, 0.20) if night else Color(0.72, 0.82, 0.91)
	sky.sky_material = sky_mat
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.55, 0.65, 0.82) if night else Color(0.8, 0.86, 0.94)
	environment.ambient_light_energy = 0.65
	env.environment = environment
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 0.35 if night else 1.1
	sun.shadow_enabled = true
	add_child(sun)
	_box(self, "SnowGround", Vector3(0, -0.3, 0), Vector3(90, 0.5, 90), _mat(Color(0.82, 0.89, 0.94)))
	_box(self, "MainRoad", Vector3(0, -0.02, 0), Vector3(12, 0.12, 90), _mat(Color(0.22, 0.27, 0.32)))
	_box(self, "SideRoad", Vector3(0, 0.01, 0), Vector3(90, 0.13, 12), _mat(Color(0.25, 0.30, 0.35)))
	for z in range(-36, 40, 8):
		_box(self, "RoadMark", Vector3(0, 0.06, z), Vector3(0.22, 0.025, 3.2), _mat(Color(0.92, 0.91, 0.78)))
	for x in [-24, -16, 16, 24]:
		for z in [-28, -12, 12, 28]:
			var h := 7.0 + float(abs(x + z) % 4)
			var wall_colors: Array[Color] = [Color(0.62,0.28,0.22), Color(0.78,0.66,0.48), Color(0.35,0.48,0.58), Color(0.65,0.68,0.62)]
			var wall_color: Color = wall_colors[int(abs(x * 3 + z) / 4) % 4]
			_box(self, "EuropeanHouse", Vector3(x, h / 2.0, z), Vector3(8, h, 8), _mat(wall_color))
			_box(self, "SnowRoof", Vector3(x, h + 0.18, z), Vector3(8.5, 0.35, 8.5), _mat(Color(0.93, 0.97, 1)))
			for wx in [-2.2, 2.2]:
				_box(self, "Window", Vector3(x + wx, 2.5, z - 4.06), Vector3(1.35, 1.6, 0.12), _mat(Color(0.20, 0.48, 0.62), 0.35))
	for z in range(-35, 40, 10):
		_box(self, "Snowbank", Vector3(7.5, 0.35, z), Vector3(1.8, 0.7, 5), _mat(Color(0.96, 0.98, 1)))
		_box(self, "LampPost", Vector3(-7.8, 2.5, z), Vector3(0.16, 5, 0.16), _mat(Color(0.12, 0.16, 0.20)))
		_box(self, "LampGlow", Vector3(-7.8, 5.1, z), Vector3(0.8, 0.25, 0.8), _mat(Color(1.0, 0.82, 0.48), 0.3))
	vehicle = CharacterBody3D.new()
	vehicle.position = Vector3(0, 0.65, 18)
	add_child(vehicle)
	_box(vehicle, "TruckBody", Vector3(0, 0.45, 0), Vector3(2.6, 1.0, 4.2), _mat(Color(0.88, 0.55, 0.08)))
	_box(vehicle, "Cabin", Vector3(0, 1.35, -0.45), Vector3(2.2, 0.9, 1.8), _mat(Color(0.20, 0.42, 0.55), 0.3))
	_box(vehicle, "FrontPlow", Vector3(0, 0.12, -2.35), Vector3(3.2, 0.55, 0.25), _mat(Color(0.72, 0.76, 0.80)))
	for x in [-1.25, 1.25]:
		for z in [-1.35, 1.35]:
			var wheel := _box(vehicle, "Wheel", Vector3(x, -0.08, z), Vector3(0.42, 0.78, 0.78), _mat(Color(0.06, 0.07, 0.08)))
			wheel.rotation_degrees.y = 90
	camera = Camera3D.new()
	camera.position = Vector3(0, 8, 12)
	camera.rotation_degrees = Vector3(-24, 0, 0)
	vehicle.add_child(camera)
	camera.current = true
	if weather == "Снегопад":
		var particles := GPUParticles3D.new()
		particles.amount = 350
		particles.lifetime = 8.0
		particles.position = Vector3(0, 10, 0)
		particles.emitting = true
		var process := ParticleProcessMaterial.new()
		process.direction = Vector3(0.1, -1, 0.05)
		process.initial_velocity_min = 1.0
		process.initial_velocity_max = 2.5
		process.gravity = Vector3(0, -0.2, 0)
		process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		process.emission_box_extents = Vector3(35, 10, 35)
		particles.process_material = process
		var particle_mesh := SphereMesh.new()
		particle_mesh.radius = 0.045
		particle_mesh.height = 0.09
		var pm := StandardMaterial3D.new()
		pm.albedo_color = Color.WHITE
		particle_mesh.material = pm
		particles.draw_pass_1 = particle_mesh
		add_child(particles)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(vehicle): return
	var forward := Input.get_action_strength("move_forward") - Input.get_action_strength("move_backward")
	var steering := Input.get_action_strength("turn_right") - Input.get_action_strength("turn_left")
	vehicle.rotate_y(-steering * delta * 1.5)
	var direction := -vehicle.global_transform.basis.z
	vehicle.velocity.x = direction.x * forward * 8.0
	vehicle.velocity.z = direction.z * forward * 8.0
	vehicle.velocity.y = 0
	vehicle.move_and_slide()
