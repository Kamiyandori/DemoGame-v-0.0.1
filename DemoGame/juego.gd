extends Control
# Mapa, centro, música y paso entre pantallas

const Datos = preload("res://datos.gd")
const Criatura = preload("res://criatura.gd")
const Sprites = preload("res://sprites.gd")
const Partida = preload("res://partida.gd")
const Combate = preload("res://combate.gd")
const Menus = preload("res://menus.gd")
const Mundo = preload("res://mundo.gd")
const T = 56
# t árbol, r roca, a agua, h hierba, . camino, números y J entrenadores, > < pasos, B edificio, D puerta
const ZONAS = [[
	"tttttttttttttttttt",
	"t.f..hhhh.BBBaaaat",
	"t....hhhh.BDB.aaat",
	"t.tt..hh....f..aat",
	"t.tt...w...tt..f.t",
	"t........1.....2.>",
	"thhhh..f....hhhh.t",
	"thhhhh..tt..hhhh.t",
	"thhhh..3tt..hhhh.t",
	"tttt..tttttt..tttt",
	"t.f..........f.o.t",
	"t.HHH..=s=...HHH.t",
	"t.HHH.x....y.HHH.t",
	"t.f...........f..t",
	"tff.aaaa..z..hhhht",
	"tttttttttttttttttt",
], [
	"rrrrrrrrrrrrrrrrrr",
	"rhhhh..rr.o..hhhhr",
	"rhhhh..rr....hhhhr",
	"rhh....4.....rr.or",
	"r.o..rr....aaa...r",
	"<....rr....aaa..Jr",
	"r.hhh.......5..r.r",
	"r.hhhh..rr..o..rrr",
	"r.hhhh..rr..hhhh.r",
	"rrr..rrrrrrrr..rrr",
	"r.o....k.......o.r",
	"r..HHH.....aaaa..r",
	"r..HHH.v.s.aaaa..r",
	"r.o...........u..r",
	"rkk.hhhh..o.kk..kr",
	"rrrrrrrrrrrrrrrrrr",
]]
# W pared, m mostrador, N curación, S tienda, P almacén, X salida
const CENTRO = [
	"WWWWWWWWWWWWWWWWWW",
	"W................W",
	"W.mNm...mSm....P.W",
	"W................W",
	"W................W",
	"W................W",
	"W................W",
	"W................W",
	"W................W",
	"WWWWWWWWXWWWWWWWWW",
]

var partida = Partida.new()
var dentro = false
var pos = Vector2i(2, 2)
var vista = Vector2(2, 2) * T # posición dibujada (se desliza)
var dir = Vector2i.DOWN
var pasos = 0
var combate
var menus
var musica: AudioStreamPlayer
var efecto: AudioStreamPlayer
var barra: Control
var aviso: Label
var texturas = {}
var mundo
var dialogo: PanelContainer
var texto_dialogo: Label
var al_cerrar = Callable()
var retado = ""

