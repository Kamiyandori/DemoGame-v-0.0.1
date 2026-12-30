extends RefCounted
# Dibujos provisionales en SVG, uno por especie (lienzo de 100x100)

const OJOS = '<circle cx="40" cy="52" r="5" fill="#222"/><circle cx="60" cy="52" r="5" fill="#222"/><circle cx="42" cy="50" r="1.8" fill="#fff"/><circle cx="62" cy="50" r="1.8" fill="#fff"/>'

const DIBUJOS = {
	"Voltio": '<path d="M38 30L26 10M62 30L74 10" stroke="#555" stroke-width="4"/><circle cx="26" cy="10" r="6" fill="#ffe83d"/><circle cx="74" cy="10" r="6" fill="#ffe83d"/><ellipse cx="22" cy="55" rx="16" ry="10" fill="#dff6ff"/><ellipse cx="78" cy="55" rx="16" ry="10" fill="#dff6ff"/><circle cx="50" cy="54" r="27" fill="#ffd21f"/><path d="M55 64L42 80H50L45 96L64 74H55L60 64Z" fill="#fff36b" stroke="#8a6d00" stroke-width="2"/>',
	"Guijo": '<path d="M18 78L24 44L46 26L74 34L86 62L78 84L40 90Z" fill="#9a8a78"/><path d="M46 26L52 14L66 18L74 34Z" fill="#7d6e5e"/><path d="M24 44L40 40L34 62L18 78Z" fill="#b5a593"/><ellipse cx="34" cy="90" rx="12" ry="7" fill="#6f6153"/><ellipse cx="68" cy="88" rx="12" ry="7" fill="#6f6153"/><path d="M42 68H58" stroke="#3a3026" stroke-width="4"/>',
	"Nevin": '<path d="M50 6L62 26L84 30L76 52L88 72L64 76L50 94L36 76L12 72L24 52L16 30L38 26Z" fill="#9fe3f7" stroke="#4aa8d0" stroke-width="3"/><circle cx="50" cy="56" r="24" fill="#e8fbff"/><path d="M43 66Q50 71 57 66" stroke="#2b7393" stroke-width="3" fill="none"/>',
	"Plumín": '<path d="M28 52Q2 30 6 62Q14 58 16 68Q22 64 32 72ZM72 52Q98 30 94 62Q86 58 84 68Q78 64 68 72Z" fill="#7d9be8"/><path d="M46 28Q40 8 56 14Q52 18 58 28Z" fill="#5575c9"/><circle cx="50" cy="55" r="27" fill="#a9c0f5"/><ellipse cx="50" cy="70" rx="16" ry="11" fill="#fff"/><path d="M42 59H58L50 70Z" fill="#f2a52b"/><path d="M42 80v10M58 80v10" stroke="#f2a52b" stroke-width="5"/>',
	"Toxo": '<path d="M12 88Q10 70 30 66Q24 26 52 28Q80 28 74 66Q96 72 90 88Z" fill="#9b4fc0"/><circle cx="34" cy="78" r="5" fill="#c988e8"/><circle cx="68" cy="80" r="7" fill="#c988e8"/><circle cx="82" cy="28" r="8" fill="#7ee05a"/><circle cx="68" cy="14" r="4" fill="#7ee05a"/><path d="M40 66Q50 76 62 66" stroke="#3d1452" stroke-width="3" fill="none"/>',
	"Farolín": '<path d="M50 4V18" stroke="#555" stroke-width="4"/><rect x="34" y="16" width="32" height="10" rx="3" fill="#3b2d55"/><path d="M26 30Q14 55 26 76Q34 98 44 80Q50 96 60 80Q72 96 76 74Q88 52 74 30Q50 20 26 30Z" fill="#8f7ad6" opacity="0.95"/><ellipse cx="50" cy="52" rx="23" ry="20" fill="#f1e9ff"/><circle cx="50" cy="70" r="5" fill="#3b2d55"/>',
	"Pelusa": '<ellipse cx="34" cy="24" rx="9" ry="22" fill="#d9c3a5"/><ellipse cx="66" cy="24" rx="9" ry="22" fill="#d9c3a5"/><ellipse cx="34" cy="26" rx="4" ry="14" fill="#f4a9a8"/><ellipse cx="66" cy="26" rx="4" ry="14" fill="#f4a9a8"/><circle cx="50" cy="62" r="29" fill="#ead9bd"/><circle cx="24" cy="66" r="10" fill="#ead9bd"/><circle cx="76" cy="66" r="10" fill="#ead9bd"/><circle cx="50" cy="63" r="3" fill="#c0645f"/><path d="M43 70Q50 76 57 70" stroke="#6b4a3a" stroke-width="2.5" fill="none"/><ellipse cx="38" cy="90" rx="9" ry="5" fill="#d9c3a5"/><ellipse cx="62" cy="90" rx="9" ry="5" fill="#d9c3a5"/>',
	# Pollito de fuego con cresta de llamas
	"Brasito": '<path d="M30 40Q22 15 40 24Q42 2 54 20Q68 6 64 28Q82 20 70 42Z" fill="#ff5a1f"/><path d="M40 36Q42 16 52 28Q62 18 62 38Z" fill="#ffd23f"/><circle cx="50" cy="60" r="28" fill="#ff8c2b"/><ellipse cx="50" cy="74" rx="17" ry="13" fill="#ffd27a"/><path d="M44 59L56 59L50 68Z" fill="#c0391b"/><path d="M40 86v9M60 86v9" stroke="#c0391b" stroke-width="5"/>',
	# Gota viviente
	"Gotin": '<path d="M50 8C62 32 82 46 82 66A32 28 0 0 1 18 66C18 46 38 32 50 8Z" fill="#3fa9f5"/><path d="M34 50Q26 62 30 72" stroke="#c8ecff" stroke-width="6" fill="none" stroke-linecap="round"/><path d="M42 68Q50 76 58 68" stroke="#0b4f8a" stroke-width="3" fill="none"/><circle cx="88" cy="40" r="5" fill="#8fd3ff"/><circle cx="12" cy="32" r="4" fill="#8fd3ff"/>',
	# Semilla con brotes
	"Brotón": '<path d="M50 34Q48 20 50 16" stroke="#2f7d32" stroke-width="5" fill="none"/><path d="M50 20Q28 2 18 18Q32 34 50 20ZM50 20Q72 2 82 18Q68 34 50 20Z" fill="#59c14f"/><ellipse cx="50" cy="60" rx="28" ry="30" fill="#b9854a"/><path d="M24 70Q50 96 76 70Q78 92 50 92Q22 92 24 70Z" fill="#4c9a3a"/><path d="M43 67Q50 72 57 67" stroke="#4a2d12" stroke-width="3" fill="none"/>',
}

