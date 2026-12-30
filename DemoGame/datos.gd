extends RefCounted
# Todos los datos del juego. Para añadir contenido, edita solo este archivo.

# Multiplicador de daño: TABLA[tipo_ataque][tipo_defensor]. Si no aparece, es 1.
const TABLA = {
	"fuego": {"planta": 2.0, "hielo": 2.0, "fuego": 0.5, "agua": 0.5, "roca": 0.5},
	"agua": {"fuego": 2.0, "roca": 2.0, "agua": 0.5, "planta": 0.5},
	"planta": {"agua": 2.0, "roca": 2.0, "fuego": 0.5, "planta": 0.5, "volador": 0.5, "veneno": 0.5},
	"eléctrico": {"agua": 2.0, "volador": 2.0, "eléctrico": 0.5, "planta": 0.5},
	"roca": {"fuego": 2.0, "hielo": 2.0, "volador": 2.0},
	"hielo": {"planta": 2.0, "volador": 2.0, "fuego": 0.5, "agua": 0.5, "hielo": 0.5},
	"volador": {"planta": 2.0, "eléctrico": 0.5, "roca": 0.5},
	"veneno": {"planta": 2.0, "veneno": 0.5, "roca": 0.5, "fantasma": 0.5},
	"fantasma": {"fantasma": 2.0, "normal": 0.5},
	"normal": {"roca": 0.5, "fantasma": 0.5},
}

# [estadística que sube 10%, estadística que baja 10%]
const NATURALEZAS = {
	"Audaz": ["ataque", "velocidad"],
	"Firme": ["ataque", "at_esp"],
	"Modesta": ["at_esp", "ataque"],
	"Alegre": ["velocidad", "at_esp"],
	"Serena": ["def_esp", "ataque"],
	"Seria": ["", ""],
}

