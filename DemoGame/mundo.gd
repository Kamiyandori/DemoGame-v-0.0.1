extends Node3D
# Escenario estilo HD-2D: sprites pixelados en un mundo 3D

const Sprites = preload("res://sprites.gd")
const Datos = preload("res://datos.gd")

var camara: Camera3D
var decorado: Node3D
var heroe: Sprite3D
var entorno: Environment
var sol: DirectionalLight3D
var actual = ""
var texturas = {}

func _ready():
	var we = WorldEnvironment.new()
	entorno = Environment.new()
	entorno.background_mode = Environment.BG_COLOR
	entorno.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	entorno.ambient_light_color = Color("8d97c4")
	entorno.ambient_light_energy = 0.6
	entorno.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	entorno.glow_enabled = true
	entorno.glow_bloom = 0.15
	we.environment = entorno
	add_child(we)
	sol = DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-42, -40, 0)
	sol.light_color = Color("ffd9a0")
	sol.light_energy = 1.2
	sol.shadow_enabled = true
	add_child(sol)
	camara = Camera3D.new()
	camara.fov = 34
	var lente = CameraAttributesPractical.new() # desenfoque de maqueta
	lente.dof_blur_near_enabled = true
	lente.dof_blur_near_distance = 9.0
	lente.dof_blur_near_transition = 3.0
	lente.dof_blur_far_enabled = true
	lente.dof_blur_far_distance = 15.0
	lente.dof_blur_far_transition = 4.0
	lente.dof_blur_amount = 0.09
	camara.attributes = lente
	add_child(camara)
	for n in ["hierba", "camino", "agua", "suelo"]:
		var base = {"hierba": "4f8f3f", "camino": "c2a36b", "agua": "2f7fc4", "suelo": "d8cdb4"}[n]
		texturas[n] = ruido(Color(base))
	texturas["arbol"] = Sprites.pixel('<rect x="43" y="66" width="14" height="30" fill="#6b4423"/><circle cx="50" cy="45" r="36" fill="#2f6b32"/><circle cx="32" cy="55" r="22" fill="#285c2c"/><circle cx="42" cy="32" r="20" fill="#4c9a44"/><circle cx="36" cy="26" r="9" fill="#77bd55"/>', 48)
	texturas["pino"] = Sprites.pixel('<rect x="44" y="74" width="12" height="22" fill="#5a3a20"/><path d="M50 4L74 40H62L82 62H66L88 82H12L34 62H18L38 40H26Z" fill="#1f5c46"/><path d="M50 4L38 40H50L34 62H48L30 80L50 76Z" fill="#2f7a58"/>', 48)
	var i = 0
	for tono in ["#ff6b8a", "#ffe14d", "#ffffff"]:
		texturas["flor%d" % i] = Sprites.pixel('<path d="M50 96V50" stroke="#3d7f34" stroke-width="10"/><circle cx="50" cy="42" r="30" fill="%s"/><circle cx="50" cy="42" r="10" fill="#e8902c"/>' % tono, 16)
		i += 1
	texturas["mata"] = Sprites.pixel('<path d="M12 96L22 45L36 90L50 30L62 92L80 48L90 96Z" fill="#3d7f34"/><path d="M30 96L42 60L52 96ZM58 96L70 62L78 96Z" fill="#79b84a"/>', 24)

func ruido(base: Color) -> Texture2D:
	var img = Image.create(16, 16, false, Image.FORMAT_RGBA8)
	for x in 16:
		for y in 16:
			img.set_pixel(x, y, base.lightened(randf() * 0.12).darkened(randf() * 0.1))
	return ImageTexture.create_from_image(img)

func material(tex: Texture2D, color = Color.WHITE, brillo = 0.0) -> StandardMaterial3D:
	var m = StandardMaterial3D.new()
	m.albedo_texture = tex
	m.albedo_color = color
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	if brillo > 0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = brillo
	return m

func material_repetido(m: StandardMaterial3D, veces: Vector3):
	m.uv1_scale = veces

func bloque(pos: Vector3, tam: Vector3, mat: Material, malla: PrimitiveMesh = null):
	if malla == null:
		malla = BoxMesh.new()
	malla.size = tam
	var mi = MeshInstance3D.new()
	mi.mesh = malla
	mi.material_override = mat
	mi.position = pos
	decorado.add_child(mi)

func sprite(tex: Texture2D, pos: Vector3, alto: float, padre: Node = null) -> Sprite3D:
	var s = Sprite3D.new()
	s.texture = tex
	s.pixel_size = alto / tex.get_height()
	s.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.shaded = true
	s.position = pos + Vector3(0, alto * 0.44, 0)
	(padre if padre else decorado).add_child(s)
	return s