const COLORES = {"fuego": "#ff6a1f", "agua": "#2f86e0", "planta": "#4caf50", "eléctrico": "#ffd21f", "roca": "#8d7b68",
	"hielo": "#8fe3f5", "volador": "#a9bdf5", "veneno": "#9b4fc0", "fantasma": "#6b56b0", "normal": "#d9c3a5"}
const Datos = preload("res://datos.gd")

# Las evoluciones parten del dibujo base y le añaden rasgos de sus tipos
static func dibujo(nombre: String) -> String:
	if DIBUJOS.has(nombre):
		return DIBUJOS[nombre] + OJOS
	for e in Datos.EVOLUCIONES:
		var ev = Datos.EVOLUCIONES[e]
		var fase = ev.find(nombre) + 1
		if fase != 1 and fase != 2:
			continue
		var c1 = COLORES[Datos.ESPECIES[e].tipo]
		var c2 = COLORES[ev[2]]
		var cejas = '<path d="M32 43L46 47M68 43L54 47" stroke="#222" stroke-width="3"/>'
		var cuerpo = '<g transform="translate(10 12) scale(0.8)">' + DIBUJOS[e] + OJOS + cejas + '</g>'
		var cuernos = '<path d="M28 42L6 8L44 28ZM72 42L94 8L56 28Z" fill="%s" stroke="#222" stroke-width="2"/>' % c1
		if fase == 1:
			return cuernos + cuerpo
		var alas = '<path d="M34 50L2 20L10 46L1 52L14 64L6 76L36 74ZM66 50L98 20L90 46L99 52L86 64L94 76L64 74Z" fill="%s" stroke="#222" stroke-width="2"/>' % c2
		var corona = '<path d="M34 24L32 2L43 13L50 1L57 13L68 2L66 24Z" fill="%s" stroke="#222" stroke-width="2"/>' % c2
		var gema = '<path d="M50 76L58 84L50 94L42 84Z" fill="%s" stroke="#fff" stroke-width="2"/>' % c2
		return alas + cuernos + cuerpo + corona + gema
	return ""