const MOVIMIENTOS = {
	"Chispa": {"tipo": "eléctrico", "potencia": 55, "especial": true, "prioridad": 0, "precision": 1.0, "estado": "paralizado", "prob": 0.2},
	"Rayo": {"tipo": "eléctrico", "potencia": 95, "especial": true, "prioridad": 0, "precision": 0.9, "estado": "", "prob": 0},
	"Pedrada": {"tipo": "roca", "potencia": 55, "especial": false, "prioridad": 0, "precision": 1.0, "estado": "", "prob": 0},
	"Alud": {"tipo": "roca", "potencia": 95, "especial": false, "prioridad": 0, "precision": 0.85, "estado": "", "prob": 0},
	"Carámbano": {"tipo": "hielo", "potencia": 55, "especial": false, "prioridad": 0, "precision": 1.0, "estado": "", "prob": 0},
	"Ventisca": {"tipo": "hielo", "potencia": 100, "especial": true, "prioridad": 0, "precision": 0.75, "estado": "congelado", "prob": 0.1},
	"Picotazo": {"tipo": "volador", "potencia": 55, "especial": false, "prioridad": 0, "precision": 1.0, "estado": "", "prob": 0},
	"Vendaval": {"tipo": "volador", "potencia": 95, "especial": true, "prioridad": 0, "precision": 0.85, "estado": "", "prob": 0},
	"Aguijón": {"tipo": "veneno", "potencia": 50, "especial": false, "prioridad": 0, "precision": 1.0, "estado": "envenenado", "prob": 0.2},
	"Lodo tóxico": {"tipo": "veneno", "potencia": 90, "especial": true, "prioridad": 0, "precision": 0.9, "estado": "envenenado", "prob": 0.2},
	"Susto": {"tipo": "fantasma", "potencia": 55, "especial": true, "prioridad": 0, "precision": 1.0, "estado": "", "prob": 0},
	"Sombra": {"tipo": "fantasma", "potencia": 90, "especial": true, "prioridad": 0, "precision": 0.9, "estado": "", "prob": 0},
	"Burbujas": {"tipo": "agua", "potencia": 45, "especial": true, "prioridad": 0, "precision": 1.0, "estado": "", "prob": 0},
	"Megagolpe": {"tipo": "normal", "potencia": 100, "especial": false, "prioridad": 0, "precision": 0.8, "estado": "", "prob": 0},
	"Zarpazo": {"tipo": "normal", "potencia": 55, "especial": false, "prioridad": 0, "precision": 1.0, "estado": "", "prob": 0},
	"Placaje": {"tipo": "normal", "potencia": 40, "especial": false, "prioridad": 0, "precision": 1.0, "estado": "", "prob": 0},
	"Embestida veloz": {"tipo": "normal", "potencia": 30, "especial": false, "prioridad": 1, "precision": 1.0, "estado": "", "prob": 0},
	"Golpetazo": {"tipo": "normal", "potencia": 70, "especial": false, "prioridad": 0, "precision": 0.95, "estado": "", "prob": 0},
	"Canto arrullador": {"tipo": "normal", "potencia": 0, "especial": false, "prioridad": 0, "precision": 0.6, "estado": "dormido", "prob": 1.0},
	"Llamarada corta": {"tipo": "fuego", "potencia": 60, "especial": true, "prioridad": 0, "precision": 1.0, "estado": "quemado", "prob": 0.1},
	"Fuego fatuo": {"tipo": "fuego", "potencia": 0, "especial": true, "prioridad": 0, "precision": 0.85, "estado": "quemado", "prob": 1.0},
	"Infierno": {"tipo": "fuego", "potencia": 100, "especial": true, "prioridad": 0, "precision": 0.85, "estado": "quemado", "prob": 0.2},
	"Chorro": {"tipo": "agua", "potencia": 60, "especial": true, "prioridad": 0, "precision": 1.0, "estado": "", "prob": 0},
	"Aliento helado": {"tipo": "hielo", "potencia": 55, "especial": true, "prioridad": 0, "precision": 0.95, "estado": "congelado", "prob": 0.2},
	"Torrente": {"tipo": "agua", "potencia": 95, "especial": true, "prioridad": 0, "precision": 0.85, "estado": "", "prob": 0},
	"Hoja filosa": {"tipo": "planta", "potencia": 60, "especial": false, "prioridad": 0, "precision": 1.0, "estado": "", "prob": 0},
	"Polvo tóxico": {"tipo": "planta", "potencia": 0, "especial": false, "prioridad": 0, "precision": 0.9, "estado": "envenenado", "prob": 1.0},
	"Espora paralizante": {"tipo": "planta", "potencia": 0, "especial": false, "prioridad": 0, "precision": 0.85, "estado": "paralizado", "prob": 1.0},
	"Tallo gigante": {"tipo": "planta", "potencia": 95, "especial": false, "prioridad": 0, "precision": 0.85, "estado": "paralizado", "prob": 0.2},
}

# Nivel: movimiento que se aprende, según el tipo de la criatura
const APRENDIZAJE = {
	"eléctrico": {1: "Placaje", 3: "Chispa", 8: "Embestida veloz", 12: "Zarpazo", 16: "Golpetazo", 24: "Canto arrullador", 36: "Rayo"},
	"roca": {1: "Placaje", 3: "Pedrada", 8: "Embestida veloz", 12: "Zarpazo", 16: "Golpetazo", 24: "Canto arrullador", 36: "Alud"},
	"hielo": {1: "Placaje", 3: "Carámbano", 8: "Embestida veloz", 12: "Aliento helado", 16: "Golpetazo", 24: "Canto arrullador", 36: "Ventisca"},
	"volador": {1: "Placaje", 3: "Picotazo", 8: "Embestida veloz", 12: "Zarpazo", 16: "Golpetazo", 24: "Canto arrullador", 36: "Vendaval"},
	"veneno": {1: "Placaje", 3: "Aguijón", 8: "Embestida veloz", 12: "Polvo tóxico", 16: "Golpetazo", 24: "Canto arrullador", 36: "Lodo tóxico"},
	"fantasma": {1: "Placaje", 3: "Susto", 8: "Embestida veloz", 12: "Fuego fatuo", 16: "Golpetazo", 24: "Canto arrullador", 36: "Sombra"},
	"normal": {1: "Placaje", 3: "Zarpazo", 8: "Embestida veloz", 12: "Espora paralizante", 16: "Golpetazo", 24: "Canto arrullador", 36: "Megagolpe"},
	"fuego": {1: "Placaje", 3: "Llamarada corta", 8: "Embestida veloz", 12: "Fuego fatuo", 16: "Golpetazo", 24: "Canto arrullador", 36: "Infierno"},
	"agua": {1: "Placaje", 3: "Chorro", 8: "Embestida veloz", 12: "Burbujas", 16: "Golpetazo", 24: "Canto arrullador", 36: "Torrente"},
	"planta": {1: "Placaje", 3: "Hoja filosa", 8: "Polvo tóxico", 12: "Espora paralizante", 16: "Golpetazo", 24: "Canto arrullador", 36: "Tallo gigante"},
}