func _ready():
	preparar_mando()
	partida.cargar()
	pos = Vector2i(partida.pos[0], partida.pos[1])
	if ZONAS[partida.zona][pos.y][pos.x] not in ".hf":
		pos = Vector2i(2, 2)
	vista = Vector2(pos) * T
	mundo = Mundo.new()
	add_child(mundo)
	for d in ["abajo", "arriba", "lado"]:
		for p in 3:
			texturas[d + str(p)] = Sprites.pixel_persona(d, p, "#d63b3b", "#2f6fd0")
	barra = Control.new()
	add_child(barra)
	var b = Button.new()
	b.text = "Menú (X)"
	b.focus_mode = Control.FOCUS_NONE
	b.position = Vector2(12, 576)
	b.pressed.connect(abrir_menu)
	barra.add_child(b)
	aviso = Label.new()
	aviso.position = Vector2(130, 580)
	aviso.add_theme_constant_override("outline_size", 6)
	aviso.add_theme_color_override("font_outline_color", Color.BLACK)
	barra.add_child(aviso)
	musica = AudioStreamPlayer.new()
	musica.volume_db = -8
	add_child(musica)
	efecto = AudioStreamPlayer.new()
	efecto.stream = load("res://musica/menu.wav")
	add_child(efecto)
	var accion_b = Button.new()
	accion_b.text = "Acción (Z)"
	accion_b.focus_mode = Control.FOCUS_NONE
	accion_b.position = Vector2(1030, 576)
	accion_b.pressed.connect(accion)
	barra.add_child(accion_b)
	combate = Combate.new()
	combate.partida = partida
	menus = Menus.new()
	menus.partida = partida
	for n in [combate, menus]:
		add_child(n)
		n.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		n.visible = false
	combate.terminado.connect(fin_combate)
	menus.cerrado.connect(queue_redraw)
	menus.cerrado.connect(presentar)
	dialogo = PanelContainer.new()
	dialogo.position = Vector2(176, 440)
	dialogo.custom_minimum_size = Vector2(800, 110)
	var caja_d = VBoxContainer.new()
	dialogo.add_child(caja_d)
	texto_dialogo = Label.new()
	texto_dialogo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caja_d.add_child(texto_dialogo)
	var seguir_b = Button.new()
	seguir_b.text = "Continuar"
	seguir_b.focus_mode = Control.FOCUS_NONE
	seguir_b.pressed.connect(seguir)
	caja_d.add_child(seguir_b)
	dialogo.visible = false
	add_child(dialogo)
	sonar("mapa")
	if not partida.elegido:
		menus.inicial()
	else:
		presentar.call_deferred()
	decir("Flechas o WASD: moverte. Z: interactuar. X: menú. M: música.")

func decir(t: String):
	aviso.text = t

func sonar(tema: String):
	var s: AudioStreamWAV = load("res://musica/%s.wav" % tema)
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_end = int(s.get_length() * s.mix_rate)
	musica.stream = s
	musica.play()

func libre() -> bool:
	return not combate.visible and not menus.visible and not dialogo.visible

func abrir_menu():
	if libre():
		efecto.play()
		menus.principal()

# Interactúa con lo que tienes justo delante
func accion():
	if dialogo.visible:
		seguir()
		return
	if not libre() or vista != Vector2(pos) * T:
		return
	var n = pos + dir
	match mapa_actual()[n.y][n.x]:
		"1", "2", "3", "4", "5", "J":
			entrenador(mapa_actual()[n.y][n.x])
		"N":
			partida.curar_todo()
			partida.guardar()
			decir("Enfermera: ¡Tus criaturas están como nuevas!")
		"S":
			efecto.play()
			menus.tienda()
		"P":
			efecto.play()
			menus.almacen()
		"u", "v", "w", "x", "y", "z":
			var v = Datos.VECINOS[mapa_actual()[n.y][n.x]]
			hablar("%s: %s" % [v.nombre, v.consejo])
		"s":
			hablar(Datos.CARTELES[partida.zona])
		"H":
			decir("La puerta está cerrada. Se oye a alguien cocinando.")
		"o":
			decir("Una roca cubierta de musgo.")
		"k":
			decir("Un pino que huele a resina.")
		"=":
			decir("Una valla de madera.")
		"a":
			decir("El agua está muy tranquila.")
		"t", "r":
			decir("Está en medio del camino. Es enorme.")
		"B":
			decir("Cartel: Centro de curación y tienda.")
		_:
			decir("No hay nada con lo que interactuar.")

func _unhandled_key_input(e):
	if not e.pressed or e.echo:
		return
	if e.keycode == KEY_M:
		musica.stream_paused = not musica.stream_paused
	elif e.keycode in [KEY_Z, KEY_E, KEY_SPACE, KEY_ENTER]:
		accion()
	elif e.keycode in [KEY_X, KEY_ESCAPE]:
		if libre():
			abrir_menu()
		elif menus.visible and partida.elegido:
			menus.cerrar()

func _process(delta):
	cuidar_foco()
	if not libre():
		return
	var destino = Vector2(pos) * T
	if vista != destino:
		vista = vista.move_toward(destino, T * 5.5 * delta)
		queue_redraw()
		return
	var teclas = [[KEY_LEFT, KEY_A, Vector2i.LEFT], [KEY_RIGHT, KEY_D, Vector2i.RIGHT], [KEY_UP, KEY_W, Vector2i.UP], [KEY_DOWN, KEY_S, Vector2i.DOWN]]
	for t in teclas:
		if Input.is_key_pressed(t[0]) or Input.is_key_pressed(t[1]):
			mover(t[2])
			return
	var d = direccion_mando()
	if d != Vector2i.ZERO:
		mover(d)

