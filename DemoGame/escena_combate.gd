extends SubViewportContainer
# Escenario 3D de los combates: dos criaturas sobre plataformas

var sprites = []
var base = [Vector3(-2.3, 0, 1.2), Vector3(2.3, 0, -1.2)]

func _ready():
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vp = SubViewport.new()
	vp.own_world_3d = true # separado del mapa
	add_child(vp)
	var we = WorldEnvironment.new()
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("6f86b0")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("8d97c4")
	env.ambient_light_energy = 0.7
	env.glow_enabled = true
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	we.environment = env
	vp.add_child(we)
	var sol = DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-45, -35, 0)
	sol.light_color = Color("ffd9a0")
	sol.shadow_enabled = true
	vp.add_child(sol)
	var camara = Camera3D.new()
	camara.fov = 38
	var lente = CameraAttributesPractical.new()
	lente.dof_blur_far_enabled = true
	lente.dof_blur_far_distance = 12.0
	lente.dof_blur_amount = 0.1
	camara.attributes = lente
	vp.add_child(camara)
	camara.look_at_from_position(Vector3(0, 3.6, 8.4), Vector3(0, 0.6, 0))
	cilindro(vp, Vector3(0, -0.7, -4), 18.0, Color("5c9a48"))
	for i in 2:
		cilindro(vp, base[i] + Vector3(0, -0.12, 0), 1.3, Color("c2a36b"))
		var s = Sprite3D.new()
		s.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		s.shaded = true
		s.pixel_size = 2.0 / 48.0
		s.flip_h = i == 0
		s.position = base[i] + Vector3(0, 0.9, 0)
		vp.add_child(s)
		sprites.append(s)
	for i in 24: # árboles de fondo
		var x = -13.0 + i * 1.15
		cilindro(vp, Vector3(x, 0.3, -7.0 - (i % 3)), 0.15, Color("6b4423"), 1.2)
		var copa = MeshInstance3D.new()
		var esfera = SphereMesh.new()
		esfera.radius = 0.9
		esfera.height = 1.8
		copa.mesh = esfera
		copa.material_override = color(Color("2f6b32").lightened((i % 3) * 0.08))
		copa.position = Vector3(x, 1.4, -7.0 - (i % 3))
		vp.add_child(copa)

func color(c: Color) -> StandardMaterial3D:
	var m = StandardMaterial3D.new()
	m.albedo_color = c
	return m

func cilindro(padre: Node, pos: Vector3, radio: float, c: Color, alto = 0.2):
	var m = MeshInstance3D.new()
	var malla = CylinderMesh.new()
	malla.top_radius = radio
	malla.bottom_radius = radio
	malla.height = alto
	m.mesh = malla
	m.material_override = color(c)
	m.position = pos
	padre.add_child(m)

# La criatura i se lanza hacia la otra y vuelve
func atacar(i: int):
	var origen = base[i] + Vector3(0, 0.9, 0)
	var t = create_tween()
	t.tween_interval(i * 0.35)
	t.tween_property(sprites[i], "position", origen.lerp(base[1 - i] + Vector3(0, 0.9, 0), 0.35), 0.12)
	t.tween_property(sprites[i], "position", origen, 0.18)

const COLORES = preload("res://sprites.gd").COLORES

# Partículas del color del tipo sobre la criatura i
func efecto(i: int, tipo: String):
	var vp = sprites[i].get_parent()
	for k in 18:
		var m = MeshInstance3D.new()
		var malla = BoxMesh.new()
		malla.size = Vector3.ONE * randf_range(0.1, 0.24)
		m.mesh = malla
		var mat = color(Color(COLORES[tipo]))
		mat.emission_enabled = true
		mat.emission = mat.albedo_color
		m.material_override = mat
		m.position = base[i] + Vector3(0, 1.0, 0.3)
		vp.add_child(m)
		var t = m.create_tween()
		t.tween_property(m, "position", m.position + Vector3(randf_range(-1.3, 1.3), randf_range(-0.6, 1.5), randf_range(-0.5, 0.8)), 0.45)
		t.parallel().tween_property(m, "scale", Vector3.ZERO, 0.45)
		t.tween_callback(m.queue_free)
	var s = create_tween() # parpadeo del golpeado
	for k in 3:
		s.tween_property(sprites[i], "visible", false, 0.0)
		s.tween_interval(0.06)
		s.tween_property(sprites[i], "visible", true, 0.0)
		s.tween_interval(0.06)

# La cápsula vuela, encierra al rival y se agita
func captura(exito: bool):
	var vp = sprites[1].get_parent()
	var m = MeshInstance3D.new()
	var malla = CapsuleMesh.new()
	malla.radius = 0.22
	malla.height = 0.7
	m.mesh = malla
	m.material_override = color(Color("e0483e"))
	m.position = base[0] + Vector3(0, 1.2, 0)
	vp.add_child(m)
	var t = create_tween()
	t.tween_property(m, "position", base[1] + Vector3(0, 0.9, 0), 0.4)
	t.tween_property(sprites[1], "scale", Vector3.ZERO, 0.25)
	t.tween_property(m, "position", base[1] + Vector3(0, 0.35, 0), 0.2)
	for k in 3:
		t.tween_interval(0.2)
		t.tween_property(m, "rotation:z", 0.6, 0.1)
		t.tween_property(m, "rotation:z", -0.6, 0.15)
		t.tween_property(m, "rotation:z", 0.0, 0.1)
	if not exito:
		t.tween_property(sprites[1], "scale", Vector3.ONE, 0.2)
	t.tween_interval(0.3)
	t.tween_callback(m.queue_free)