# Tipos que no pueden sufrir un estado
const INMUNES = {"quemado": "fuego", "congelado": "hielo", "envenenado": "veneno", "paralizado": "eléctrico"}

const ESPECIES = {
	"Voltio": {"tipo": "eléctrico", "habilidad": "Regeneración",
		"base": {"ps": 45, "ataque": 45, "defensa": 42, "at_esp": 66, "def_esp": 50, "velocidad": 72}},
	"Guijo": {"tipo": "roca", "habilidad": "Corteza dura",
		"base": {"ps": 55, "ataque": 68, "defensa": 75, "at_esp": 35, "def_esp": 45, "velocidad": 30}},
	"Nevin": {"tipo": "hielo", "habilidad": "Corteza dura",
		"base": {"ps": 52, "ataque": 55, "defensa": 52, "at_esp": 60, "def_esp": 55, "velocidad": 45}},
	"Plumín": {"tipo": "volador", "habilidad": "Regeneración",
		"base": {"ps": 48, "ataque": 60, "defensa": 45, "at_esp": 48, "def_esp": 45, "velocidad": 70}},
	"Toxo": {"tipo": "veneno", "habilidad": "Regeneración",
		"base": {"ps": 58, "ataque": 50, "defensa": 55, "at_esp": 60, "def_esp": 55, "velocidad": 40}},
	"Farolín": {"tipo": "fantasma", "habilidad": "Corteza dura",
		"base": {"ps": 46, "ataque": 40, "defensa": 45, "at_esp": 70, "def_esp": 62, "velocidad": 58}},
	"Pelusa": {"tipo": "normal", "habilidad": "Regeneración",
		"base": {"ps": 65, "ataque": 60, "defensa": 48, "at_esp": 45, "def_esp": 50, "velocidad": 55}},
	"Brasito": {"tipo": "fuego", "habilidad": "Furia ígnea",
		"base": {"ps": 45, "ataque": 52, "defensa": 43, "at_esp": 65, "def_esp": 50, "velocidad": 65}},
	"Gotin": {"tipo": "agua", "habilidad": "Regeneración",
		"base": {"ps": 55, "ataque": 48, "defensa": 60, "at_esp": 55, "def_esp": 60, "velocidad": 43}},
	"Brotón": {"tipo": "planta", "habilidad": "Corteza dura",
		"base": {"ps": 55, "ataque": 62, "defensa": 55, "at_esp": 50, "def_esp": 55, "velocidad": 45}},
}

const OBJETOS = {
	"Ninguno": "Sin efecto.",
	"Baya limpia": "Cura un estado alterado (1 uso).",
	"Cinta fuerte": "+20% a los ataques físicos.",
	"Lente arcana": "+20% a los ataques especiales.",
	"Botas ligeras": "+30% de velocidad.",
	"Talismán vital": "Recupera 1/16 de PS cada turno.",
	"Baya curativa": "Recupera 25% de PS al bajar de la mitad (1 uso).",
	"Banda firme": "Con los PS llenos, aguanta un golpe con 1 PS (1 uso).",
}