func mapa_actual() -> Array:
	return CENTRO if dentro else ZONAS[partida.zona]

func mover(d: Vector2i):
	dir = d
	queue_redraw()
	var n = pos + d
	var c = mapa_actual()[n.y][n.x]
	match c:
		"1", "2", "3", "4", "5", "J", "N", "S", "P":
			decir("Pulsa Z para interactuar.")
		"D":
			viajar(true, Vector2i(8, 8))
		"X":
			viajar(false, Vector2i(11, 3))
		">":
			if ["1", "2", "3"].all(func(k): return partida.vencidos.has(k)):
				partida.zona = 1
				viajar(false, Vector2i(1, 5))
			else:
				decir("El paso está cerrado: vence a los 3 entrenadores de la pradera.")
		"<":
			partida.zona = 0
			viajar(false, Vector2i(16, 5))
		"u", "v", "w", "x", "y", "z", "s", "H":
			decir("Pulsa Z para interactuar.")
		".", "h", "f":
			pos = n
			pasos += 1
			if not dentro:
				partida.pos = [pos.x, pos.y]
				if c == "h" and randf() < 0.12:
					salvaje()

func viajar(a_dentro: bool, a: Vector2i):
	dentro = a_dentro
	pos = a
	vista = Vector2(a) * T
	if not dentro:
		partida.pos = [a.x, a.y]
	partida.guardar()
	decir("Ponte delante y pulsa Z: curar, tienda o PC." if dentro else Datos.ZONAS[partida.zona].nombre)
	queue_redraw()

func salvaje():
	var z = Datos.ZONAS[partida.zona]
	lanzar([Criatura.new(z.salvajes.pick_random(), randi_range(z.niveles[0], z.niveles[1]))], true)

func hablar(t: String, despues: Callable = Callable()):
	al_cerrar = despues
	texto_dialogo.text = t + "\n\n(Z para continuar)"
	dialogo.visible = true

func seguir():
	dialogo.visible = false
	var f = al_cerrar
	al_cerrar = Callable()
	if f.is_valid():
		f.call()

# Presentación del torneo, una sola vez
func presentar(pagina: int = 0):
	if partida.intro_vista or not partida.elegido:
		return
	if pagina >= Datos.INTRO.size():
		partida.intro_vista = true
		partida.guardar()
		return
	hablar(Datos.INTRO[pagina], presentar.bind(pagina + 1))

func entrenador(id: String):
	var e = Datos.ENTRENADORES[id]
	if partida.vencidos.has(id):
		hablar("%s: %s" % [e.nombre, e.despues])
		return
	for previo in Datos.ORDEN_TORNEO.slice(0, Datos.ORDEN_TORNEO.find(id)):
		if not partida.vencidos.has(previo):
			hablar("%s: Todavía no te toca. Antes vence a %s." % [e.nombre, Datos.ENTRENADORES[previo].nombre])
			return
	hablar("%s — %s: %s" % [e.ronda, e.nombre, e.antes], func():
		var rivales = []
		for par in e.equipo:
			var r = Criatura.new(par[0], par[1])
			if id == "J":
				r.objeto = "Baya curativa"
			rivales.append(r)
		retado = id
		lanzar(rivales, false))

func lanzar(rivales: Array, es_salvaje: bool):
	combate.visible = true
	barra.visible = false
	sonar("combate")
	combate.empezar(rivales, es_salvaje)

func fin_combate(derrota: bool):
	combate.visible = false
	barra.visible = true
	sonar("mapa")
	var id = retado
	retado = ""
	if derrota:
		partida.curar_todo()
		partida.zona = 0
		viajar(true, Vector2i(3, 3))
	elif id != "" and combate.victoria:
		var e = Datos.ENTRENADORES[id]
		partida.vencidos[id] = true
		partida.dinero += e.premio
		var final = Callable()
		if id == "J":
			final = func(): hablar("Presentador: ¡Tenemos nuevo campeón del Torneo de la Cumbre! Álex: Sabía que lo lograrías... ¡El año que viene, revancha!")
		hablar("%s: %s\nSuperas la ronda \"%s\" y recibes %d monedas." % [e.nombre, e.despues, e.ronda, e.premio], final)
	partida.guardar()
	queue_redraw()

