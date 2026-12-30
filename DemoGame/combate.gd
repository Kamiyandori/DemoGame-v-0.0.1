extends Control

const Datos = preload("res://datos.gd")
const Criatura = preload("res://criatura.gd")
const Sprites = preload("res://sprites.gd")

const Escena = preload("res://escena_combate.gd")

signal terminado(derrota: bool)

var partida
var salvaje = false
var victoria = false
var rapido = false # sin animaciones (para pruebas)
var cola = []
var reproduciendo = false
var destello: ColorRect
var sonido: AudioStreamPlayer
var equipo = []
var rivales = []
var activo = 0
var activo_rival = 0
var derrota = false
var arena: HBoxContainer
var escena
var vistas = []
var titulo: Label
var registro: RichTextLabel
var botones: VBoxContainer

func _ready():
	escena = Escena.new()
	add_child(escena)
	escena.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var caja = VBoxContainer.new()
	add_child(caja)
	caja.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 16)
	titulo = Label.new()
	caja.add_child(titulo)
	arena = HBoxContainer.new()
	arena.add_theme_constant_override("separation", 200)
	caja.add_child(arena)
	for i in 2:
		var panel = PanelContainer.new()
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		arena.add_child(panel)
		var lado = VBoxContainer.new()
		panel.add_child(lado)
		var info = Label.new()
		lado.add_child(info)
		var barra = ProgressBar.new()
		barra.show_percentage = false
		barra.custom_minimum_size.y = 12
		lado.add_child(barra)
		vistas.append({"info": info, "barra": barra, "dibujo": escena.sprites[i]})
	var hueco = Control.new()
	hueco.size_flags_vertical = Control.SIZE_EXPAND_FILL
	caja.add_child(hueco)
	var abajo = PanelContainer.new()
	caja.add_child(abajo)
	var dentro = VBoxContainer.new()
	abajo.add_child(dentro)
	registro = RichTextLabel.new()
	registro.custom_minimum_size.y = 90
	registro.scroll_following = true
	dentro.add_child(registro)
	botones = VBoxContainer.new()
	dentro.add_child(botones)

	destello = ColorRect.new()
	destello.color = Color(1, 1, 1, 0)
	destello.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(destello)
	destello.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sonido = AudioStreamPlayer.new()
	add_child(sonido)

func limpiar():
	for b in botones.get_children():
		botones.remove_child(b)
		b.queue_free()

func fila() -> HFlowContainer:
	var f = HFlowContainer.new()
	botones.add_child(f)
	return f

func boton(padre: Control, texto: String, accion: Callable, objeto: String = ""):
	var b = Button.new()
	if objeto != "":
		b.icon = Sprites.icono(objeto)
		b.expand_icon = true
		b.custom_minimum_size = Vector2(190, 36)
	b.text = texto
	b.pressed.connect(accion)
	padre.add_child(b)

func empezar(enemigos: Array, es_salvaje: bool):
	equipo = partida.equipo
	rivales = enemigos
	salvaje = es_salvaje
	derrota = false
	victoria = false
	activo_rival = 0
	rival_cambio = false
	cambios_rival = 0
	registro.text = ""
	for s in escena.sprites:
		s.scale = Vector3.ONE
		s.visible = true
	activo = 0
	while equipo[activo].ps <= 0 and activo < equipo.size() - 1:
		activo += 1
	for c in equipo:
		c.objeto_usado = false
	titulo.text = "Combate salvaje" if salvaje else "Combate contra entrenador"
	partida.registrar(rivales[0], false)
	decir(("¡Aparece un %s salvaje!\n" if salvaje else "El rival saca a %s.\n") % rivales[0].nombre())
	menu()

func menu():
	limpiar()
	var yo = equipo[activo]
	if yo.ps > 0:
		var ataques = fila()
		for mov in yo.movimientos:
			boton(ataques, etiqueta(mov), turno.bind(mov))
	var otros = fila()
	for i in equipo.size():
		var c = equipo[i]
		if i != activo and c.ps > 0:
			boton(otros, "Cambiar a %s (%d PS)" % [c.nombre(), c.ps], cambiar.bind(i))
	if yo.ps > 0:
		boton(otros, "Mochila", mochila)
		if salvaje:
			boton(otros, "Huir", cerrar)
	actualizar()

