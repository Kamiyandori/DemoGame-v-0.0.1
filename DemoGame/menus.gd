extends Control
# Menús: equipo, estado, mochila, tienda y almacén

const Datos = preload("res://datos.gd")
const Sprites = preload("res://sprites.gd")
const Criatura = preload("res://criatura.gd")

signal cerrado

var partida
var titulo: Label
var lista: VBoxContainer

func _ready():
	var fondo = ColorRect.new()
	fondo.color = Color("22304a")
	add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var caja = VBoxContainer.new()
	add_child(caja)
	caja.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 24)
	titulo = Label.new()
	titulo.add_theme_font_size_override("font_size", 26)
	caja.add_child(titulo)
	var scroll = ScrollContainer.new()
	scroll.follow_focus = true
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	caja.add_child(scroll)
	lista = VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(lista)

func pagina(t: String):
	visible = true
	titulo.text = t
	for n in lista.get_children():
		lista.remove_child(n)
		n.queue_free()

func texto(t: String):
	var l = Label.new()
	l.text = t
	lista.add_child(l)

func boton(t: String, accion: Callable, icono: String = ""):
	var b = Button.new()
	b.text = t
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	if icono != "":
		b.icon = Sprites.icono(icono)
		b.expand_icon = true
		b.custom_minimum_size.y = 56
	b.pressed.connect(accion)
	lista.add_child(b)

func cerrar():
	visible = false
	partida.guardar()
	cerrado.emit()

func resumen(c) -> String:
	return "%s  Nv.%d  PS %d/%d  %s  [%s]" % [c.nombre(), c.nivel, c.ps, c.stat("ps"), c.estado.to_upper(), c.objeto]

func inicial():
	pagina("Elige a tu primera criatura")
	for e in Datos.INICIALES:
		boton("%s  (%s)" % [e, Datos.ESPECIES[e].tipo], func():
			partida.equipo = [Criatura.new(e)]
			partida.vistos = {}
			partida.capturados = {}
			partida.elegido = true
			cerrar(), e)

func principal():
	pagina("Menú  —  %d monedas" % partida.dinero)
	boton("Equipo", ver_equipo)
	boton("Mochila", mochila)
	boton("Torneo", torneo)
	boton("Criaturadex", dex)
	boton("MODO PRUEBA: +5 niveles al equipo", func():
		var avisos = ""
		for c in partida.equipo:
			for i in 5:
				avisos += c.ganar_exp(c.exp_necesaria() - c.exp)
			for m in c.pendientes: # en modo prueba se olvida el más antiguo
				c.movimientos.pop_front()
				c.movimientos.append(m)
			c.pendientes = []
		partida.guardar()
		pagina("Niveles subidos")
		texto(avisos)
		boton("Volver", principal))
	boton("Guardar y cargar", ranuras)
	boton("Nueva partida", func():
		pagina("¿Borrar todo y empezar de cero?")
		boton("No", principal)
		boton("Sí, empezar de cero", func():
			partida.nueva()
			cerrar()
			get_tree().reload_current_scene()))
	boton("Cerrar", cerrar)

const RANURAS = 3

func ruta_ranura(n: int) -> String:
	return "user://ranura%d.json" % n

func describir(n: int) -> String:
	if not FileAccess.file_exists(ruta_ranura(n)):
		return "vacía"
	var d = JSON.parse_string(FileAccess.get_file_as_string(ruta_ranura(n)))
	if not d is Dictionary:
		return "dañada"
	var nivel = 0
	for c in d.equipo:
		nivel = max(nivel, int(c.nivel))
	var fecha = Time.get_datetime_string_from_unix_time(FileAccess.get_modified_time(ruta_ranura(n)) + Time.get_time_zone_from_system().bias * 60, true)
	return "Nv. máx. %d, %d monedas, %d entrenadores vencidos (%s)" % [nivel, int(d.dinero), d.get("vencidos", {}).size(), fecha.left(16)]