func _draw():
	var clave = "centro" if dentro else "zona%d" % partida.zona
	if mundo.actual != clave:
		mundo.construir(mapa_actual(), dentro, partida.zona, clave)
	var nombre = "lado" if dir.x != 0 else ("arriba" if dir == Vector2i.UP else "abajo")
	var frame = (1 + pasos % 2) if vista != Vector2(pos) * T else 0
	mundo.mover_heroe(vista / T, texturas[nombre + str(frame)], dir == Vector2i.LEFT)

# --- Mando (disposición de Xbox) ---
var mando = false
var ultimo_foco = {} # posición del cursor en cada pantalla

func preparar_mando():
	for par in [["ui_accept", JOY_BUTTON_A], ["ui_up", JOY_BUTTON_DPAD_UP], ["ui_down", JOY_BUTTON_DPAD_DOWN],
			["ui_left", JOY_BUTTON_DPAD_LEFT], ["ui_right", JOY_BUTTON_DPAD_RIGHT]]:
		var e = InputEventJoypadButton.new()
		e.button_index = par[1]
		e.device = -1
		if not InputMap.action_has_event(par[0], e):
			InputMap.action_add_event(par[0], e)

func _input(e):
	if e is InputEventJoypadButton or (e is InputEventJoypadMotion and abs(e.axis_value) > 0.5):
		if not mando:
			mando = true
			decir("Stick o cruceta: moverte. A: aceptar. B: atrás. Y o Start: menú. View: música.")

func _unhandled_input(e):
	if not e is InputEventJoypadButton or not e.pressed:
		return
	match e.button_index:
		JOY_BUTTON_A:
			accion()
		JOY_BUTTON_B:
			atras()
		JOY_BUTTON_Y, JOY_BUTTON_X, JOY_BUTTON_START:
			if libre():
				abrir_menu()
			elif menus.visible and partida.elegido:
				menus.cerrar()
		JOY_BUTTON_BACK:
			musica.stream_paused = not musica.stream_paused

func botones_de(pantalla: Node) -> Array:
	return pantalla.find_children("*", "Button", true, false).filter(func(b): return b.is_visible_in_tree() and not b.is_queued_for_deletion())

# B: pulsa el botón de volver de la pantalla actual, si lo hay
func atras():
	if dialogo.visible:
		seguir()
		return
	var pantalla = menus if menus.visible else (combate if combate.visible else null)
	if pantalla == null:
		return
	for b in botones_de(pantalla):
		if b.text in ["Volver", "Salir", "Cerrar", "No"]:
			b.pressed.emit()
			return

# Mantiene siempre un botón seleccionado para moverse con la cruceta
func cuidar_foco():
	var pantalla = menus if menus.visible else (combate if combate.visible else null)
	if not mando or pantalla == null or dialogo.visible:
		return
	var clave = menus.titulo.text.get_slice(" ", 0) if menus.visible else "combate"
	var lista = botones_de(pantalla)
	var foco = get_viewport().gui_get_focus_owner()
	if foco in lista:
		ultimo_foco[clave] = lista.find(foco)
	elif not lista.is_empty():
		lista[clamp(ultimo_foco.get(clave, 0), 0, lista.size() - 1)].grab_focus()

func direccion_mando() -> Vector2i:
	for id in Input.get_connected_joypads():
		var x = Input.get_joy_axis(id, JOY_AXIS_LEFT_X)
		var y = Input.get_joy_axis(id, JOY_AXIS_LEFT_Y)
		if Input.is_joy_button_pressed(id, JOY_BUTTON_DPAD_LEFT): return Vector2i.LEFT
		if Input.is_joy_button_pressed(id, JOY_BUTTON_DPAD_RIGHT): return Vector2i.RIGHT
		if Input.is_joy_button_pressed(id, JOY_BUTTON_DPAD_UP): return Vector2i.UP
		if Input.is_joy_button_pressed(id, JOY_BUTTON_DPAD_DOWN): return Vector2i.DOWN
		if max(abs(x), abs(y)) > 0.5: # zona muerta
			return Vector2i(int(sign(x)), 0) if abs(x) > abs(y) else Vector2i(0, int(sign(y)))
	return Vector2i.ZERO
