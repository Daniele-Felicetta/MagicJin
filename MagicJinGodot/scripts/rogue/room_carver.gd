class_name RoomCarver
extends RefCounted
# Scava le stanze nella mappa piena: interno, porte, pozzi verticali, modello, scale di piattaforme.
# La stanza (c, r) occupa CW x CH tile a partire da (BX + c*CW, TOP + r*CH): riga 0 soffitto, colonne 0 e 23 pareti,
# interno nelle righe 1-10, pavimento nelle righe 11-13. Porte nelle righe 7-10, pozzi nelle colonne 10-13.

const CW := 24
const CH := 14
const BX := 2
const TOP_IN := 2
const TOP_OUT := 17          # all'aperto: tanto cielo sopra (il terreno sta alla stessa altezza del cimitero classico)
const BOT := 3

static func level_size(cols: int, rows: int, outdoor: bool) -> Vector2i:
	return Vector2i(BX * 2 + cols * CW, (TOP_OUT if outdoor else TOP_IN) + rows * CH + BOT)

static func room_origin(d: LevelData, c: Vector2i) -> Vector2i:
	return d.origin + Vector2i(c.x * CW, c.y * CH)

static func _air(d: LevelData, x0: int, x1: int, y0: int, y1: int) -> void:
	for x in range(x0, x1 + 1):
		for y in range(y0, y1 + 1):
			d._put(x, y, LevelData.T_AIR)

# interno, porte e pozzo verso il basso
static func base(d: LevelData, room: Dictionary) -> void:
	var o := room_origin(d, room["cell"])
	var links: Dictionary = room["links"]
	if room["outdoor"]:
		_air(d, o.x, o.x + CW - 1, 0, o.y + 10)
	else:
		_air(d, o.x + 1, o.x + CW - 2, o.y + 1, o.y + 10)
		if links.has("l"):
			_air(d, o.x, o.x, o.y + 7, o.y + 10)
		if links.has("r"):
			_air(d, o.x + CW - 1, o.x + CW - 1, o.y + 7, o.y + 10)
	if links.has("d"):
		_air(d, o.x + 10, o.x + 13, o.y + 11, o.y + 14)
		d.plat(o.x + 10, o.x + 13, d.h - (o.y + 11))

# applica il modello; restituisce i segnaposto [carattere, tx, ty]
static func template(d: LevelData, room: Dictionary, tpl: Array, mirror: bool) -> Array:
	var o := room_origin(d, room["cell"])
	var down: bool = (room["links"] as Dictionary).has("d")
	var marks: Array = []
	for tr in 10:
		var line: String = tpl[tr]
		for tc in 22:
			var ch: String = line[21 - tc] if mirror else line[tc]
			if ch == ".":
				continue
			var x := o.x + 1 + tc
			var y := o.y + 1 + tr
			var in_shaft := down and x >= o.x + 10 and x <= o.x + 13
			match ch:
				"#":
					d._put(x, y, LevelData.T_SOLID)
				"=":
					d._put(x, y, LevelData.T_PLAT)
				"^":
					if not in_shaft:
						d._put(x, y, LevelData.T_SPIKE)
				"v":
					if not in_shaft:
						d._put(x, y + 1, LevelData.T_AIR)
						d._put(x, y + 2, LevelData.T_SPIKE)
				"W":
					d._put(x, y, LevelData.T_SOLID)
					marks.append([ch, x, y])
				_:
					marks.append([ch, x, y])
	return marks

# scala di piattaforme sotto un pozzo (stanza con un passaggio verso l'alto)
static func ladder(d: LevelData, room: Dictionary) -> void:
	var o := room_origin(d, room["cell"])
	for step in [[8, 8, 11], [5, 12, 15], [2, 10, 13], [-1, 10, 13]]:
		var y: int = o.y + int(step[0])
		for x in range(o.x + int(step[1]), o.x + int(step[2]) + 1):
			if d.get_t(x, y) == LevelData.T_AIR:
				d._put(x, y, LevelData.T_PLAT)

# pareti incrinate: una striscia verticale per colonna (si aprono con un barile o con lo Schianto)
static func secrets(d: LevelData, marks: Array) -> void:
	var cols := {}
	for m in marks:
		if m[0] != "W":
			continue
		var x: int = m[1]
		var y: int = m[2]
		if not cols.has(x):
			cols[x] = [y, y]
		else:
			cols[x] = [mini(cols[x][0], y), maxi(cols[x][1], y)]
	for x in cols:
		var y0: int = cols[x][0]
		var y1: int = cols[x][1]
		d.secret_walls.append([x, x, d.h - y1 - 1, d.h - y0])

# materiali e interni dopo lo scavo
static func finish(d: LevelData, floor_mat: int, outdoor: bool) -> void:
	for y in d.h:
		var m := floor_mat
		var inside := 1
		if outdoor:
			if y <= d.origin.y + CH - 1:
				m = LevelData.M_EARTH
				inside = 0 if y < d.origin.y + 11 else 1
			else:
				m = LevelData.M_BRICK
		for x in d.w:
			var i := y * d.w + x
			d.mat[i] = m
			d.inner[i] = inside
