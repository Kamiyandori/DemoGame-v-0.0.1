extends RefCounted

const Datos = preload("res://datos.gd")

var especie: String
var nivel: int
var naturaleza: String
var iv = {}
var ev = {"ps": 0, "ataque": 0, "defensa": 0, "at_esp": 0, "def_esp": 0, "velocidad": 0}
var ps: int
var estado = ""
var turnos_sueno = 0
var exp = 0
var movimientos = []
var pendientes = [] # movimientos que esperan a que olvides otro
var objeto = "Ninguno"
var objeto_usado = false

func _init(nombre: String, niv: int = 5):
	especie = nombre
	nivel = niv
	naturaleza = Datos.NATURALEZAS.keys().pick_random()
	for s in ev:
		iv[s] = randi_range(0, 31)
	ps = stat("ps")
	var tabla = Datos.APRENDIZAJE[info().tipo]
	for l in tabla:
		if l <= nivel:
			movimientos.append(tabla[l])
	if fase() == 2 and movimiento_final() not in movimientos:
		movimientos.append(movimiento_final())
	while movimientos.size() > 4:
		movimientos.pop_front()

func info() -> Dictionary:
	return Datos.ESPECIES[especie]

func fase() -> int:
	return 2 if nivel >= Datos.NIVELES_EVOLUCION[1] else (1 if nivel >= Datos.NIVELES_EVOLUCION[0] else 0)

func nombre() -> String:
	return especie if fase() == 0 else Datos.EVOLUCIONES[especie][fase() - 1]

func tipos() -> Array:
	return [info().tipo, Datos.EVOLUCIONES[especie][2]] if fase() == 2 else [info().tipo]

func habilidad() -> String:
	return Datos.HABILIDAD_MEJORADA[info().habilidad] if fase() == 2 else info().habilidad

# Al llegar a la última fase aprende el ataque fuerte de su segundo tipo
func movimiento_final() -> String:
	return Datos.APRENDIZAJE[Datos.EVOLUCIONES[especie][2]][36]

func stat(s: String) -> int:
	var v = int((2 * int(info().base[s] * Datos.MULT_FASE[fase()]) + iv[s] + int(ev[s] / 4.0)) * nivel / 100.0)
	if s == "ps":
		return v + nivel + 10
	var n = Datos.NATURALEZAS[naturaleza]
	var mult = 1.0
	if n[0] == s:
		mult = 1.1
	elif n[1] == s:
		mult = 0.9
	return int((v + 5) * mult)

# Máximo 252 por estadística y 510 en total
func ganar_ev(s: String, cantidad: int):
	var total = 0
	for k in ev:
		total += ev[k]
	ev[s] += max(0, min(cantidad, 252 - ev[s], 510 - total))

func velocidad() -> float:
	return stat("velocidad") * (1.3 if objeto == "Botas ligeras" else 1.0) * (0.5 if estado == "paralizado" else 1.0)

# Devuelve el texto de lo ocurrido
func atacar(rival, mov: String) -> String:
	var m = Datos.MOVIMIENTOS[mov]
	if estado == "dormido":
		turnos_sueno -= 1
		if turnos_sueno >= 0:
			return "%s está dormido." % nombre()
		estado = ""
	if estado == "congelado":
		if randf() >= 0.2:
			return "%s está congelado." % nombre()
		estado = ""
	if estado == "paralizado" and randf() < 0.25:
		return "%s está paralizado y no puede moverse." % nombre()
	if randf() > m.precision:
		return "%s usa %s, pero falla." % [nombre(), mov]
	if m.potencia == 0:
		var r = rival.alterar(m.estado)
		return "%s usa %s. %s" % [nombre(), mov, r if r != "" else "No tiene efecto."]
	var a = stat("at_esp" if m.especial else "ataque")
	var d = rival.stat("def_esp" if m.especial else "defensa")
	var dano = (2.0 * nivel / 5.0 + 2.0) * m.potencia * a / d / 50.0 + 2.0
	var efecto = 1.0
	for t in rival.tipos():
		efecto *= Datos.TABLA[m.tipo].get(t, 1.0)
	if m.tipo in tipos():
		dano *= 1.5
	if info().habilidad == "Furia ígnea" and m.tipo == "fuego" and ps <= stat("ps") / (2.0 if fase() == 2 else 3.0):
		dano *= 1.8 if fase() == 2 else 1.5
	if rival.info().habilidad == "Corteza dura" and efecto > 1.0:
		dano *= 0.6 if rival.fase() == 2 else 0.75
	if (objeto == "Cinta fuerte" and not m.especial) or (objeto == "Lente arcana" and m.especial):
		dano *= 1.2
	if estado == "quemado" and not m.especial:
		dano *= 0.5
	var final = max(1, int(dano * efecto * randf_range(0.85, 1.0)))
	var aguanta = rival.objeto == "Banda firme" and not rival.objeto_usado and rival.ps == rival.stat("ps") and final >= rival.ps
	if aguanta:
		final = rival.ps - 1
		rival.objeto_usado = true
	rival.ps = max(0, rival.ps - final)
	var texto = "%s usa %s: %d de daño." % [nombre(), mov, final]
	if efecto > 1.0:
		texto += " ¡Es muy eficaz!"
	elif efecto < 1.0:
		texto += " No es muy eficaz..."
	if aguanta:
		texto += " ¡%s aguanta gracias a Banda firme!" % rival.nombre()
	if rival.estado == "congelado" and m.tipo == "fuego":
		rival.estado = ""
		texto += " %s se descongela." % rival.nombre()
	if rival.ps > 0 and m.estado != "" and randf() < m.prob:
		var r = rival.alterar(m.estado)
		if r != "":
			texto += " " + r
	var baya = rival.baya()
	if baya != "":
		texto += " " + baya
	return texto

