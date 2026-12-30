extends RefCounted
# Todo lo que se guarda: equipo, almacén, mochila y dinero

const Datos = preload("res://datos.gd")
const Criatura = preload("res://criatura.gd")
const RUTA = "user://partida.json"
const CAMPOS = ["especie", "nivel", "naturaleza", "iv", "ev", "exp", "movimientos", "pendientes", "objeto", "ps", "estado", "turnos_sueno"]
const MAX_EQUIPO = 3
const MAX_TOTAL = 10

var equipo = []
var vistos = {}
var capturados = {}
var caja = []
var mochila = {"Cápsula": 5, "Poción": 3}
var dinero = 1000
var pos = [2, 2]
var zona = 0
var vencidos = {}
var elegido = false
var intro_vista = false

func nueva():
	var nombres = Datos.ESPECIES.keys()
	nombres.shuffle()
	equipo = [Criatura.new(nombres[0])]
	caja = []
	vistos = {}
	capturados = {}
	registrar(equipo[0], true)
	mochila = {"Cápsula": 5, "Poción": 3}
	dinero = 1500
	pos = [2, 2]
	zona = 0
	vencidos = {}
	elegido = false
	intro_vista = false

func registrar(c, atrapado: bool):
	vistos[c.nombre()] = true
	if atrapado:
		capturados[c.nombre()] = true

func sumar(objeto: String, n: int):
	mochila[objeto] = mochila.get(objeto, 0) + n
	if mochila[objeto] <= 0:
		mochila.erase(objeto)

func curar_todo():
	for c in equipo + caja:
		c.descansar()

# Usa un consumible sobre una criatura. Devuelve false si no tiene efecto
func usar(objeto: String, c) -> bool:
	var maximo = c.stat("ps")
	if (objeto == "Poción" or objeto == "Superpoción") and c.ps > 0 and c.ps < maximo:
		c.curar(20 if objeto == "Poción" else 60)
	elif objeto == "Cura total" and c.ps > 0 and c.estado != "":
		c.estado = ""
	elif objeto == "Revivir" and c.ps <= 0:
		c.ps = int(maximo / 2.0)
		c.estado = ""
	else:
		return false
	sumar(objeto, -1)
	return true

func equipar(c, objeto: String):
	if c.objeto != "Ninguno":
		sumar(c.objeto, 1)
	c.objeto = objeto
	c.objeto_usado = false
	if objeto != "Ninguno":
		sumar(objeto, -1)

func a_diccionario(c) -> Dictionary:
	var d = {}
	for k in CAMPOS:
		d[k] = c.get(k)
	return d

func a_criatura(d: Dictionary):
	d.especie = Datos.CONVERSION.get(d.especie, d.especie)
	var c = Criatura.new(d.especie, int(d.nivel))
	for k in CAMPOS:
		if d.has(k):
			c.set(k, d[k])
	c.nivel = int(d.nivel)
	c.exp = int(d.get("exp", 0))
	for k in c.ev:
		c.iv[k] = int(c.iv[k])
		c.ev[k] = int(c.ev[k])
	c.ps = int(d.ps) if d.has("ps") else c.stat("ps")
	c.turnos_sueno = int(d.get("turnos_sueno", 0))
	if c.fase() == 2:
		var m = c.movimiento_final()
		if m not in c.movimientos and m not in c.pendientes:
			if c.movimientos.size() < 4:
				c.movimientos.append(m)
			else:
				c.pendientes.append(m)
	return c

func guardar():
	for c in equipo + caja: # anota también las evoluciones
		registrar(c, true)
	var f = FileAccess.open(RUTA, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"equipo": equipo.map(a_diccionario), "caja": caja.map(a_diccionario),
			"mochila": mochila, "dinero": dinero, "pos": pos, "zona": zona, "vencidos": vencidos, "elegido": elegido, "intro_vista": intro_vista, "vistos": vistos, "capturados": capturados}))

func cargar():
	nueva()
	if not FileAccess.file_exists(RUTA):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(RUTA))
	if d is Array: # partida de la versión anterior
		d = {"equipo": d}
	if not d is Dictionary or d.get("equipo", []).is_empty():
		return
	equipo = d.equipo.map(a_criatura)
	caja = d.get("caja", []).map(a_criatura)
	# al empezar a jugar nadie arrastra estados alterados
	for c in equipo + caja:
		c.estado = ""
		c.turnos_sueno = 0
	dinero = int(d.get("dinero", dinero))
	if d.has("mochila"):
		mochila = {}
		for k in d.mochila:
			mochila[k] = int(d.mochila[k])
	elegido = d.get("elegido", true)
	zona = int(d.get("zona", 0))
	intro_vista = d.get("intro_vista", false)
	vencidos = d.get("vencidos", {})
	vistos = d.get("vistos", {})
	capturados = d.get("capturados", {})
	for registro in [vistos, capturados]:
		for vieja in Datos.CONVERSION:
			if registro.has(vieja):
				registro.erase(vieja)
				registro[Datos.CONVERSION[vieja]] = true
	for c in equipo + caja:
		registrar(c, true)
	pos = d.get("pos", pos).map(func(v): return int(v))
