class_name LevelData
extends RefCounted
# Mappa a tile: solidi, piattaforme sottili, spuntoni, zone, nemici, oggetti, altari.
# Le altezze "hb" sono in tile dal fondo del mondo: la superficie sta a y = (LEVEL_H - hb) * TILE.

const T_AIR := 0
const T_SOLID := 1
const T_PLAT := 2      # piattaforma sottile: si sale dal basso, si scende con giù + salto
const T_SPIKE := 3

const M_EARTH := 0     # terra e pietra del cimitero
const M_BRICK := 1     # mattoni delle catacombe
const M_BONE := 2      # ossario
const M_ROYAL := 3     # sala del re (marmo nero)

var w := Cfg.LEVEL_W
var h := Cfg.LEVEL_H
var t := PackedByteArray()
var mat := PackedByteArray()
var inner := PackedByteArray()
var zones: Array = []          # [tile_x_inizio, nome, materiale, frase del cartiglio]
var spawns: Array = []         # [tipo, tx, hb, dormiente]
var pickups: Array = []        # [tipo, tx, hb]
var checkpoints: Array = []    # [tx, hb]
var relics: Array = []         # [tx, hb]  reliquie nascoste
var barrels: Array = []        # [tx, hb]  barili di polvere nera
var epitaphs: Array = []       # [tx, hb, testo]
var secret_walls: Array = []   # [tx_da, tx_a, hb_da, hb_a]  muri incrinati che saltano con un barile (tile solide finche' non esplodono)
var portal_tx := 211
var boss_tx := 197
var ceilings: Array = []       # [x0, x1, hb] per le luci/atmosfera
var vents: Array = []          # [tx, hb, fase]  getti di fiamma dal pavimento
var pendulums: Array = []      # [tx, hb_soffitto, lunghezza, fase]  lame oscillanti appese al soffitto
var falling: Array = []        # [tx, hb_soffitto]  punte che cadono quando la strega passa sotto
# --- comuni alla discesa (rogue-lite) ---
var rogue := false             # livello generato per la discesa
var theme := 0                 # piano della discesa (0..3): luci, nebbia, decorazioni
var gates: Array = []          # Rect2i (tile) dei passaggi con cancellata
var start_px := Vector2.ZERO
var portal_pos := Vector2.ZERO
var portal_open := false       # il portale d'uscita e' gia' aperto (livelli della discesa)
var rooms: Array = []          # stanze del dungeon (vedi DungeonLayout)
var cols := 0                  # griglia del dungeon
var rows := 0
var origin := Vector2i.ZERO    # tile in alto a sinistra della stanza (0, 0)
var objects: Array = []        # [tipo, posizione px, parametri]: forzieri, mercante, grimorio, fontana...
var arena := {}                # livello del boss: tipo, soglia, punto di comparsa, limiti, cancellate
var crow_spots: Array = []     # Vector2: corvi appollaiati
var bat_roosts: Array = []     # {x0, x1 (tile), ceil, floor (px), n, avoid}: pipistrelli sotto i soffitti

func _init(p_w: int = 0, p_h: int = 0) -> void:
	if p_w > 0:                  # mappa vuota per la discesa: la scava il generatore
		w = p_w
		h = p_h
		rogue = true
		t.resize(w * h)
		mat.resize(w * h)
		inner.resize(w * h)
		return
	t.resize(w * h)
	mat.resize(w * h)
	inner.resize(w * h)
	zones = [
		[0, "Il Cimitero Maledetto", M_EARTH, "Le lapidi sussurrano il tuo nome."],
		[64, "Le Catacombe", M_BRICK, "Ogni passo rimbomba tra le ossa."],
		[128, "L'Ossario", M_BONE, "Mille teschi, e nessuno ricorda il proprio nome."],
		[176, "La Sala del Re delle Ossa", M_ROYAL, "Qui il silenzio pesa come una corona."],
	]
	_build()