func ranuras(aviso: String = ""):
	pagina("Guardar y cargar")
	if aviso != "":
		texto(aviso)
	for n in range(1, RANURAS + 1):
		texto("Ranura %d: %s" % [n, describir(n)])
		boton("Guardar en la ranura %d" % n, func():
			if FileAccess.file_exists(ruta_ranura(n)):
				confirmar("¿Sobrescribir la ranura %d?" % n, guardar_ranura.bind(n))
			else:
				guardar_ranura(n))
		if describir(n) not in ["vacía", "dañada"]:
			boton("Cargar la ranura %d" % n, func():
				confirmar("¿Cargar la ranura %d? Perderás lo que no hayas guardado en otra ranura." % n, cargar_ranura.bind(n)))
	boton("Volver", principal)

func confirmar(pregunta: String, accion: Callable):
	pagina(pregunta)
	boton("No", ranuras)
	boton("Sí", accion)

func guardar_ranura(n: int):
	partida.guardar()
	var f = FileAccess.open(ruta_ranura(n), FileAccess.WRITE)
	if f:
		f.store_string(FileAccess.get_file_as_string(partida.RUTA))
		f.close()
		ranuras("Partida guardada en la ranura %d." % n)
	else:
		ranuras("No se ha podido guardar.")

# Copia la ranura sobre la partida actual y reinicia el juego
func cargar_ranura(n: int):
	var f = FileAccess.open(partida.RUTA, FileAccess.WRITE)
	if not f:
		ranuras("No se ha podido cargar.")
		return
	f.store_string(FileAccess.get_file_as_string(ruta_ranura(n)))
	f.close()
	get_tree().reload_current_scene()

func torneo():
	pagina("Torneo de la Cumbre")
	for id in Datos.ORDEN_TORNEO:
		var e = Datos.ENTRENADORES[id]
		texto("%s  %s — %s" % ["✔" if partida.vencidos.has(id) else "○", e.ronda, e.nombre])
	if partida.vencidos.has("J"):
		texto("¡Eres el mejor entrenador del torneo!")
	boton("Volver", principal)

func ver_equipo():
	pagina("Equipo")
	for i in partida.equipo.size():
		boton(resumen(partida.equipo[i]), estado.bind(i), partida.equipo[i].nombre())
	boton("Volver", principal)

func estado(i: int):
	var c = partida.equipo[i]
	pagina(resumen(c))
	var nombres = {"ps": "PS", "ataque": "Ataque", "defensa": "Defensa", "at_esp": "At. Esp.", "def_esp": "Def. Esp.", "velocidad": "Velocidad"}
	texto("Tipo: %s | Habilidad: %s | Naturaleza: %s\nExperiencia: %d/%d" % ["/".join(c.tipos()), c.habilidad(), c.naturaleza, c.exp, c.exp_necesaria()])
	var imagen = TextureRect.new()
	imagen.texture = Sprites.textura(c.nombre())
	imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	imagen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	imagen.custom_minimum_size = Vector2(180, 180)
	imagen.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	imagen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	lista.add_child(imagen)
	var t = ""
	for s in nombres:
		t += "%s: %d   (IV %d, EV %d)\n" % [nombres[s], c.stat(s), c.iv[s], c.ev[s]]
	texto(t)
	texto("Movimientos: " + ", ".join(c.movimientos))
	if i > 0:
		boton("Poner primero", func():
			partida.equipo.remove_at(i)
			partida.equipo.push_front(c)
			ver_equipo())
	for o in partida.mochila:
		if Datos.OBJETOS.has(o):
			boton("Equipar %s: %s" % [o, Datos.OBJETOS[o]], func():
				partida.equipar(c, o)
				estado(i), o)
	if c.objeto != "Ninguno":
		boton("Quitar " + c.objeto, func():
			partida.equipar(c, "Ninguno")
			estado(i), c.objeto)
	boton("Volver", ver_equipo)

func mochila():
	pagina("Mochila")
	if partida.mochila.is_empty():
		texto("Está vacía.")
	for o in partida.mochila:
		var desc = Datos.CONSUMIBLES.get(o, Datos.OBJETOS.get(o, ""))
		boton("%s x%d — %s" % [o, partida.mochila[o], desc], elegir.bind(o), o)
	boton("Volver", principal)

func elegir(o: String):
	if o.ends_with("ápsula"):
		return
	pagina("¿Para quién es %s?" % o)
	for c in partida.equipo:
		boton(resumen(c), func():
			if Datos.CONSUMIBLES.has(o):
				partida.usar(o, c)
			else:
				partida.equipar(c, o)
			mochila(), c.nombre())
	boton("Volver", mochila)