func luz(pos: Vector3, color: Color):
	var l = OmniLight3D.new()
	l.position = pos
	l.light_color = color
	l.omni_range = 3.5
	l.light_energy = 1.5
	decorado.add_child(l)

func roca(p: Vector3, radio: float):
	var malla = SphereMesh.new()
	malla.radial_segments = 6
	malla.rings = 3
	malla.radius = radio
	malla.height = radio * 1.5
	var mi = MeshInstance3D.new()
	mi.mesh = malla
	mi.material_override = material(texturas["suelo"], Color("8a8580"))
	mi.position = p + Vector3(0, radio * 0.4, 0)
	mi.rotation.y = randf() * TAU
	decorado.add_child(mi)

func montana(p: Vector3, alto: float):
	for parte in [[alto, 3.6, 0.0, Color("6c7fa0")], [alto * 0.3, 1.1, alto * 0.36, Color("eef4ff")]]:
		var malla = CylinderMesh.new()
		malla.top_radius = 0.0
		malla.bottom_radius = parte[1]
		malla.height = parte[0]
		malla.radial_segments = 7
		var mi = MeshInstance3D.new()
		mi.mesh = malla
		mi.material_override = material(null, parte[3])
		mi.position = p + Vector3(0, parte[2], 0)
		decorado.add_child(mi)

func casa(o: Vector3, tejado: Color):
	bloque(o + Vector3(0, 0.6, 0), Vector3(2.8, 1.2, 1.7), material(null, Color("e8d8b8")))
	bloque(o + Vector3(0, 1.6, 0), Vector3(3.1, 0.8, 2.0), material(null, tejado), PrismMesh.new())
	bloque(o + Vector3(0.9, 1.9, -0.3), Vector3(0.3, 0.7, 0.3), material(null, Color("8a4a3a")))
	bloque(o + Vector3(0, 0.4, 0.86), Vector3(0.6, 0.8, 0.05), material(null, Color("6b4423")))
	for x in [-0.85, 0.85]:
		bloque(o + Vector3(x, 0.65, 0.86), Vector3(0.5, 0.45, 0.05), material(null, Color("ffd27a"), 0.6))

