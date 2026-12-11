class_name RogueDecor
extends RefCounted
# Scenografia delle stanze della discesa: lapidi e alberi nel cimitero, pilastri, nicchie e torce nelle catacombe,
# pareti di teschi nell'ossario, stendardi e bracieri nella sala del re. Le arene stanno in RogueDecorArena.

const T := 64.0
const BACK := Cfg.Z_BACKPROP
const MID := Cfg.Z_PROP

static func build(b: PropBuild) -> void:
	var d := b.d
	if d.rooms.is_empty():
		RogueDecorArena.build(b)
		return
	for room in d.rooms:
		var rng := RandomNumberGenerator.new()
		var cell: Vector2i = room["cell"]
		rng.seed = hash("%d:%d:%d:%d:%s" % [d.theme, cell.x, cell.y, d.w, room["type"]])
		var o := RoomCarver.room_origin(d, cell)
		var cols := floor_cols(d, o)
		if room["outdoor"]:
			_graveyard(b, o, rng, cols)
		elif d.theme <= 1:
			_crypt(b, o, rng, cols)
		elif d.theme == 2:
			_ossuary(b, o, rng, cols)
		else:
			_royal(b, o, rng, cols)
		_pits(b, o)
		_special(b, o, rng, cols, String(room["type"]))
	for s in d.crow_spots:                      # ogni corvo ha la sua lapide
		b.add("grave", s.x, s.y + 66.0, MID, {"v": int(s.x) % 3})

# ---------- geometria ----------
static func floor_cols(d: LevelData, o: Vector2i) -> Array:
	var out: Array = []
	for x in range(o.x + 2, o.x + 22):
		if d.get_t(x, o.y + 11) == LevelData.T_SOLID and LevelCheck.standing(d, x, o.y + 11):
			out.append(x)
	return out

static func floor_px(o: Vector2i) -> float:
	return (o.y + 11) * T

static func ceil_px(o: Vector2i) -> float:
	return (o.y + 1) * T

# una colonna libera a caso (e la toglie dalla lista, con le vicine)
static func take(rng: RandomNumberGenerator, cols: Array) -> int:
	if cols.is_empty():
		return -1
	var x: int = cols[rng.randi() % cols.size()]
	for k in range(-1, 2):
		cols.erase(x + k)
	return x

static func cx(x: int) -> float:
	return (x + 0.5) * T

# oggetto appoggiato al pavimento in una colonna libera
static func put(b: PropBuild, o: Vector2i, rng: RandomNumberGenerator, cols: Array, k: String, z: int, extra: Dictionary = {}) -> void:
	var x := take(rng, cols)
	if x >= 0:
		b.add(k, cx(x), floor_px(o), z, extra)

static func candles(b: PropBuild, x: float, y: float) -> void:
	var e := b.add("candles", x, y, MID)
	e["e"] = PropBuild.em(PropBuild.WARM, 0.8, 300.0, PropArt2.candle_list(e["s"]), 0.3, 0, false, -48.0)

static func brazier(b: PropBuild, x: float, y: float, fk: int, col: Color, en: float = 1.35) -> void:
	var fl := [Vector2(-13, -62), Vector2(1, -64), Vector2(14, -62)]
	b.add("brazier", x, y, MID, {"e": PropBuild.em(col, en, 720.0, fl, 1.15, fk, true, -92.0)})

static func torch(b: PropBuild, x: float, y: float, fk: int = 0, col: Color = PropBuild.FIRE, en: float = 1.3) -> void:
	b.add("torch", x, y, BACK, {"e": PropBuild.em(col, en, 660.0, [Vector2(0, -46)], 1.0, fk, true, -74.0)})

static func lantern(b: PropBuild, x: float, ceil_y: float, drop: float, fk: int, col: Color) -> void:
	b.add("chain", x, ceil_y, BACK, {"len": drop, "orn": false})
	b.add("lantern", x, ceil_y + drop, MID, {"e": PropBuild.em(col, 1.05, 540.0, [Vector2(0, 58)], 0.5, fk, false, 40.0)})

static func crystal(b: PropBuild, x: float, y: float, col: Color) -> void:
	var e := b.add("crystal", x, y, MID, {"col": col.darkened(0.25)})
	e["e"] = PropBuild.em(col, 0.95, 400.0, [], 1.0, 0, false, -34.0)
	e["e"]["gl"] = 70.0

static func cobweb(b: PropBuild, o: Vector2i, rng: RandomNumberGenerator) -> void:
	var left := rng.randf() < 0.5
	var x := (o.x + 1) * T if left else (o.x + 23) * T
	b.add("cobweb", x, ceil_px(o), BACK, {"size": 110.0 + rng.randf() * 60.0, "flip": 1.0 if left else -1.0})