func mochila():
	limpiar()
	var f = fila()
	for o in partida.mochila:
		if o.ends_with("ápsula"):
			if salvaje:
				boton(f, "%s x%d" % [o, partida.mochila[o]], capturar.bind(o), o)
		elif Datos.CONSUMIBLES.has(o):
			for i in equipo.size():
				boton(f, "%s → %s" % [o, equipo[i].nombre()], usar.bind(o, i), o)
	boton(f, "Volver", menu)

func usar(o: String, i: int):
	if partida.usar(o, equipo[i]):
		decir("Usas %s con %s.\n" % [o, equipo[i].nombre()])
		turno("")
	else:
		decir("No tendría efecto.\n")
		menu()

func capturar(o: String):
	var r = rivales[0]
	if partida.equipo.size() + partida.caja.size() >= partida.MAX_TOTAL:
		decir("Ya tienes %d criaturas. Libera alguna en el PC.\n" % partida.MAX_TOTAL)
		menu()
		return
	partida.sumar(o, -1)
	var prob = 0.9 - 0.7 * r.ps / r.stat("ps") + (0.25 if r.estado != "" else 0.0)
	if o == "Supercápsula":
		prob *= 1.5
	if randf() >= prob:
		decir("Lanzas una %s..." % o, {"captura": false})
		decir("%s se ha escapado de la cápsula.\n" % r.nombre())
		turno("")
		return
	decir("Lanzas una %s..." % o, {"captura": true})
	partida.registrar(r, true)
	var destino = "tu equipo"
	if equipo.size() < partida.MAX_EQUIPO:
		equipo.append(r)
	else:
		partida.caja.append(r)
		destino = "el almacén"
	decir("¡Has capturado a %s! Va a %s.\n" % [r.nombre(), destino])
	final()

func actualizar():
	if reproduciendo:
		return
	pintar(foto())

# Instantánea de lo que se ve, para mostrar el turno paso a paso
func foto() -> Array:
	var lados = []
	for par in [[equipo, activo], [rivales, activo_rival]]:
		var c = par[0][par[1]]
		lados.append({"c": c, "nombre": c.nombre(), "nivel": c.nivel, "ps": c.ps, "max": c.stat("ps"), "estado": c.estado,
			"fase": c.fase(), "tipos": c.tipos(), "vivas": par[0].filter(func(x): return x.ps > 0).size()})
	return lados

func pintar(lados: Array):
	for i in 2:
		var d = lados[i]
		var v = vistas[i]
		v.info.text = "%s: %s (%s) Nv.%d [quedan %d]\nPS %d/%d  %s\n%s | %s" % ["TÚ" if i == 0 else "RIVAL", d.nombre,
			"/".join(d.tipos), d.nivel, d.vivas, d.ps, d.max, d.estado.to_upper(), d.c.habilidad(), d.c.objeto]
		v.barra.max_value = d.max
		if rapido:
			v.barra.value = d.ps
		else:
			create_tween().tween_property(v.barra, "value", float(d.ps), 0.4)
		v.barra.modulate = Color.GREEN if d.ps > d.max / 2.0 else (Color.YELLOW if d.ps > d.max / 4.0 else Color.RED)
		v.dibujo.texture = Sprites.textura(d.nombre)
		v.dibujo.pixel_size = (2.0 + 0.35 * d.fase) / 48.0
		v.dibujo.modulate = Color(1, 1, 1, 1.0 if d.ps > 0 else 0.25)

func decir(t: String, extra: Dictionary = {}):
	for linea in t.split("\n", false):
		cola.append({"texto": linea, "foto": foto(), "extra": extra})
		extra = {}
	if not reproduciendo:
		reproducir()

func reproducir():
	reproduciendo = true
	botones.visible = false
	while not cola.is_empty():
		var e = cola.pop_front()
		registro.text += e.texto + "\n"
		pintar(e.foto)
		if rapido:
			continue
		var espera = 0.8
		if e.extra.has("golpe"):
			escena.atacar(e.extra.quien)
			await get_tree().create_timer(0.25 + e.extra.quien * 0.35).timeout
			escena.efecto(1 - e.extra.quien, e.extra.golpe)
			sonar(e.extra.golpe)
		elif e.extra.has("captura"):
			escena.captura(e.extra.captura)
			sonar("captura")
			espera = 2.6
		elif "evoluciona en" in e.texto:
			sonar("evolucion")
			destello.color.a = 0.0
			var t = create_tween()
			t.tween_property(destello, "color:a", 1.0, 0.6)
			t.tween_property(destello, "color:a", 0.0, 0.8)
			espera = 2.0
		await get_tree().create_timer(espera).timeout
	reproduciendo = false
	botones.visible = true

