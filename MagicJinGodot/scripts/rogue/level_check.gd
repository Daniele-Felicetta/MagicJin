class_name LevelCheck
extends RefCounted
# Controlla che dall'ingresso si raggiungano uscita, altari, oggetti e stanze: ricerca sulle superfici calpestabili
# con camminata, cadute, discese dalle piattaforme e salti semplici (3 tile in alto, 4 in lungo). Serve anche al bot.
# Un nodo e' Vector2i(tx, s): la strega sta in piedi sulla tile (tx, s) e occupa le due tile sopra.

static var why := ""          # motivo dell'ultimo controllo fallito (per le prove)

static func standing(d: LevelData, x: int, s: int) -> bool:
	if x < 0 or x >= d.w or s < 2 or s >= d.h:
		return false
	var below := d.get_t(x, s)
	if below != LevelData.T_SOLID and below != LevelData.T_PLAT:
		return false
	var a := d.get_t(x, s - 1)
	if a == LevelData.T_SOLID or a == LevelData.T_SPIKE:
		return false
	return d.get_t(x, s - 2) != LevelData.T_SOLID

# nodo sotto un punto del mondo (piedi); Vector2i(-1, -1) se non c'e' un appoggio
static func node_at(d: LevelData, p: Vector2) -> Vector2i:
	var x := floori(p.x / Cfg.TILE)
	var s := floori((p.y + 2.0) / Cfg.TILE)
	for y in range(s, mini(d.h, s + 14)):
		if standing(d, x, y):
			return Vector2i(x, y)
	return Vector2i(-1, -1)

static func _fall(d: LevelData, x: int, y0: int, out: Array) -> void:
	for y in range(y0, d.h):
		var t := d.get_t(x, y)
		if t == LevelData.T_SPIKE:
			return
		if t == LevelData.T_SOLID or t == LevelData.T_PLAT:
			if standing(d, x, y):
				out.append(Vector2i(x, y))
			return

static func _free(d: LevelData, x: int, y0: int, y1: int) -> bool:
	for y in range(y0, y1):
		if d.get_t(x, y) == LevelData.T_SOLID:
			return false
	return true

static func _jump_ok(d: LevelData, x: int, s: int, nx: int, ns: int) -> bool:
	var dy := ns - s
	var apex := mini(s, ns) - (1 if dy > -3 else 0)
	if not _free(d, x, apex - 2, s) or not _free(d, nx, apex - 2, ns):
		return false
	for cx in range(mini(x, nx) + 1, maxi(x, nx)):
		if not _free(d, cx, apex - 2, apex):
			return false
	return true

static func neighbors(d: LevelData, n: Vector2i) -> Array:
	var out: Array = []
	var x := n.x
	var s := n.y
	for dx in [-1, 1]:
		if standing(d, x + dx, s):
			out.append(Vector2i(x + dx, s))
		elif d.get_t(x + dx, s - 1) != LevelData.T_SOLID and d.get_t(x + dx, s - 2) != LevelData.T_SOLID:
			_fall(d, x + dx, s, out)
	if d.get_t(x, s) == LevelData.T_PLAT:
		_fall(d, x, s + 1, out)
	for dx in range(-4, 5):
		for dy in range(-3, 7):
			if (dx == 0 and dy >= 0) or (dy <= -2 and absi(dx) > 3) or (dy == 0 and absi(dx) == 1):
				continue
			var nx := x + dx
			var ns := s + dy
			if standing(d, nx, ns) and _jump_ok(d, x, s, nx, ns):
				out.append(Vector2i(nx, ns))
	return out

# ricerca in ampiezza: nodo -> nodo precedente
static func flood(d: LevelData, start: Vector2i) -> Dictionary:
	var seen := {start: start}
	var q: Array = [start]
	var head := 0
	while head < q.size():
		var n: Vector2i = q[head]
		head += 1
		for m in neighbors(d, n):
			if not seen.has(m):
				seen[m] = n
				q.append(m)
	return seen

# percorso di nodi da un punto a un altro (vuoto se non c'e')
static func path(d: LevelData, from_p: Vector2, to_p: Vector2) -> Array:
	var a := node_at(d, from_p)
	var b := node_at(d, to_p)
	if a.x < 0 or b.x < 0:
		return []
	var seen := flood(d, a)
	if not seen.has(b):
		return []
	var out: Array = [b]
	while out[0] != a:
		out.push_front(seen[out[0]])
	return out

static func check(d: LevelData) -> bool:
	why = ""
	var start := node_at(d, d.start_px)
	if start.x < 0:
		why = "partenza senza appoggio"
		return false
	var seen := flood(d, start)
	if not seen.has(node_at(d, d.portal_pos)):
		why = "uscita irraggiungibile"
		return false
	for c in d.checkpoints:
		if not seen.has(Vector2i(int(c[0]), d.h - int(c[1]))):
			why = "altare irraggiungibile"
			return false
	for o in d.objects:
		if bool((o[2] as Dictionary).get("hidden", false)):
			continue
		var n := node_at(d, o[1])
		if not seen.has(n):
			why = "oggetto irraggiungibile: %s" % o[0]
			return false
	for room in d.rooms:
		var org := RoomCarver.room_origin(d, room["cell"])
		var found := false
		for x in range(org.x + 1, org.x + RoomCarver.CW - 1):
			for y in range(org.y + 3, org.y + RoomCarver.CH - 1):
				if seen.has(Vector2i(x, y)):
					found = true
					break
			if found:
				break
		if not found:
			why = "stanza irraggiungibile: %s %s" % [str(room["cell"]), room["type"]]
			return false
	return true
