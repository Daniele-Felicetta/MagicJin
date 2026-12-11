class_name DungeonLayout
extends RefCounted
# La pianta di un livello: stanze su una griglia, percorso principale dall'ingresso all'uscita, rami laterali
# e stanze speciali nei vicoli ciechi. Ogni stanza e' un Dictionary:
#   cell (Vector2i), type, links {l,r,u,d: true}, main, depth, sealed, outdoor, tpl, mirror, reward, gates, seen, cleared

const DIRS := {"l": Vector2i(-1, 0), "r": Vector2i(1, 0), "u": Vector2i(0, -1), "d": Vector2i(0, 1)}
const OPP := {"l": "r", "r": "l", "u": "d", "d": "u"}

var cols := 4
var rows := 2
var outdoor := false           # la riga 0 e' all'aperto
var rooms := {}                # Vector2i -> stanza
var path: Array = []           # celle del percorso principale
var rng: RandomNumberGenerator

func _init(p_cols: int, p_rows: int, p_outdoor: bool, p_rng: RandomNumberGenerator) -> void:
	cols = p_cols
	rows = p_rows
	outdoor = p_outdoor
	rng = p_rng

func room(c: Vector2i) -> Dictionary:
	if not rooms.has(c):
		rooms[c] = {"cell": c, "type": "combat", "links": {}, "main": false, "depth": 0, "sealed": false,
			"outdoor": outdoor and c.y == 0, "tpl": -1, "mirror": false, "reward": Vector2.ZERO, "gates": [],
			"seen": false, "cleared": false}
	return rooms[c]

func link(a: Vector2i, dir: String) -> void:
	var b: Vector2i = a + DIRS[dir]
	room(a)["links"][dir] = true
	room(b)["links"][OPP[dir]] = true

func make(wanted: Array) -> void:
	_main_path()
	if outdoor:                                   # il cimitero all'aperto e' un unico prato
		for c in cols - 1:
			link(Vector2i(c, 0), "r")
	_branches()
	_depths()
	_specials(wanted)

func _main_path() -> void:
	var r := 0 if outdoor else rng.randi() % rows
	var c := Vector2i(0, r)
	path = [c]
	room(c)
	for x in cols:
		if rows > 1 and rng.randf() < (0.6 if x < cols - 1 else 0.45):
			var to := rng.randi() % rows
			while c.y != to:
				var dir := "d" if to > c.y else "u"
				link(c, dir)
				c += DIRS[dir]
				if not path.has(c):
					path.append(c)
		if x < cols - 1:
			link(c, "r")
			c += DIRS["r"]
			path.append(c)
	for p in path:
		rooms[p]["main"] = true

# stanze fuori percorso, attaccate a una vicina gia' presente
func _branches() -> void:
	for pass_i in 3:
		var empty: Array = []
		for y in rows:
			for x in cols:
				if not rooms.has(Vector2i(x, y)):
					empty.append(Vector2i(x, y))
		_shuffle(empty)
		for c in empty:
			var near: Array = []
			for dir in DIRS:
				if rooms.has(c + DIRS[dir]):
					near.append(dir)
			if near.is_empty() or rng.randf() > (0.8 if pass_i == 0 else 0.55):
				continue
			var d: String = near[rng.randi() % near.size()]
			room(c)
			link(c, d)

func _depths() -> void:
	var start: Vector2i = path[0]
	var seen := {start: 0}
	var q: Array = [start]
	while not q.is_empty():
		var c: Vector2i = q.pop_front()
		rooms[c]["depth"] = seen[c]
		for dir in rooms[c]["links"]:
			var n: Vector2i = c + DIRS[dir]
			if not seen.has(n):
				seen[n] = int(seen[c]) + 1
				q.append(n)

func _specials(wanted: Array) -> void:
	var start: Vector2i = path[0]
	var exit: Vector2i = path[path.size() - 1]
	rooms[start]["type"] = "start"
	rooms[exit]["type"] = "exit"
	var ends: Array = []
	var spare: Array = []
	var onpath: Array = []
	for c in rooms:
		if c == start or c == exit:
			continue
		var r: Dictionary = rooms[c]
		if (r["links"] as Dictionary).size() == 1:
			ends.append(c)
		elif not r["main"]:
			spare.append(c)
		else:
			onpath.append(c)
	_shuffle(ends)
	_shuffle(spare)
	_shuffle(onpath)
	for t in wanted:
		var pick: Variant = null
		if t == "challenge":                      # la sfida si sigilla: serve una stanza al chiuso
			pick = _take_indoor(ends)
			if pick == null:
				pick = _take_indoor(spare)
		elif not ends.is_empty():
			pick = ends.pop_back()
		elif t != "secret" and not spare.is_empty():
			pick = spare.pop_back()
		elif t != "secret" and not onpath.is_empty():
			pick = onpath.pop_back()
		if pick != null:
			rooms[pick]["type"] = t
	# alcune sale di combattimento al chiuso si sigillano finche' non sono ripulite
	for c in rooms:
		var r: Dictionary = rooms[c]
		if r["type"] == "combat" and not r["outdoor"] and int(r["depth"]) > 1 and rng.randf() < 0.26:
			r["sealed"] = true
		if r["type"] == "challenge":
			r["sealed"] = true

# toglie dalla lista l'ultima stanza al chiuso; null se non ce n'e'
func _take_indoor(list: Array) -> Variant:
	for i in range(list.size() - 1, -1, -1):
		var c: Vector2i = list[i]
		if not rooms[c]["outdoor"]:
			list.remove_at(i)
			return c
	return null

func _shuffle(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi() % (i + 1)
		var tmp: Variant = a[i]
		a[i] = a[j]
		a[j] = tmp