static func textura(especie: String) -> Texture2D:
	var img = Image.new()
	img.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100" viewBox="0 0 100 100">' + dibujo(especie) + '</svg>', 0.48)
	return ImageTexture.create_from_image(img)

# --- Personajes del mapa (lienzo 100x100) ---
static func persona(dir: String, paso: int, gorra: String, ropa: String) -> Texture2D:
	var k = '#2a2233'
	var piel = '#f6cba4'
	var pelo = '#5a3525'
	var a = 6 if paso == 1 else 0
	var b = 6 if paso == 2 else 0
	var s = '<ellipse cx="50" cy="94" rx="24" ry="5" fill="#000" opacity="0.25"/>'
	s += '<g stroke="%s" stroke-width="2.5">' % k
	s += '<rect x="36" y="%d" width="12" height="16" rx="4" fill="#34456b"/><rect x="52" y="%d" width="12" height="16" rx="4" fill="#34456b"/>' % [76 - a, 76 - b]
	s += '<rect x="30" y="54" width="40" height="28" rx="11" fill="%s"/>' % ropa
	s += '<circle cx="28" cy="%d" r="6" fill="%s"/><circle cx="72" cy="%d" r="6" fill="%s"/>' % [68 + a, piel, 68 + b, piel]
	s += '<circle cx="50" cy="37" r="24" fill="%s"/>' % (pelo if dir == "arriba" else piel)
	if dir == "abajo":
		s += '<path d="M27 36Q30 48 34 44L33 32ZM73 36Q70 48 66 44L67 32Z" fill="%s"/>' % pelo
		s += '</g><ellipse cx="41" cy="42" rx="3" ry="5" fill="#2a2233"/><ellipse cx="59" cy="42" rx="3" ry="5" fill="#2a2233"/><circle cx="35" cy="50" r="3" fill="#f08a80"/><circle cx="65" cy="50" r="3" fill="#f08a80"/><path d="M46 52Q50 55 54 52" stroke="#2a2233" stroke-width="2" fill="none"/><path d="M50 62V80" stroke="#fff" stroke-width="3"/><g stroke="#2a2233" stroke-width="2.5">'
	elif dir == "lado":
		s += '<path d="M28 34Q22 58 42 52L40 30Z" fill="%s"/></g><ellipse cx="62" cy="42" rx="3" ry="5" fill="#2a2233"/><circle cx="66" cy="50" r="3" fill="#f08a80"/><g stroke="#2a2233" stroke-width="2.5"><rect x="24" y="56" width="17" height="22" rx="7" fill="#e0a82e"/>' % pelo
	else:
		s += '<rect x="36" y="57" width="28" height="23" rx="8" fill="#e0a82e"/>'
	s += '<path d="M25 34Q26 8 50 9Q74 8 75 34Q50 25 25 34Z" fill="%s"/>' % gorra
	if dir == "abajo":
		s += '<path d="M28 32Q50 22 72 32Q50 38 28 32Z" fill="#fff"/>'
	elif dir == "lado":
		s += '<path d="M62 27Q88 28 86 36Q72 36 62 33Z" fill="#fff"/>'
	s += '</g>'
	var img = Image.new()
	img.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100" viewBox="0 0 100 100">' + s + '</svg>', 1.28)
	return ImageTexture.create_from_image(img)

# --- Versiones pixeladas ---
static func pixel(dibujo: String, lado: int) -> Texture2D:
	var img = Image.new()
	img.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100" viewBox="0 0 100 100">' + dibujo + '</svg>', lado / 100.0)
	return ImageTexture.create_from_image(img)

static func pixel_persona(dir: String, paso: int, gorra: String, ropa: String) -> Texture2D:
	var img = persona(dir, paso, gorra, ropa).get_image()
	img.resize(40, 40, Image.INTERPOLATE_BILINEAR)
	return ImageTexture.create_from_image(img)