# [nombre, especie base, fase] de las 30 formas
func formas() -> Array:
	var lista_formas = []
	for e in Datos.ESPECIES:
		var ev = Datos.EVOLUCIONES[e]
		lista_formas.append_array([[e, e, 0], [ev[0], e, 1], [ev[1], e, 2]])
	return lista_formas

func dex():
	var todas = formas()
	var vistas = todas.filter(func(f): return partida.vistos.has(f[0])).size()
	var atrapadas = todas.filter(func(f): return partida.capturados.has(f[0])).size()
	pagina("Criaturadex  —  vistas %d/%d, capturadas %d/%d" % [vistas, todas.size(), atrapadas, todas.size()])
	for i in todas.size():
		var n = todas[i][0]
		if partida.vistos.has(n):
			boton("N.º %03d  %s  %s" % [i + 1, n, "● capturada" if partida.capturados.has(n) else "○ vista"], entrada.bind(todas[i]), n)
		else:
			boton("N.º %03d  ???" % (i + 1), dex)
	boton("Volver", principal)

func entrada(f: Array):
	var n = f[0]
	var d = Datos.ESPECIES[f[1]]
	pagina(n)
	var imagen = TextureRect.new()
	imagen.texture = Sprites.textura(n)
	imagen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	imagen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	imagen.custom_minimum_size = Vector2(180, 180)
	imagen.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	lista.add_child(imagen)
	var tipo = d.tipo + ("/" + Datos.EVOLUCIONES[f[1]][2] if f[2] == 2 else "")
	texto("Tipo: %s | Fase %d de 3" % [tipo, f[2] + 1])
	if f[2] < 2:
		texto("Evoluciona al nivel %d." % Datos.NIVELES_EVOLUCION[f[2]])
	if partida.capturados.has(n):
		var t = "Habilidad: %s\nEstadísticas base:" % (Datos.HABILIDAD_MEJORADA[d.habilidad] if f[2] == 2 else d.habilidad)
		for s in d.base:
			t += " %s %d," % [s, int(d.base[s] * Datos.MULT_FASE[f[2]])]
		texto(t.trim_suffix(","))
	else:
		texto("Captúrala para saber más.")
	boton("Volver", dex)

func tienda():
	pagina("Tienda  —  %d monedas" % partida.dinero)
	for o in Datos.TIENDA:
		var precio = Datos.TIENDA[o]
		var desc = Datos.CONSUMIBLES.get(o, Datos.OBJETOS.get(o, ""))
		boton("%s (%d) — %s  [tienes %d]" % [o, precio, desc, partida.mochila.get(o, 0)], func():
			if partida.dinero >= precio:
				partida.dinero -= precio
				partida.sumar(o, 1)
			tienda(), o)
	boton("Salir", cerrar)

func almacen():
	pagina("Almacén  —  equipo %d/%d, total %d/%d" % [partida.equipo.size(), partida.MAX_EQUIPO, partida.equipo.size() + partida.caja.size(), partida.MAX_TOTAL])
	texto("Tu equipo (pulsa para depositar):")
	for c in partida.equipo:
		boton(resumen(c), func():
			# siempre debe quedar alguien que pueda combatir
			if partida.equipo.any(func(x): return x != c and x.ps > 0):
				partida.equipo.erase(c)
				partida.caja.append(c)
			almacen(), c.nombre())
	texto("Almacén:")
	for c in partida.caja:
		boton(resumen(c), ficha_caja.bind(c), c.nombre())
	boton("Salir", cerrar)

func ficha_caja(c):
	pagina(resumen(c))
	if partida.equipo.size() < partida.MAX_EQUIPO:
		boton("Sacar al equipo", func():
			partida.caja.erase(c)
			partida.equipo.append(c)
			almacen())
	else:
		texto("Tu equipo está lleno: deposita antes a otra criatura.")
	boton("Liberar", func():
		pagina("¿Seguro que quieres liberar a %s?" % c.nombre())
		boton("No", almacen)
		boton("Sí, liberar", func():
			if c.objeto != "Ninguno":
				partida.sumar(c.objeto, 1)
			partida.caja.erase(c)
			almacen()))
	boton("Volver", almacen)