func curar(cantidad: int):
	ps = min(stat("ps"), ps + max(1, cantidad))

func alterar(nuevo: String) -> String:
	if estado != "" or ps <= 0 or Datos.INMUNES.get(nuevo, "") in tipos():
		return ""
	estado = nuevo
	if nuevo == "dormido":
		turnos_sueno = randi_range(1, 3)
	var texto = "¡%s queda %s!" % [nombre(), nuevo]
	if objeto == "Baya limpia" and not objeto_usado:
		estado = ""
		objeto_usado = true
		texto += " Su Baya limpia lo cura."
	return texto

func exp_necesaria() -> int:
	return roundi(Datos.XP_BASE * pow(nivel, Datos.XP_EXPONENTE))

# Devuelve el texto de las subidas de nivel
func ganar_exp(cantidad: int) -> String:
	var texto = ""
	exp += cantidad
	while nivel < 100 and exp >= exp_necesaria():
		exp -= exp_necesaria()
		var antes = stat("ps")
		var nombre_antes = nombre()
		var fase_antes = fase()
		nivel += 1
		ps += stat("ps") - antes
		texto += "%s sube al nivel %d.\n" % [nombre(), nivel]
		var nuevo = Datos.APRENDIZAJE[info().tipo].get(nivel, "")
		if fase() != fase_antes:
			texto += "¡%s evoluciona en %s!\n" % [nombre_antes, nombre()]
			if fase() == 2:
				nuevo = movimiento_final()
		if nuevo != "" and movimientos.size() < 4:
			movimientos.append(nuevo)
			texto += "%s aprende %s.\n" % [nombre(), nuevo]
		elif nuevo != "":
			pendientes.append(nuevo)
	if nivel == 100:
		exp = 0
	return texto

func descansar():
	ps = stat("ps")
	estado = ""
	objeto_usado = false

func baya() -> String:
	if objeto == "Baya curativa" and not objeto_usado and ps > 0 and ps <= stat("ps") / 2.0:
		objeto_usado = true
		curar(int(stat("ps") / 4.0))
		return "%s come su Baya curativa." % nombre()
	return ""

func fin_de_turno() -> String:
	var texto = []
	if ps > 0 and (estado == "quemado" or estado == "envenenado"):
		ps = max(0, ps - max(1, int(stat("ps") / (16.0 if estado == "quemado" else 8.0))))
		texto.append("%s sufre por estar %s." % [nombre(), estado])
		var b = baya()
		if b != "":
			texto.append(b)
	if ps > 0 and ps < stat("ps") and info().habilidad == "Regeneración":
		curar(int(stat("ps") / (10.0 if fase() == 2 else 16.0)))
		texto.append("%s se regenera." % nombre())
	if ps > 0 and ps < stat("ps") and objeto == "Talismán vital":
		curar(int(stat("ps") / 16.0))
		texto.append("%s se cura con su Talismán vital." % nombre())
	return " ".join(texto)
