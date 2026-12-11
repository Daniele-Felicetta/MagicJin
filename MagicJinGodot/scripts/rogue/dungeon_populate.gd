class_name DungeonPopulate
extends RefCounted
# Dai segnaposto dei modelli a nemici, oggetti, altari, barili, epitaffi e fauna.

const AFFIXES := ["ardente", "corazzato", "frenetico", "spettrale"]
const QUIET := ["start", "altar", "grimoire", "shop", "fountain", "challenge"]
const OBJ := {"c": ["chest", ""], "s": ["stand", "relic"], "h": ["stand", "heart"], "r": ["stand", "arcano"],
	"q": ["grimoire", ""], "f": ["fountain", ""]}

# riga della prima superficie sotto la tile (x, y)
static func surface(d: LevelData, x: int, y: int) -> int:
	for yy in range(y + 1, d.h):
		var t := d.get_t(x, yy)
		if t == LevelData.T_SOLID or t == LevelData.T_PLAT:
			return yy
	return d.h - 1

static func feet(d: LevelData, x: int, y: int) -> Vector2:
	return Vector2(x * Cfg.TILE + 32.0, surface(d, x, y) * Cfg.TILE)

static func hb_at(d: LevelData, row: int) -> int:
	return d.h - row

static func fill(d: LevelData, layout: DungeonLayout, marks: Dictionary, info: Dictionary, curse: String, rng: RandomNumberGenerator) -> void:
	var lore: Array = []
	var colossi := [0]
	for c in layout.rooms:
		var room: Dictionary = layout.rooms[c]
		var foes: Array = []
		for m in marks[c]:
			var ch: String = m[0]
			var x: int = m[1]
			var y: int = m[2]
			var row := surface(d, x, y)
			match ch:
				"e", "a", "g":
					foes.append(m)
				"p":
					d.start_px = feet(d, x, y)
				"x":
					d.portal_pos = feet(d, x, y)
				"k":
					d.checkpoints.append([x, hb_at(d, row)])
				"o":
					d.pickups.append(["hp" if rng.randf() < 0.3 else "mana", x, hb_at(d, row)])
				"b":
					d.barrels.append([x, hb_at(d, row)])
				"w":
					room["reward"] = feet(d, x, y)
				"t":
					lore.append([x, hb_at(d, row)])
				_:
					if OBJ.has(ch):
						var o: Array = OBJ[ch]
						var hidden: bool = room["type"] == "secret" and ch == "c"      # dietro il muro incrinato
						d.objects.append([o[0], feet(d, x, y), {"what": o[1], "room": c, "hidden": hidden}])
		if not QUIET.has(room["type"]):
			_foes(d, room, foes, info, curse, rng, colossi)
		if room["sealed"]:
			_seal(d, room)
		_fauna(d, room, rng)
	DungeonExtras.traps(d, layout, info, rng)
	DungeonExtras.cracked_floors(d, layout, rng)
	DungeonExtras.lore(d, layout, lore, rng)

static func _foes(d: LevelData, room: Dictionary, marks: Array, info: Dictionary, curse: String, rng: RandomNumberGenerator, colossi: Array) -> void:
	var span: Array = info["per_room"]
	var n := rng.randi_range(int(span[0]), int(span[1]))
	if room["type"] == "exit":
		n = int(span[1])
	elif int(room["depth"]) <= 1:
		n = mini(n, 2)
	if room["type"] == "secret":
		n = 1
	if curse == "orda":
		n = ceili(n * 1.45)
	var pool: Array = marks.duplicate()
	for i in range(pool.size() - 1, 0, -1):
		var j := rng.randi() % (i + 1)
		var tmp: Variant = pool[i]
		pool[i] = pool[j]
		pool[j] = tmp
	var o := RoomCarver.room_origin(d, room["cell"])
	var guard := 0
	while pool.size() < n and guard < 40:            # posti in piu' sul pavimento
		guard += 1
		var x := o.x + rng.randi_range(4, 19)
		if LevelCheck.standing(d, x, o.y + 11):
			pool.append(["e", x, o.y + 10])
	var elite_p := float(info["elite"]) * (3.0 if curse == "campioni" else 1.0)
	for i in mini(n, pool.size()):
		var m: Array = pool[i]
		var x: int = m[1]
		var y: int = m[2]
		var kind := ""
		var row := surface(d, x, y)
		match m[0]:
			"g":
				kind = Floors.pick(info["air"], rng)
				row = y + 2
			"a":
				kind = Floors.pick(info["ranged"], rng)
			_:
				kind = Floors.pick(info["ground"], rng)
		if m[0] != "g" and not LevelCheck.standing(d, x, row):
			continue
		if kind == "colossus":
			if colossi[0] >= 1 or room["outdoor"]:
				kind = "shield"
			else:
				colossi[0] += 1
		var dormant := kind == "warrior" and rng.randf() < 0.22
		var affix := ""
		if kind != "colossus" and rng.randf() < elite_p:
			affix = AFFIXES[rng.randi() % AFFIXES.size()]
		d.spawns.append([kind, x, hb_at(d, row), dormant, affix])

# cancellate di una stanza sigillata (aperte finche' la strega non ci entra)
static func _seal(d: LevelData, room: Dictionary) -> void:
	var o := RoomCarver.room_origin(d, room["cell"])
	var links: Dictionary = room["links"]
	var rects: Array = []
	if links.has("l"):
		rects.append(Rect2i(o.x - 1, o.y + 7, 2, 4))
	if links.has("r"):
		rects.append(Rect2i(o.x + RoomCarver.CW - 1, o.y + 7, 2, 4))
	if links.has("u"):
		rects.append(Rect2i(o.x + 10, o.y - 3, 4, 1))
	if links.has("d"):
		rects.append(Rect2i(o.x + 10, o.y + 11, 4, 1))
	for r in rects:
		room["gates"].append(d.gates.size())
		d.gates.append(r)

# pipistrelli sotto qualche soffitto e corvi sulle lapidi del cimitero
static func _fauna(d: LevelData, room: Dictionary, rng: RandomNumberGenerator) -> void:
	var o := RoomCarver.room_origin(d, room["cell"])
	if room["outdoor"]:
		for i in 2:
			var x := o.x + rng.randi_range(3, 20)
			if LevelCheck.standing(d, x, o.y + 11):
				d.crow_spots.append(Vector2(x * Cfg.TILE + 32.0, (o.y + 11) * Cfg.TILE - 66.0))
	elif rng.randf() < 0.35:
		d.bat_roosts.append({"x0": o.x + 1, "x1": o.x + RoomCarver.CW - 2, "ceil": float((o.y + 1) * Cfg.TILE),
			"floor": float((o.y + 11) * Cfg.TILE), "n": rng.randi_range(2, 4)})
