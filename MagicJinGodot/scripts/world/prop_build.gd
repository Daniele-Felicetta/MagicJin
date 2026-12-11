class_name PropBuild
extends RefCounted
# Strumenti per piazzare gli elementi di scena in tile e descrivere le fonti di luce.
# Ogni voce di "out" è un Dictionary: k (tipo), x/y (px), z, s (seme) + parametri; "e" = emettitore di luce.

const T := 64.0
const BACK := Cfg.Z_BACKPROP
const MID := Cfg.Z_PROP
const FRONT := Cfg.Z_FRONTPROP

const FIRE := Color(1.0, 0.6, 0.28)
const WARM := Color(1.0, 0.72, 0.42)
const GREEN := Color(0.35, 1.0, 0.62)
const VIOLET := Color(0.7, 0.38, 1.0)
const CYAN := Color(0.45, 0.8, 1.0)

var d: LevelData
var out: Array = []
var n := 0

func _init(data: LevelData) -> void:
	d = data

# ---------- geometria ----------
func ceil_y(tx: int) -> float:
	var y := 0
	while y < d.h and d.get_t(tx, y) == LevelData.T_SOLID:
		y += 1
	return y * T

func floor_y(tx: int, row0: int = -1) -> float:
	var y := int(ceil_y(tx) / T) if row0 < 0 else row0
	while y < d.h:
		var v := d.get_t(tx, y)
		if v == LevelData.T_SOLID or v == LevelData.T_PLAT:
			return y * T
		y += 1
	return d.h * T

# ---------- inserimento ----------
func add(k: String, x: float, y: float, z: int, extra: Dictionary = {}) -> Dictionary:
	n += 1
	var e := {"k": k, "x": x, "y": y, "z": z, "s": 1000 + n * 37}
	e.merge(extra, true)
	out.append(e)
	return e

func ground(k: String, tx: float, z: int = MID, extra: Dictionary = {}, row0: int = -1) -> Dictionary:
	return add(k, (tx + 0.5) * T, floor_y(floori(tx), row0), z, extra)

func hang(k: String, tx: float, extra: Dictionary = {}, z: int = BACK) -> Dictionary:
	return add(k, (tx + 0.5) * T, ceil_y(floori(tx)), z, extra)

# emettitore: col luce, en energia, r raggio px, fl basi delle fiamme (locali), fs scala, fk tipo (0 fuoco 1 spettrale 2 viola)
static func em(col: Color, en: float, r: float, fl: Array = [], fs: float = 1.0, fk: int = 0, sh: bool = true, ly: float = -60.0) -> Dictionary:
	return {"col": col, "en": en, "r": r, "fl": fl, "fs": fs, "fk": fk, "sh": sh, "ly": ly}

# ---------- oggetti con luce ----------
func torch(tx: float, y: float, fk: int = 0, col: Color = FIRE, en: float = 1.35, r: float = 680.0) -> Dictionary:
	return add("torch", (tx + 0.5) * T, y, BACK, {"e": em(col, en, r, [Vector2(0, -46)], 1.0, fk, true, -74.0)})

func brazier(tx: float, fk: int = 0, col: Color = FIRE, en: float = 1.35, r: float = 720.0) -> Dictionary:
	var fl := [Vector2(-13, -62), Vector2(1, -64), Vector2(14, -62)]
	return ground("brazier", tx, MID, {"e": em(col, en, r, fl, 1.15, fk, true, -92.0)})

func candles(tx: float, row0: int = -1) -> Dictionary:
	var e := ground("candles", tx, MID, {}, row0)
	e["e"] = em(WARM, 0.8, 300.0, PropArt2.candle_list(e["s"]), 0.3, 0, false, -48.0)
	return e

func lamp(tx: float) -> Dictionary:
	return ground("lamp", tx, MID, {"e": em(WARM, 1.25, 640.0, [Vector2(44, -178)], 0.55, 0, true, -198.0)})

func lantern(tx: float, drop: float, fk: int = 1, col: Color = GREEN, r: float = 560.0) -> void:
	var cy := ceil_y(floori(tx))
	var x := (tx + 0.5) * T
	add("chain", x, cy, BACK, {"len": drop, "orn": false})
	add("lantern", x, cy + drop, MID, {"e": em(col, 1.1, r, [Vector2(0, 58)], 0.5, fk, false, 40.0)})

func crystal(tx: float, col: Color, row0: int = -1) -> Dictionary:
	var e := ground("crystal", tx, MID, {"col": col.darkened(0.25)}, row0)
	e["e"] = em(col, 0.95, 400.0, [], 1.0, 0, false, -34.0)
	e["e"]["gl"] = 70.0
	return e

func chandelier(tx: float, r: float, drop: float = 0.0) -> Dictionary:
	var fl: Array = []
	for k in 5:
		fl.append(Vector2(-r + k * r * 0.5, 222.0))
	return hang("chandelier", tx, {"r": r, "e": em(VIOLET, 1.2, 920.0, fl, 0.5, 2, true, 214.0)})

# fossa: bagliore dal fondo e anime che salgono (width = larghezza in px)
func pit(tx: float, y: float, width: float, col: Color = VIOLET, souls: bool = true) -> void:
	var e := add("pit", (tx + 0.5) * T, y, MID, {"e": em(col, 0.9, 540.0, [], 1.0, 0, false, 0.0)})
	e["e"]["gl"] = 240.0
	e["e"]["souls"] = souls
	e["e"]["w"] = width

func wisp(tx: float, y: float) -> void:
	add("wisp", (tx + 0.5) * T, y, MID)

# piattaforme sottili e spuntoni: derivati dalla mappa, raggruppati per riga
func auto() -> void:
	for y in d.h:
		var x := 0
		while x < d.w:
			var v := d.get_t(x, y)
			if v == LevelData.T_PLAT or v == LevelData.T_SPIKE:
				var x2 := x
				while x2 + 1 < d.w and d.get_t(x2 + 1, y) == v:
					x2 += 1
				if v == LevelData.T_PLAT:
					add("plat", x * T, y * T, MID, {"n": x2 - x + 1, "zone": d.theme_at(x * T, y * T - 32.0)})
				else:
					add("spikes", x * T, (y + 1) * T, 3, {"n": x2 - x + 1})
				x = x2 + 1
			else:
				x += 1

static func build(data: LevelData) -> Array:
	var b := PropBuild.new(data)
	b.auto()
	if data.rogue:
		RogueDecor.build(b)
	else:
		PropZones.zone_a(b)
		PropZones.zone_b(b)
		PropZones2.zone_c(b)
		PropZones2.zone_d(b)
	return b.out