# --- Iconos de objetos ---
const ICONOS = {
	"Cápsula": '<g transform="rotate(45 50 50)"><rect x="30" y="8" width="40" height="84" rx="20" fill="#f4f4f4" stroke="#333" stroke-width="5"/><path d="M30 50V28A20 20 0 0 1 70 28V50Z" fill="#e0483e" stroke="#333" stroke-width="5"/><path d="M40 30V42" stroke="#fff" stroke-width="6"/></g>',
	"Supercápsula": '<g transform="rotate(45 50 50)"><rect x="30" y="8" width="40" height="84" rx="20" fill="#f4f4f4" stroke="#333" stroke-width="5"/><path d="M30 50V28A20 20 0 0 1 70 28V50Z" fill="#3d6fe0" stroke="#333" stroke-width="5"/><path d="M40 30V42" stroke="#fff" stroke-width="6"/></g>',
	"Poción": '<rect x="30" y="38" width="40" height="54" rx="9" fill="#9b59d0"/><rect x="40" y="22" width="20" height="18" fill="#cfd6de"/><path d="M36 14H66V24H36Z" fill="#8792a0"/><rect x="36" y="54" width="28" height="20" rx="4" fill="#fff"/><path d="M50 57v14M43 64h14" stroke="#9b59d0" stroke-width="5"/>',
	"Superpoción": '<rect x="30" y="38" width="40" height="54" rx="9" fill="#e8862c"/><rect x="40" y="22" width="20" height="18" fill="#cfd6de"/><path d="M36 14H66V24H36Z" fill="#8792a0"/><rect x="36" y="54" width="28" height="20" rx="4" fill="#fff"/><path d="M50 57v14M43 64h14" stroke="#e8862c" stroke-width="5"/>',
	"Cura total": '<rect x="30" y="38" width="40" height="54" rx="9" fill="#2faa6a"/><rect x="40" y="22" width="20" height="18" fill="#cfd6de"/><path d="M36 14H66V24H36Z" fill="#8792a0"/><rect x="36" y="54" width="28" height="20" rx="4" fill="#fff"/><path d="M50 57v14M43 64h14" stroke="#2faa6a" stroke-width="5"/>',
	"Revivir": '<path d="M50 6L84 50L50 94L16 50Z" fill="#ffd83d" stroke="#b58a00" stroke-width="5"/><path d="M50 22L64 50L50 62Z" fill="#fff3ad"/>',
	"Baya limpia": '<circle cx="50" cy="60" r="32" fill="#5fc4e8"/><path d="M50 30Q52 6 78 10Q72 32 50 30Z" fill="#48a83f"/><circle cx="38" cy="50" r="8" fill="#fff" opacity="0.5"/>',
	"Baya curativa": '<circle cx="50" cy="60" r="32" fill="#e85a8a"/><path d="M50 30Q52 6 78 10Q72 32 50 30Z" fill="#48a83f"/><circle cx="38" cy="50" r="8" fill="#fff" opacity="0.5"/>',
	"Cinta fuerte": '<path d="M8 40Q50 24 92 40V60Q50 44 8 60Z" fill="#d63b3b"/><path d="M60 48L84 90L68 86L60 96L48 48Z" fill="#a92a2a"/>',
	"Lente arcana": '<circle cx="42" cy="42" r="28" fill="#b9e8ff" stroke="#6b4ab0" stroke-width="9"/><path d="M62 62L88 90" stroke="#6b4ab0" stroke-width="13"/>',
	"Botas ligeras": '<path d="M32 14H60V56L86 68V84H32Z" fill="#8a5a32"/><path d="M30 84H88V92H30Z" fill="#4a2f1a"/><path d="M6 30H24M4 48H24M10 66H24" stroke="#7fd0ff" stroke-width="6"/>',
	"Talismán vital": '<path d="M30 8L50 36L70 8" stroke="#8a6d3b" stroke-width="5" fill="none"/><circle cx="50" cy="62" r="28" fill="#3fbf7f" stroke="#d9a93a" stroke-width="7"/><path d="M50 48v28M36 62h28" stroke="#fff" stroke-width="8"/>',
	"Banda firme": '<circle cx="50" cy="50" r="36" fill="none" stroke="#e8e2d0" stroke-width="18"/><circle cx="50" cy="50" r="36" fill="none" stroke="#c0392b" stroke-width="5"/>',
	"Ninguno": '<circle cx="50" cy="50" r="34" fill="none" stroke="#888" stroke-width="9"/><path d="M26 74L74 26" stroke="#888" stroke-width="9"/>',
}

# Devuelve el dibujo de una criatura o de un objeto
static func icono(nombre: String) -> Texture2D:
	return pixel(ICONOS[nombre], 48) if ICONOS.has(nombre) else textura(nombre)
