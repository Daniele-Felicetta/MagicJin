class_name BossArenas
extends RefCounted
# Le quattro arene dei boss: un ingresso, una cancellata che si chiude alle spalle e la sala del combattimento.
# Il primo boss combatte all'aperto, nel cimitero; gli altri tre sotto terra.

const T := Cfg.TILE
const LORE := {
	"digger": "IL BECCHINO\nScavò fosse per tutto il villaggio.\nL'ultima l'ha tenuta per te.",
	"lady": "LA DAMA PALLIDA\nAspettò il suo sposo per cent'anni.\nOra non vuole più aspettare.",
	"wyrm": "LA SERPE D'OSSA\nNacque dagli avanzi dell'ossario.\nHa ancora fame.",
	"king": "IL RE DELLE OSSA\nPorta una corona fatta di nomi.\nIl tuo manca ancora.",
}

static func make(run: Run) -> LevelData:
	var info := Floors.info(run.floor_i)
	var boss: String = info["boss"]
	var d: LevelData = _cemetery() if info["outdoor"] else _hall(boss)
	d.theme = run.floor_i
	d.zones = [[0, info["name"], info["mat"], info["boss_name"]]]
	d.portal_open = false
	var floor_row := int(d.arena["floor"]) / T
	if not info["outdoor"]:
		_materials(d, int(info["mat"]))
	d.start_px = _feet(4, floor_row)
	d.portal_pos = _feet(44, floor_row)
	d.epitaphs.append([2, d.h - floor_row, LORE[boss]])
	if run.floor_i > 0:                             # una fonte prima del combattimento
		d.objects.append(["fountain", _feet(7, floor_row), {}])
	return d

static func _fill(d: LevelData, x0: int, x1: int, y0: int, y1: int, v: int) -> void:
	for x in range(x0, x1 + 1):
		for y in range(y0, y1 + 1):
			d._put(x, y, v)

# piattaforma sottile alla riga data, con eventuale oggetto sopra
static func _plat(d: LevelData, x0: int, x1: int, row: int, item: String = "") -> void:
	_fill(d, x0, x1, row, row, LevelData.T_PLAT)
	if item != "":
		d.pickups.append([item, (x0 + x1) / 2, d.h - row])

static func _feet(x: int, row: int) -> Vector2:
	return Vector2(x * T + T * 0.5, float(row * T))

static func _arena(d: LevelData, boss: String, spawn_x: int, floor_row: int, ceil_row: int) -> void:
	d.arena = {"boss": boss, "trigger": 15.0 * T, "spawn": _feet(spawn_x, floor_row), "x0": 11.0 * T, "x1": 48.0 * T,
		"floor": float(floor_row * T), "ceil": float(ceil_row * T), "gates": [0]}

# il cimitero: cielo aperto, muri di cinta e il cancello
static func _cemetery() -> LevelData:
	var d := LevelData.new(50, 30)
	_fill(d, 0, 49, 25, 29, LevelData.T_SOLID)
	_fill(d, 0, 1, 0, 24, LevelData.T_SOLID)
	_fill(d, 48, 49, 0, 24, LevelData.T_SOLID)
	_fill(d, 9, 10, 0, 20, LevelData.T_SOLID)
	d.gates = [Rect2i(9, 21, 2, 4)]
	_plat(d, 18, 21, 22, "mana")
	_plat(d, 36, 39, 22, "mana")
	_plat(d, 27, 30, 19, "hp")
	_arena(d, "digger", 34, 25, 12)
	for y in d.h:
		for x in d.w:
			var i := y * d.w + x
			var wall := y < 25 and (x <= 1 or x >= 48 or (x >= 9 and x <= 10))
			d.mat[i] = LevelData.M_BRICK if wall else LevelData.M_EARTH
			d.inner[i] = 0 if y < 25 else 1
	for x in [13, 24, 33, 43]:
		d.crow_spots.append(Vector2(x * T + 32.0, 25.0 * T - 66.0))
	return d

# sale sotterranee: lady, wyrm, king
static func _hall(boss: String) -> LevelData:
	var d := LevelData.new(50, 22)
	d.t.fill(LevelData.T_SOLID)
	_fill(d, 2, 47, 4, 16, LevelData.T_AIR)
	_fill(d, 2, 8, 4, 10, LevelData.T_SOLID)        # ingresso basso
	_fill(d, 9, 10, 4, 12, LevelData.T_SOLID)       # arco della porta
	d.gates = [Rect2i(9, 13, 2, 4)]
	match boss:
		"lady":
			_plat(d, 14, 17, 14)
			_plat(d, 40, 43, 14)
			_plat(d, 21, 25, 11, "mana")
			_plat(d, 33, 37, 11, "mana")
			_plat(d, 27, 31, 14)
			_plat(d, 27, 31, 8, "hp")
			_arena(d, boss, 33, 17, 4)
			d.bat_roosts.append({"x0": 22, "x1": 46, "ceil": 4.0 * T, "floor": 17.0 * T, "n": 3})
		"wyrm":
			_plat(d, 16, 20, 14, "hp")
			_plat(d, 26, 30, 14)
			_plat(d, 38, 42, 14)
			_plat(d, 21, 25, 11, "mana")
			_plat(d, 33, 37, 11, "mana")
			_arena(d, boss, 36, 17, 4)
		_:
			_plat(d, 16, 20, 14, "mana")
			_plat(d, 39, 43, 14, "mana")
			_plat(d, 27, 32, 11, "hp")
			_arena(d, "king", 37, 17, 4)
	return d

static func _materials(d: LevelData, m: int) -> void:
	for i in d.w * d.h:
		d.mat[i] = m
		d.inner[i] = 1