func sonar(n: String):
	sonido.stream = load("res://musica/%s.wav" % n)
	sonido.play()

func etiqueta(mov: String) -> String:
	var m = Datos.MOVIMIENTOS[mov]
	var t = "%s  (%s · %s)" % [mov, m.tipo, str(m.potencia) if m.potencia > 0 else "estado"]
	if m.potencia > 0:
		var f = 1.0
		for tipo in rivales[activo_rival].tipos():
			f *= Datos.TABLA[m.tipo].get(tipo, 1.0)
		t += " ▲ eficaz" if f > 1.0 else (" ▼ poco eficaz" if f < 1.0 else "")
	return t

func cambiar(i: int):
	var forzado = equipo[activo].ps <= 0
	activo = i
	decir("¡Adelante, %s!\n" % equipo[i].nombre())
	if forzado:
		menu()
	else:
		turno("")

# mov vacío: este turno has cambiado de criatura o usado un objeto
func turno(mov: String):
	var yo = equipo[activo]
	var rival = rivales[activo_rival]
	var relevo = conviene_cambiar()
	rival_cambio = relevo >= 0
	var mov_rival = ""
	var orden = []
	if rival_cambio: # el cambio ocurre antes de tu ataque
		cambios_rival += 1
		activo_rival = relevo
		rival = rivales[relevo]
		partida.registrar(rival, false)
		decir("El rival retira a su criatura y saca a %s." % rival.nombre())
	else:
		mov_rival = rival.movimientos.pick_random() if salvaje else mejor_movimiento()
		orden.append([rival, yo, mov_rival])
	if mov != "":
		orden.append([yo, rival, mov])
	if mov != "" and not rival_cambio:
		var p1 = Datos.MOVIMIENTOS[mov].prioridad
		var p2 = Datos.MOVIMIENTOS[mov_rival].prioridad
		var v1 = yo.velocidad()
		var v2 = rival.velocidad()
		if p1 > p2 or (p1 == p2 and (v1 > v2 or (v1 == v2 and randf() < 0.5))):
			orden.reverse()
	for a in orden:
		if a[0].ps > 0 and a[1].ps > 0:
			var antes = a[1].ps
			var texto = a[0].atacar(a[1], a[2])
			var extra = {"golpe": Datos.MOVIMIENTOS[a[2]].tipo, "quien": 0 if a[0] == yo else 1} if a[1].ps < antes else {}
			decir(texto, extra)
	for c in [yo, rival]:
		var t = c.fin_de_turno()
		if t != "":
			decir(t + "\n")
		if c.ps <= 0:
			decir("%s se ha debilitado.\n" % c.nombre())
	if rival.ps <= 0:
		yo.ganar_ev("velocidad", 4)
		for c in equipo:
			if c.ps > 0:
				var xp = Datos.XP_POR_NIVEL_ENEMIGO * rival.nivel * Datos.modificador_xp(rival.nivel - c.nivel)
				if not salvaje:
					xp *= Datos.XP_BONUS_ENTRENADOR
				decir("%s gana %d XP.\n" % [c.nombre(), roundi(xp)])
				decir(c.ganar_exp(roundi(xp)))
		var siguiente = mejor_relevo()
		if siguiente >= 0:
			activo_rival = siguiente
			partida.registrar(rivales[activo_rival], false)
			decir("El rival saca a %s.\n" % rivales[activo_rival].nombre())
	if equipo.all(func(x): return x.ps <= 0):
		derrota = true
		var perdido = int(partida.dinero / 10.0)
		partida.dinero -= perdido
		decir("Has perdido %d monedas. Te llevan al centro.\n" % perdido)
		final()
	elif rivales.all(func(x): return x.ps <= 0):
		victoria = true
		if not salvaje: # cada entrenador cuenta como una misión
			var recomendado = 0
			for r in rivales:
				recomendado = max(recomendado, r.nivel)
			var extra = roundi(Datos.XP_MISION * Datos.XP_BASE * pow(recomendado, Datos.XP_EXPONENTE))
			decir("¡Misión cumplida! El equipo en pie gana %d XP extra.\n" % extra)
			for c in equipo:
				if c.ps > 0:
					decir(c.ganar_exp(extra))
		if not salvaje:
			var premio = 0
			for r in rivales:
				premio += r.nivel * 20
			partida.dinero += premio
			decir("¡Has ganado %d monedas!\n" % premio)
		else:
			partida.dinero += rival.nivel * 8
			decir("¡Has ganado! Encuentras %d monedas.\n" % (rival.nivel * 8))
		final()
	else:
		menu()