static func two_torches(b: PropBuild, o: Vector2i, rng: RandomNumberGenerator, fk: int = 0, col: Color = PropBuild.FIRE, en: float = 1.3) -> void:
	var y := floor_px(o) - 270.0
	torch(b, cx(o.x + 4 + rng.randi() % 3), y, fk, col, en)
	torch(b, cx(o.x + 17 + rng.randi() % 3), y, fk, col, en)

# ---------- i quattro stili ----------
static func _graveyard(b: PropBuild, o: Vector2i, rng: RandomNumberGenerator, cols: Array) -> void:
	for i in rng.randi_range(4, 7):
		put(b, o, rng, cols, "grave", MID, {"v": rng.randi() % 3})
	for i in rng.randi_range(1, 2):
		put(b, o, rng, cols, "tree", BACK, {"h": rng.randf_range(320.0, 420.0)})
	if rng.randf() < 0.7:
		put(b, o, rng, cols, "fence", BACK, {"n": rng.randi_range(3, 5)})
	var lx := take(rng, cols)
	if lx >= 0 and rng.randf() < 0.75:
		b.add("lamp", cx(lx), floor_px(o), MID, {"e": PropBuild.em(PropBuild.WARM, 1.25, 640.0, [Vector2(44, -178)], 0.55, 0, true, -198.0)})
	var kx := take(rng, cols)
	if kx >= 0 and rng.randf() < 0.5:
		candles(b, cx(kx), floor_px(o))
	if rng.randf() < 0.6:
		b.wisp(o.x + rng.randf_range(4.0, 19.0), floor_px(o) - rng.randf_range(90.0, 220.0))

static func _crypt(b: PropBuild, o: Vector2i, rng: RandomNumberGenerator, cols: Array) -> void:
	var h := floor_px(o) - ceil_px(o)
	for x in [o.x + 3, o.x + 20]:
		if cols.has(x):
			b.add("pillar", cx(x), floor_px(o), BACK, {"h": h, "w": 70.0})
			cols.erase(x)
	for i in 2:
		put(b, o, rng, cols, "niche", BACK, {"w": 96.0, "h": 170.0})
	two_torches(b, o, rng)
	if rng.randf() < 0.5:
		lantern(b, cx(o.x + rng.randi_range(8, 15)), ceil_px(o), rng.randf_range(200.0, 300.0), 1, PropBuild.GREEN)
	for i in rng.randi_range(1, 3):
		put(b, o, rng, cols, "bones", MID)
	if rng.randf() < 0.45:
		put(b, o, rng, cols, "coffin", MID, {"w": 130.0, "h": 56.0, "tilt": rng.randf_range(-0.07, 0.07)})
	if rng.randf() < 0.45:
		put(b, o, rng, cols, "urn", MID)
	if rng.randf() < 0.35:
		b.add("banner", cx(o.x + rng.randi_range(6, 17)), ceil_px(o), BACK, {"h": rng.randf_range(240.0, 320.0)})
	cobweb(b, o, rng)
	var kx := take(rng, cols)
	if kx >= 0 and rng.randf() < 0.45:
		candles(b, cx(kx), floor_px(o))
	var qx := take(rng, cols)
	if qx >= 0 and rng.randf() < 0.25:
		crystal(b, cx(qx), floor_px(o), PropBuild.VIOLET)

static func _ossuary(b: PropBuild, o: Vector2i, rng: RandomNumberGenerator, cols: Array) -> void:
	if rng.randf() < 0.45:
		var w := rng.randi_range(5, 7) * T
		b.add("skullwall", (o.x + rng.randi_range(8, 16)) * T, floor_px(o), BACK, {"w": w, "h": rng.randf_range(320.0, 420.0)})
	for i in rng.randi_range(1, 2):
		var x := o.x + (3 if i == 0 else 20)
		if cols.has(x):
			b.add("ribs", cx(x), floor_px(o), BACK, {"w": rng.randf_range(280.0, 340.0), "h": rng.randf_range(480.0, 560.0)})
			cols.erase(x)
	two_torches(b, o, rng, 0, Color(0.95, 0.78, 0.5))
	if rng.randf() < 0.45:
		lantern(b, cx(o.x + rng.randi_range(8, 15)), ceil_px(o), rng.randf_range(200.0, 300.0), 1, PropBuild.GREEN)
	for i in rng.randi_range(2, 4):
		put(b, o, rng, cols, "bones", MID)
	if rng.randf() < 0.4:
		put(b, o, rng, cols, "urn", MID)
	var qx := take(rng, cols)
	if qx >= 0 and rng.randf() < 0.35:
		crystal(b, cx(qx), floor_px(o), PropBuild.GREEN)
	cobweb(b, o, rng)
	var kx := take(rng, cols)
	if kx >= 0 and rng.randf() < 0.35:
		candles(b, cx(kx), floor_px(o))