func construir(mapa: Array, dentro: bool, zona: int, clave: String):
	actual = clave
	if decorado:
		remove_child(decorado)
		decorado.queue_free()
	decorado = Node3D.new()
	add_child(decorado)
	entorno.background_color = Color("1b1420") if dentro else Color("5d6f8f")
	sol.light_energy = 0.7 if dentro else 1.2
	for y in mapa.size():
		for x in mapa[y].length():
			var c = mapa[y][x]
			var p = Vector3(x, 0, y)
			var suelo = "suelo" if dentro else ("agua" if c == "a" else ("hierba" if c in "thfok=" else "camino"))
			var tinte = Color("b8cce0") if zona == 1 and not dentro else Color.WHITE
			bloque(p + Vector3(0, -0.6 if c == "a" else -0.5, 0), Vector3(1, 1, 1), material(texturas[suelo], tinte))
			match c:
				"t":
					sprite(texturas["arbol"], p, 1.35)
				"f":
					for i in 3:
						sprite(texturas["flor%d" % (i % 3)], p + Vector3(randf_range(-0.35, 0.35), 0, randf_range(-0.35, 0.35)), 0.3)
				"o":
					roca(p, 0.42)
				"k":
					sprite(texturas["pino"], p, 1.6)
				"H":
					if mapa[y][x - 1] != "H" and mapa[y - 1][x] != "H":
						casa(p + Vector3(1, 0, 0.5), Color("3f7fb5") if x > 8 else Color("c8702f"))
				"s":
					bloque(p + Vector3(0, 0.25, 0), Vector3(0.12, 0.5, 0.12), material(null, Color("6b4423")))
					bloque(p + Vector3(0, 0.6, 0), Vector3(0.7, 0.4, 0.1), material(null, Color("b9854a")))
				"=":
					for dx in [-0.35, 0.35]:
						bloque(p + Vector3(dx, 0.25, 0), Vector3(0.12, 0.5, 0.12), material(null, Color("8a5a32")))
					bloque(p + Vector3(0, 0.35, 0), Vector3(1, 0.1, 0.08), material(null, Color("b9854a")))
				"u", "v", "w", "x", "y", "z":
					var v = Datos.VECINOS[c]
					sprite(Sprites.pixel_persona("abajo", 0, v.gorra, v.ropa), p, 1.25)
				"h":
					for d in [Vector3(-0.25, 0, -0.2), Vector3(0.22, 0, 0.05), Vector3(-0.05, 0, 0.32)]:
						sprite(texturas["mata"], p + d, 0.45)
				"1", "2", "3", "4", "5", "J":
					sprite(Sprites.pixel_persona("abajo", 0, "#f2c14e" if c == "J" else "#3a3a4a", "#c0392b" if c == "J" else "#8e44ad"), p, 1.6 if c == "J" else 1.3)
				"r":
					bloque(p + Vector3(0, 0.35, 0), Vector3(0.95, 0.7 + randf() * 0.6, 0.95), material(texturas["suelo"], Color("8a7f78")))
				">", "<":
					bloque(p + Vector3(0, 0.03, 0), Vector3(0.8, 0.04, 0.8), material(null, Color("ffd83d"), 1.0))
				"W":
					bloque(p + Vector3(0, 0.3 if y == mapa.size() - 1 else 0.8, 0), Vector3(1, 0.6 if y == mapa.size() - 1 else 1.6, 1), material(null, Color("7d5a86")))
				"m", "N", "S":
					bloque(p + Vector3(0, 0.3, 0), Vector3(1, 0.6, 0.6), material(null, Color("a3452f")))
					if c != "m":
						var ropa = "#ffffff" if c == "N" else "#3aa66b"
						sprite(Sprites.pixel_persona("abajo", 0, "#ff8fb1" if c == "N" else "#2e8b57", ropa), p + Vector3(0, 0.1, -0.5), 1.4)
						luz(p + Vector3(0, 1.8, 0.4), Color("ffcf8a"))
				"P":
					bloque(p + Vector3(0, 0.3, 0), Vector3(0.8, 0.6, 0.6), material(null, Color("66778a")))
					bloque(p + Vector3(0, 0.9, 0), Vector3(0.6, 0.45, 0.1), material(null, Color("6fe3ff"), 1.5))
				"X":
					bloque(p + Vector3(0, 0.01, 0), Vector3(0.8, 0.02, 0.8), material(null, Color("b03a48")))
	if not dentro: # bosque alrededor para que no se vea el vacío
		bloque(Vector3(8.5, -0.55, 4.5), Vector3(50, 1, 36), material(texturas["hierba"], Color("9ab09a")))
		material_repetido(decorado.get_child(-1).material_override, Vector3(150, 108, 1))
		for x in range(-8, 26):
			for y in range(-5, mapa.size() + 5):
				if x < 0 or y < 0 or x >= mapa[0].length() or y >= mapa.size():
					var p = Vector3(x + randf() * 0.3, 0, y)
					if zona == 0:
						sprite(texturas["arbol"], p, 1.35)
					elif randf() < 0.6:
						sprite(texturas["pino"], p, randf_range(1.3, 1.9))
					else:
						roca(p, randf_range(0.3, 0.8))
		for i in 7: # montañas en el horizonte
			var alto = randf_range(4.0, 7.0)
			montana(Vector3(-8 + i * 5.5, alto / 2 - 0.3, -8.5), alto)
		if zona != 0:
			heroe = sprite(Sprites.pixel_persona("abajo", 0, "#d63b3b", "#2f6fd0"), Vector3.ZERO, 1.3, decorado)
			return
		var o = Vector3(11, 0, 1.5) # edificio del centro
		bloque(o + Vector3(0, 0.7, 0), Vector3(2.9, 1.4, 1.8), material(null, Color("f4ecd8")))
		bloque(o + Vector3(0, 1.85, 0), Vector3(3.3, 0.9, 2.1), material(null, Color("d9463e")), PrismMesh.new())
		bloque(o + Vector3(0, 0.45, 0.92), Vector3(0.7, 0.9, 0.05), material(null, Color("5fb8e8"), 0.2))
		for x in [-1.0, 1.0]:
			bloque(o + Vector3(x, 0.75, 0.92), Vector3(0.5, 0.45, 0.05), material(null, Color("ffd27a"), 0.8))
		luz(o + Vector3(0, 1.0, 1.6), Color("ffc877"))
	heroe = sprite(Sprites.pixel_persona("abajo", 0, "#d63b3b", "#2f6fd0"), Vector3.ZERO, 1.3, decorado)

func mover_heroe(p: Vector2, tex: Texture2D, izquierda: bool):
	heroe.texture = tex
	heroe.flip_h = izquierda
	heroe.position = Vector3(p.x, 0.57, p.y)
	var foco = Vector3(p.x, 0.4, p.y)
	camara.position = foco + Vector3(0, 9.0, 8.0)
	camara.look_at(foco)