func final():
	for c in equipo: # las bayas usadas se gastan
		if c.objeto_usado and c.objeto.begins_with("Baya"):
			c.objeto = "Ninguno"
	actualizar()
	limpiar()
	boton(fila(), "Continuar", aprender)

func aprender():
	for c in equipo:
		if c.pendientes.is_empty():
			continue
		var nuevo = c.pendientes[0]
		limpiar()
		decir("%s quiere aprender %s. ¿Cuál olvida?\n" % [c.nombre(), nuevo])
		var f = fila()
		for i in c.movimientos.size():
			boton(f, "Olvidar " + c.movimientos[i], resolver.bind(c, i))
		boton(f, "No aprender", resolver.bind(c, -1))
		return
	cerrar()

func resolver(c, i: int):
	var nuevo = c.pendientes.pop_front()
	if i >= 0:
		c.movimientos[i] = nuevo
	aprender()

func cerrar():
	limpiar()
	terminado.emit(derrota)

# --- Inteligencia del rival (solo entrenadores) ---
var rival_cambio = false
var cambios_rival = 0

func eficacia(tipo: String, c) -> float:
	var f = 1.0
	for t in c.tipos():
		f *= Datos.TABLA[tipo].get(t, 1.0)
	return f

func puntuar(atacante, defensor, mov: String) -> float:
	var m = Datos.MOVIMIENTOS[mov]
	if m.potencia == 0: # estados: solo si pueden tener efecto
		var util = defensor.estado == "" and Datos.INMUNES.get(m.estado, "") not in defensor.tipos()
		return 45.0 * m.precision if util else 0.0
	var fisico = not m.especial
	var p = m.potencia * eficacia(m.tipo, defensor) * m.precision
	p *= atacante.stat("ataque" if fisico else "at_esp") / float(defensor.stat("defensa" if fisico else "def_esp"))
	return p * (1.5 if m.tipo in atacante.tipos() else 1.0)

func mejor_movimiento() -> String:
	var rival = rivales[activo_rival]
	var yo = equipo[activo]
	var mejor = rival.movimientos[0]
	var nota = -1.0
	for mov in rival.movimientos:
		var n = puntuar(rival, yo, mov) * randf_range(0.85, 1.15) # algo de variedad
		if n > nota:
			nota = n
			mejor = mov
	return mejor

# Ventaja de una criatura rival frente a la tuya (mayor es mejor)
func ventaja(r) -> float:
	var yo = equipo[activo]
	var ataque = 0.0
	for mov in r.movimientos:
		var m = Datos.MOVIMIENTOS[mov]
		if m.potencia > 0:
			ataque = max(ataque, eficacia(m.tipo, yo))
	var peligro = 0.0
	for t in yo.tipos():
		peligro = max(peligro, eficacia(t, r))
	return ataque - peligro + 0.2 * r.ps / r.stat("ps")

# Índice de la mejor criatura rival disponible, sin contar la actual
func mejor_relevo() -> int:
	var mejor = -1
	for i in rivales.size():
		if i != activo_rival and rivales[i].ps > 0 and (mejor < 0 or ventaja(rivales[i]) > ventaja(rivales[mejor])):
			mejor = i
	return mejor

func conviene_cambiar() -> int:
	var i = mejor_relevo()
	if salvaje or i < 0 or rival_cambio or cambios_rival >= 3:
		return -1
	var actual = ventaja(rivales[activo_rival])
	return i if actual < 0.0 and ventaja(rivales[i]) > actual + 0.9 else -1