# Precio en la tienda. "equipo": true significa que se puede equipar
const TIENDA = {
	"Cápsula": 200, "Supercápsula": 600, "Poción": 300, "Superpoción": 700,
	"Cura total": 600, "Revivir": 1000, "Baya limpia": 400, "Baya curativa": 400,
	"Cinta fuerte": 1200, "Lente arcana": 1200, "Botas ligeras": 1500,
	"Talismán vital": 1800, "Banda firme": 1200,
}
const CONSUMIBLES = {
	"Cápsula": "Captura criaturas salvajes.",
	"Supercápsula": "Captura con 1,5 veces más probabilidad.",
	"Poción": "Recupera 20 PS.",
	"Superpoción": "Recupera 60 PS.",
	"Cura total": "Cura cualquier estado.",
	"Revivir": "Reanima con la mitad de los PS.",
}

# Especies retiradas: las partidas antiguas se convierten a las del mismo tipo
const CONVERSION = {"Ascuo": "Brasito", "Nutrel": "Gotin", "Musguin": "Brotón"}

# Fases 2 y 3 de cada especie, y el segundo tipo que gana en la última
const EVOLUCIONES = {
	"Brasito": ["Brasallo", "Volcarrey", "volador"],
	"Gotin": ["Mareón", "Abisalón", "hielo"],
	"Brotón": ["Arbusco", "Robledón", "roca"],
	"Voltio": ["Voltigón", "Tempestrón", "volador"],
	"Guijo": ["Rocallo", "Montañor", "fuego"],
	"Nevin": ["Escarchón", "Glaciarca", "agua"],
	"Plumín": ["Alacor", "Ventarrey", "normal"],
	"Toxo": ["Toxilo", "Miasmor", "fantasma"],
	"Farolín": ["Farolumbre", "Espectrolux", "fuego"],
	"Pelusa": ["Pelambro", "Melenón", "roca"],
}
const NIVELES_EVOLUCION = [20, 45]
const MULT_FASE = [1.0, 1.3, 1.65]
const HABILIDAD_MEJORADA = {"Furia ígnea": "Furia volcánica", "Corteza dura": "Coraza ancestral", "Regeneración": "Regeneración vital"}

# --- Progresión: ajusta aquí el ritmo ---
const XP_BASE = 20.0        # XP para subir: XP_BASE * nivel ^ XP_EXPONENTE
const XP_EXPONENTE = 1.5
const XP_POR_NIVEL_ENEMIGO = 20.0
const XP_BONUS_ENTRENADOR = 1.5
const XP_MISION = 3.0       # niveles de XP extra al vencer a un entrenador

# Modificador según (nivel del enemigo - nivel de tu criatura)
static func modificador_xp(dif: int) -> float:
	for tramo in [[10, 1.5], [5, 1.3], [2, 1.15], [-1, 1.0], [-4, 0.75], [-9, 0.45]]:
		if dif >= tramo[0]:
			return tramo[1]
	return 0.1

const INICIALES = ["Brasito", "Gotin", "Brotón"]

# Criaturas salvajes y sus niveles en cada zona
const ZONAS = [
	{"nombre": "Pradera Inicial", "salvajes": ["Brasito", "Gotin", "Brotón", "Pelusa", "Plumín"], "niveles": [3, 9]},
	{"nombre": "Sierra Alta", "salvajes": ["Voltio", "Guijo", "Nevin", "Toxo", "Farolín"], "niveles": [16, 24]},
]