# ---------- accesso ----------
func idx(x: int, y: int) -> int:
	return y * w + x

func get_t(x: int, y: int) -> int:
	if x < 0 or x >= w:
		return T_SOLID
	if y < 0 or y >= h:
		return T_AIR
	return t[y * w + x]

func is_solid(x: int, y: int) -> bool:
	return get_t(x, y) == T_SOLID

func zone_index(px: float) -> int:
	var z := 0
	for i in zones.size():
		if px >= zones[i][0] * Cfg.TILE:
			z = i
	return z

func zone_mat(tx: int) -> int:
	var m: int = zones[0][2]
	for z in zones:
		if tx >= z[0]:
			m = z[2]
	return m

func row_of(hb: int) -> int:
	return h - hb

func surface_y(hb: int) -> float:
	return float((h - hb) * Cfg.TILE)

# Altezza (hb) della prima superficie calpestabile sotto l'eventuale soffitto; -1 se non c'è.
func surface_hb(tx: int) -> int:
	var y0 := 0
	while y0 < h and get_t(tx, y0) == T_SOLID:
		y0 += 1
	for y in range(y0, h):
		var v := get_t(tx, y)
		if v == T_SOLID or v == T_PLAT:
			return h - y
	return -1

# ---------- costruzione ----------
func _put(x: int, y: int, v: int) -> void:
	if x >= 0 and x < w and y >= 0 and y < h:
		t[y * w + x] = v

# apre (v = aria) o richiude (v = solido) un muro incrinato
func set_secret(i: int, v: int) -> void:
	var e: Array = secret_walls[i]
	for x in range(int(e[0]), int(e[1]) + 1):
		for y in range(h - int(e[3]), h - int(e[2])):
			_put(x, y, v)

func ground(x0: int, x1: int, hb: int) -> void:
	for x in range(x0, x1 + 1):
		for y in range(h - hb, h):
			_put(x, y, T_SOLID)

func ceil_fill(x0: int, x1: int, hb: int) -> void:
	for x in range(x0, x1 + 1):
		for y in range(0, h - hb):
			_put(x, y, T_SOLID)
	ceilings.append([x0, x1, hb])

func wall(x0: int, x1: int, hb_from: int, hb_to: int) -> void:
	for x in range(x0, x1 + 1):
		for y in range(h - hb_to, h - hb_from):
			_put(x, y, T_SOLID)

func plat(x0: int, x1: int, hb: int) -> void:
	for x in range(x0, x1 + 1):
		_put(x, h - hb, T_PLAT)

func spikes(x0: int, x1: int, hb: int) -> void:
	for x in range(x0, x1 + 1):
		_put(x, h - hb - 1, T_SPIKE)

# scava un vano d'aria (colonne x0..x1, dalle altezze hb_from a hb_to escluse)
func carve(x0: int, x1: int, hb_from: int, hb_to: int) -> void:
	for x in range(x0, x1 + 1):
		for y in range(h - hb_to, h - hb_from):
			_put(x, y, T_AIR)

