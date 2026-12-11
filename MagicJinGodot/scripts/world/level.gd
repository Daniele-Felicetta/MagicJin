class_name Level
extends Node2D
# Il livello: dati a tile, collisioni (AABB contro tile) e interrogazioni per l'IA. I dati cambiano a ogni piano della discesa.

var data: LevelData
var closed_gates: Array = []    # Rect2i (tile) delle cancellate chiuse
var terrain_view: Node2D = null
var secret_open: Array = []     # per ogni muro incrinato: gia' saltato?
var secret_nodes: Array = []    # i disegni delle crepe (SecretWall), allineati ai muri
var world_w := 0.0
var world_h := 0.0
var void_y := 0.0               # sotto questa quota si e' caduti fuori dal mondo

const T := Cfg.TILE

func _init() -> void:
	_use(LevelData.new())

func _ready() -> void:
	_build_view()

# cambia piano: nuovi dati e nuovo disegno del terreno
func set_data(d: LevelData) -> void:
	_use(d)
	if terrain_view != null:
		terrain_view.queue_free()
		terrain_view = null
	if is_inside_tree():
		_build_view()

func _use(d: LevelData) -> void:
	data = d
	closed_gates.clear()
	secret_open.clear()
	secret_open.resize(d.secret_walls.size())
	secret_open.fill(false)
	secret_nodes.clear()
	world_w = float(d.w * T)
	world_h = float(d.h * T)
	void_y = world_h + 260.0

func _build_view() -> void:
	terrain_view = TerrainView.new()
	add_child(terrain_view)
	terrain_view.setup(data)

# ---------- interrogazioni ----------
func tile_at(tx: int, ty: int) -> int:
	return data.get_t(tx, ty)

func solid_at(tx: int, ty: int) -> bool:
	if data.get_t(tx, ty) == LevelData.T_SOLID:
		return true
	for r in closed_gates:
		if (r as Rect2i).has_point(Vector2i(tx, ty)):
			return true
	return false

func ground_at(tx: int, ty: int) -> bool:
	if solid_at(tx, ty):
		return true
	return data.get_t(tx, ty) == LevelData.T_PLAT

func solid_px(x: float, y: float) -> bool:
	return solid_at(floori(x / T), floori(y / T))

# true se tra i due punti c'è un blocco solido
func ray(x0: float, y0: float, x1: float, y1: float) -> bool:
	var dx := x1 - x0
	var dy := y1 - y0
	var n := ceili(sqrt(dx * dx + dy * dy) / 16.0)
	for i in range(1, n):
		if solid_px(x0 + dx * i / n, y0 + dy * i / n):
			return true
	return false

func spike_hit(b: Body) -> bool:
	var ty := floori((b.y - 1.0) / T)
	for tx in range(floori(b.left() / T), floori((b.right() - 1.0) / T) + 1):
		if data.get_t(tx, ty) == LevelData.T_SPIKE and b.y > ty * T + 22.0:
			return true
	return false

func tiles_below(b: Body) -> Array:
	var a: Array = []
	var ty := floori((b.y + 1.0) / T)
	for tx in range(floori(b.left() / T), floori((b.right() - 0.01) / T) + 1):
		a.append(data.get_t(tx, ty))
	return a

func on_thin_plat(b: Body) -> bool:
	var a := tiles_below(b)
	return a.has(LevelData.T_PLAT) and not a.has(LevelData.T_SOLID)

func edges_solid(b: Body) -> bool:
	var a := tiles_below(b)
	if a.is_empty():
		return false
	for v in a:
		if v != LevelData.T_SOLID:
			return false
	return true

# Pavimento sotto un punto (px): y della prima superficie calpestabile sotto (x, y), o -1
func floor_below(x: float, y: float, max_tiles: int = 30) -> float:
	var tx := floori(x / T)
	var ty := floori(y / T)
	for i in max_tiles:
		if ground_at(tx, ty + i):
			return float((ty + i) * T)
	return -1.0

# vero se il rettangolo in pixel non tocca tile solide
func rect_free(r: Rect2) -> bool:
	for ty in range(floori(r.position.y / T), floori((r.end.y - 0.01) / T) + 1):
		for tx in range(floori(r.position.x / T), floori((r.end.x - 0.01) / T) + 1):
			if solid_at(tx, ty):
				return false
	return true

# centro (px) di un muro incrinato
func secret_center(i: int) -> Vector2:
	var e: Array = data.secret_walls[i]
	return Vector2((float(e[0]) + float(e[1]) + 1.0) * 0.5 * T, (float(data.h) - (float(e[2]) + float(e[3])) * 0.5) * T)

# fa saltare i muri incrinati entro un raggio da pos (un'esplosione); i pavimenti incrinati (tipo 1) cedono solo allo Schianto
func open_secrets_near(pos: Vector2, radius: float, floors_too: bool = false) -> int:
	var n := 0
	for i in data.secret_walls.size():
		var e: Array = data.secret_walls[i]
		var floor_kind := e.size() > 4 and int(e[4]) == 1
		if secret_open[i] or (floor_kind and not floors_too) or secret_center(i).distance_to(pos) > radius:
			continue
		secret_open[i] = true
		(terrain_view as TerrainView).set_secret_open(i, true)
		if i < secret_nodes.size() and secret_nodes[i] != null:
			(secret_nodes[i] as SecretWall).crumble()
		n += 1
	return n

# nuova partita: i muri incrinati tornano interi
func reset_secrets() -> void:
	for i in data.secret_walls.size():
		if secret_open[i]:
			secret_open[i] = false
			(terrain_view as TerrainView).set_secret_open(i, false)

# ---------- movimento con collisioni (assi separati) ----------
func move_body(b: Body, dt: float) -> void:
	b.on_ground = false
	b.wall_dir = 0
	b.hit_head = false
	b.x += b.vx * dt
	if b.vx != 0.0:
		var y0 := floori((b.y - b.h) / T)
		var y1 := floori((b.y - 0.01) / T)
		var tx := floori((b.right() - 0.01) / T) if b.vx > 0.0 else floori(b.left() / T)
		for ty in range(y0, y1 + 1):
			if not solid_at(tx, ty):
				continue
			if b.vx > 0.0:
				b.x = tx * T - b.w * 0.5
				b.wall_dir = 1
			else:
				b.x = (tx + 1) * T + b.w * 0.5
				b.wall_dir = -1
			b.vx = 0.0
			break
	var prev_bottom := b.y
	b.y += b.vy * dt
	var x0 := floori(b.left() / T)
	var x1 := floori((b.right() - 0.01) / T)
	if b.vy >= 0.0:
		var ty := floori(b.y / T)
		for tx in range(x0, x1 + 1):
			var v := data.get_t(tx, ty)
			var land := solid_at(tx, ty)
			if not land and v == LevelData.T_PLAT and b.drop_t <= 0.0 and prev_bottom <= ty * T + 0.5:
				land = true
			if land:
				b.y = ty * T
				b.vy = 0.0
				b.on_ground = true
				break
	else:
		var ty := floori((b.y - b.h) / T)
		for tx in range(x0, x1 + 1):
			if solid_at(tx, ty):
				b.y = (ty + 1) * T + b.h
				b.vy = 0.0
				b.hit_head = true
				break