static func _royal(b: PropBuild, o: Vector2i, rng: RandomNumberGenerator, cols: Array) -> void:
	var h := floor_px(o) - ceil_px(o)
	for x in [o.x + 4, o.x + 19]:
		if cols.has(x):
			b.add("pillar", cx(x), floor_px(o), BACK, {"h": h, "w": 90.0})
			cols.erase(x)
	for i in 2:
		b.add("banner", cx(o.x + 8 + i * 7), ceil_px(o), BACK, {"h": rng.randf_range(300.0, 380.0)})
	var green := rng.randf() < 0.5
	for i in 2:
		var x := take(rng, cols)
		if x >= 0:
			brazier(b, cx(x), floor_px(o), 1 if green else 2, PropBuild.GREEN if green else PropBuild.VIOLET, 1.75)     # sale grandi: fuochi più forti
		green = not green
	if rng.randf() < 0.35:
		var fl: Array = []
		for k in 5:
			fl.append(Vector2(-90.0 + k * 45.0, 222.0))
		b.add("chandelier", (o.x + 12) * T, ceil_px(o), BACK, {"r": 90.0, "e": PropBuild.em(PropBuild.VIOLET, 1.2, 860.0, fl, 0.5, 2, true, 214.0)})
	two_torches(b, o, rng, 1, PropBuild.GREEN, 1.7)
	for i in rng.randi_range(1, 2):
		put(b, o, rng, cols, "bones", MID)
	if rng.randf() < 0.25:
		put(b, o, rng, cols, "coffin", MID, {"w": 140.0, "h": 60.0, "tilt": rng.randf_range(-0.05, 0.05)})
	cobweb(b, o, rng)

# fosse con le punte: un bagliore dal fondo
static func _pits(b: PropBuild, o: Vector2i) -> void:
	var d := b.d
	var cols := [Color(0.9, 0.25, 0.3), PropBuild.VIOLET, Color(0.4, 1.0, 0.7), PropBuild.VIOLET]
	var x := o.x + 1
	while x <= o.x + 22:
		if d.get_t(x, o.y + 11) != LevelData.T_AIR or d.get_t(x, o.y + 12) != LevelData.T_SPIKE:
			x += 1
			continue
		var x2 := x
		while x2 < o.x + 22 and d.get_t(x2 + 1, o.y + 12) == LevelData.T_SPIKE and d.get_t(x2 + 1, o.y + 11) == LevelData.T_AIR:
			x2 += 1
		b.pit((x + x2) * 0.5, (o.y + 12.7) * T, (x2 - x + 1) * T, cols[d.theme], d.theme > 0)
		x = x2 + 1

# ritocchi delle sale speciali
static func _special(b: PropBuild, o: Vector2i, rng: RandomNumberGenerator, cols: Array, type: String) -> void:
	var fy := floor_px(o)
	match type:
		"start":
			candles(b, cx(o.x + 3), fy)
		"exit":
			brazier(b, cx(o.x + 8), fy, 2, PropBuild.VIOLET)
			brazier(b, cx(o.x + 15), fy, 2, PropBuild.VIOLET)
		"shop":
			lantern(b, cx(o.x + 7), ceil_px(o), 250.0, 0, PropBuild.WARM)
			lantern(b, cx(o.x + 17), ceil_px(o), 250.0, 0, PropBuild.WARM)
			candles(b, cx(o.x + 2), fy)
			candles(b, cx(o.x + 21), fy)
		"grimoire":
			candles(b, cx(o.x + 6), fy)
			candles(b, cx(o.x + 16), fy)
		"treasure":
			brazier(b, cx(o.x + 3), fy, 0, PropBuild.FIRE)
			brazier(b, cx(o.x + 20), fy, 0, PropBuild.FIRE)
		"challenge":
			brazier(b, cx(o.x + 4), fy, 0, Color(1.0, 0.3, 0.25))
			brazier(b, cx(o.x + 19), fy, 0, Color(1.0, 0.3, 0.25))
		"fountain":
			crystal(b, cx(o.x + 6), fy, PropBuild.CYAN)
			crystal(b, cx(o.x + 17), fy, PropBuild.CYAN)
		"secret":
			var x := take(rng, cols)
			if x >= 0:
				b.add("urn", cx(x), fy, MID)
		"altar":
			candles(b, cx(o.x + 8), fy)
			candles(b, cx(o.x + 15), fy)