func _build() -> void:
	# pareti laterali
	wall(0, 1, 0, h)
	wall(214, 215, 0, h)
	# --- A: il cimitero (0-63) ---
	ground(2, 29, 8)
	ground(30, 33, 6)
	spikes(30, 33, 6)
	ground(34, 63, 8)
	ground(12, 14, 9)
	ground(38, 40, 9)
	plat(22, 26, 11)
	plat(23, 25, 16)       # reliquia: sopra la piattaforma, serve il doppio salto
	ground(42, 42, 9)
	ground(43, 43, 10)
	ground(44, 47, 11)
	ground(48, 48, 10)
	ground(49, 49, 9)
	# --- B: le catacombe (64-127) ---
	ground(64, 75, 6)
	ground(79, 95, 6)
	ground(104, 127, 6)
	ground(84, 89, 9)
	plat(98, 99, 7)
	plat(101, 102, 8)
	spikes(110, 112, 6)
	ground(128, 129, 7)
	ceil_fill(64, 127, 16)
	# nicchia nel soffitto con scala di piattaforme (reliquia in alto)
	carve(108, 110, 16, 20)
	plat(108, 110, 17)
	plat(105, 106, 10)
	plat(107, 108, 14)
	# camera sigillata dentro il blocco: si apre con un barile di polvere nera
	carve(86, 87, 6, 8)
	secret_walls.append([84, 85, 6, 8])
	# --- C: l'ossario (128-175) ---
	ground(130, 139, 8)
	ground(150, 175, 8)
	plat(142, 143, 9)
	plat(146, 147, 10)
	plat(144, 145, 14)     # reliquia sopra la fossa: serve il doppio salto e un po' di coraggio
	ground(157, 157, 9)
	ground(158, 158, 10)
	ground(159, 162, 11)
	ground(163, 163, 10)
	ground(164, 164, 9)
	spikes(168, 170, 8)
	ceil_fill(128, 175, 19)
	# --- D: la sala del re (176-215) ---
	ground(176, 213, 8)
	wall(176, 179, 15, h)
	ceil_fill(180, 213, 22)
	plat(184, 188, 11)
	plat(203, 207, 11)
	plat(193, 198, 14)
	plat(190, 191, 19)     # reliquia in alto, sopra l'arena del re
	# interno / materiali
	for x in range(w):
		var m := zone_mat(x)
		for y in range(h):
			mat[y * w + x] = m
			inner[y * w + x] = 1 if x >= 64 else 0
	# passaggio dal cimitero alla cripta: i primi mattoni del mausoleo
	for x in range(58, 64):
		for y in range(h):
			mat[y * w + x] = M_BRICK
	arena = {"trigger": 184.0 * Cfg.TILE, "x0": 182.0 * Cfg.TILE, "x1": 211.0 * Cfg.TILE, "floor": surface_y(8)}
	gates = [Rect2i(177, h - 15, 2, 7)]
	start_px = Vector2(4 * Cfg.TILE + 32, surface_y(8))
	portal_pos = Vector2(portal_tx * Cfg.TILE + 32, surface_y(8))
	_populate()
	_fauna_spots()

# corvi appollaiati sulle lapidi del cimitero e pipistrelli sotto i soffitti
func _fauna_spots() -> void:
	for tx in [13, 16, 28, 37, 39, 53, 55]:
		crow_spots.append(Vector2(tx * Cfg.TILE + 32.0, surface_y(8) - 66.0))
	for c in ceilings:
		var count := 11 if int(c[0]) == 64 else (8 if int(c[0]) == 128 else 4)
		bat_roosts.append({"x0": int(c[0]), "x1": int(c[1]), "ceil": surface_y(int(c[2])),
			"floor": surface_y(6 if int(c[0]) == 64 else 8), "n": count, "avoid": [107, 111]})   # non sotto la nicchia della reliquia

# piano visivo di un punto (luci, nebbia, particelle): zona nel livello classico, interno/esterno nella discesa
func theme_at(px: float, py: float) -> int:
	if not rogue:
		return zone_index(px)
	if theme == 0:
		return 0 if outdoor_at(px, py) else 1
	return theme

func outdoor_at(px: float, py: float) -> bool:
	var tx := clampi(floori(px / Cfg.TILE), 0, w - 1)
	var ty := floori(py / Cfg.TILE)
	if ty < 0:
		return true
	if ty >= h:
		return false
	return inner[ty * w + tx] == 0