const ENTRENADORES = {
	"1": {"nombre": "Lucas", "ronda": "Clasificatoria 1", "equipo": [["Pelusa", 6]], "premio": 500, "antes": "Es mi primer torneo. ¡No pienso caer en la primera ronda!", "despues": "Has ganado limpiamente. Llega lejos por los dos."},
	"2": {"nombre": "Marta", "ronda": "Clasificatoria 2", "equipo": [["Plumín", 9], ["Gotin", 10]], "premio": 800, "antes": "El año pasado me quedé a un combate de la sierra. Esta vez no.", "despues": "Otro año será. Cuidado con Iván, estudia mucho los tipos."},
	"3": {"nombre": "Iván", "ronda": "Clasificatoria 3", "equipo": [["Brasito", 11], ["Brotón", 11], ["Pelusa", 12]], "premio": 1200, "antes": "He anotado cómo combates. ¿Podrás sorprenderme?", "despues": "No estaba en mis apuntes. La sierra es tuya."},
	"4": {"nombre": "Nora", "ronda": "Cuartos de final", "equipo": [["Voltio", 21], ["Nevin", 22]], "premio": 1800, "antes": "Aquí arriba quedan los buenos de verdad. ¡A calentarse!", "despues": "Vaya energía. Álex te está esperando."},
	"5": {"nombre": "Álex", "ronda": "Semifinal", "equipo": [["Guijo", 24], ["Toxo", 24], ["Farolín", 25]], "premio": 2200, "antes": "Salimos del mismo pueblo, pero solo uno llegará a la final. ¡Seré yo!", "despues": "Me has ganado... Ahora tienes que ganarlo todo, ¿me oyes?"},
	"J": {"nombre": "Campeona Vera", "ronda": "Gran final", "equipo": [["Nevin", 30], ["Farolín", 31], ["Guijo", 33]], "premio": 6000, "antes": "Llevo tres años sin perder este torneo. Demuéstrame quién es el mejor entrenador.", "despues": "El título es tuyo. Hoy el mejor entrenador eres tú."},
}

const ORDEN_TORNEO = ["1", "2", "3", "4", "5", "J"]

const INTRO = [
	"Presentador: ¡Bienvenidos al Torneo de la Cumbre, donde se decide quién es el mejor entrenador!",
	"Presentador: Tres rondas clasificatorias en la Pradera y, en la Sierra Alta, cuartos, semifinal y la gran final contra la campeona Vera.",
	"Álex: ¡Nos vemos arriba! Y no se te ocurra perder antes de que te gane yo.",
	"Presentador: Tu primer rival es Lucas, el de la camiseta morada. Puedes entrenar antes en la hierba alta.",
]

const CARTELES = ["PUEBLO BROTE, sede de las clasificatorias del Torneo de la Cumbre.", "SIERRA ALTA. Fases finales del torneo. La campeona espera al este."]

const VECINOS = {
	"w": {"nombre": "Abuelo Tomás", "gorra": "#8a8a8a", "ropa": "#8a6d3b", "consejo": "Pulsa X para ver tu equipo y tu mochila. Delante de alguien o de algo, pulsa Z."},
	"x": {"nombre": "Lola", "gorra": "#e85a8a", "ropa": "#f2c14e", "consejo": "El fuego vence a la planta, la planta al agua y el agua al fuego. Mira si tu ataque dice 'eficaz'."},
	"y": {"nombre": "Pescador Rai", "gorra": "#2f86e0", "ropa": "#4a7a5a", "consejo": "Antes de lanzar una cápsula, baja los PS del rival o déjalo dormido o paralizado."},
	"z": {"nombre": "Profesora Alma", "gorra": "#5a3525", "ropa": "#ffffff", "consejo": "Tus criaturas evolucionan al nivel 20 y al 45. En la última fase ganan un segundo tipo."},
	"v": {"nombre": "Montañera Iris", "gorra": "#ff8c2b", "ropa": "#3a7ca5", "consejo": "Contra las criaturas de roca usa ataques de agua o de planta."},
	"u": {"nombre": "Ermitaño Gil", "gorra": "#444444", "ropa": "#6b56b0", "consejo": "Guarda en una ranura antes de retar a la Guardiana, y lleva algún Revivir."},
}