func _populate() -> void:
	# [tipo, tx, hb, dormiente]
	spawns = [
		["warrior", 17, 8, false], ["warrior", 36, 8, false], ["warrior", 28, 8, true],
		["archer", 55, 8, false], ["warrior", 52, 8, true], ["rifle", 46, 11, false],
		["warrior", 70, 6, false], ["archer", 86, 9, false], ["warrior", 92, 6, false], ["rifle", 94, 6, false],
		["warrior", 107, 6, true], ["warrior", 116, 6, false], ["rifle", 119, 6, true], ["archer", 121, 6, false],
		["shield", 134, 8, false], ["archer", 138, 8, false], ["rifle", 151, 8, false], ["warrior", 153, 8, false],
		["shield", 160, 11, false], ["rifle", 162, 11, false], ["archer", 166, 8, false], ["shield", 172, 8, false],
		# nuovi: spettri (il fuoco li attraversa) e il Custode del Mausoleo (mini-boss dopo il primo altare del cimitero)
		["ghost", 41, 8, false], ["ghost", 113, 6, false], ["ghost", 134, 8, false], ["ghost", 169, 8, false],
		["colossus", 61, 8, false],
	]
	# [tipo, tx, hb]  (hp = cuore pulsante, mana = anima)
	pickups = [
		["hp", 24, 11], ["mana", 25, 11], ["mana", 31, 9],
		["mana", 45, 11], ["hp", 56, 8], ["mana", 68, 6],
		["mana", 86, 9], ["mana", 99, 7], ["hp", 101, 8], ["mana", 116, 6],
		["hp", 124, 6], ["mana", 126, 6], ["mana", 142, 9], ["hp", 146, 10],
		["mana", 160, 11], ["hp", 172, 8],
		["mana", 186, 11], ["hp", 205, 11], ["mana", 195, 14],
	]
	checkpoints = [[13, 9], [56, 8], [125, 6], [173, 8]]
	# trappole: getti di fiamma sul pavimento (avviso, poi fuoco), lame sotto il soffitto delle catacombe, punte che cadono
	vents = [[68, 6, 0.0], [74, 6, 2.1], [81, 6, 1.0], [93, 6, 3.0], [118, 6, 0.5], [133, 8, 1.5], [152, 8, 0.0], [166, 8, 2.0]]
	pendulums = [[71, 16, 500.0, 0.0], [117, 16, 500.0, 1.3], [121, 16, 500.0, 2.0]]
	falling = [[82, 16], [91, 16], [107, 16], [123, 16], [134, 19], [155, 19], [163, 19]]
	# reliquie nascoste [tx, hb]: ognuna chiede qualcosa di diverso (doppio salto, barile, scalata, coraggio)
	relics = [[24, 16], [87, 6], [109, 17], [144, 14], [190, 19]]
	# barili di polvere nera [tx, hb]: esplodono se colpiti da una magia e fanno saltare i muri incrinati
	barrels = [[35, 8], [82, 6], [91, 6], [136, 8], [154, 8]]
	# epitaffi [tx, hb, testo]: la prima riga e' il titolo
	epitaphs = [
		[9, 8, "IL CUSTODE DEL CANCELLO\nNon svegliò nessuno.\nFu svegliato lui."],
		[19, 8, "ELEONORA VANE · 1642\nPregò per tutti i suoi figli.\nNon pregò mai per sé."],
		[26, 8, "AVVISO AI VIANDANTI\nChi salta senza guardare\nha già un posto riservato."],
		[47, 11, "COMPAGNIA DEI FUCILIERI\nMorirono in piedi.\nSono ancora di guardia."],
		[61, 8, "VERSO LE CATACOMBE\nNon tutti i morti sono scesi\nqui di loro volontà."],
		[72, 6, "ARCHIVIO DEI NOMI\nLe ossa ricordano\nciò che la carne dimentica."],
		[113, 6, "AVVERTIMENTO\nSotto le punte c'è chi sperava\ndi ritrovare la strada."],
		[132, 8, "L'OSSARIO\nOgni teschio qui aveva un nome.\nNessuno lo ricorda più."],
		[155, 8, "IL RE CONTAVA I SUDDITI\nOgni notte, uno per uno.\nOra ne manca uno: tu."],
		[175, 8, "PORTA DEL RE DELLE OSSA\nChi entra porta la propria corona.\nChi esce non la porta più."],
	]
