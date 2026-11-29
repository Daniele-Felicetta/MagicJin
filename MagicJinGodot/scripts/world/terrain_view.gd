class_name TerrainView
extends Node2D
# Disegno del terreno e del muro di fondo (shader) + occlusori di luce.

var data: LevelData
var occ_tex: ImageTexture
var back_rect: ColorRect
var terrain_rect: ColorRect
var occluders: Array = []
var cull_mode := OccluderPolygon2D.CULL_COUNTER_CLOCKWISE   # la roccia non fa ombra su se stessa
var secret_occ: Array = []      # un occlusore per muro incrinato (si toglie quando il muro salta)
var _skip := {}                 # indici delle tile dei muri incrinati: fuori dagli occlusori uniti

func _mat(path: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(path)
	m.set_shader_parameter("occ", occ_tex)
	m.set_shader_parameter("occ_lin", occ_tex)
	m.set_shader_parameter("grid", Vector2(data.w, data.h))
	m.set_shader_parameter("tile", float(Cfg.TILE))
	return m

func _rect(z: int, mat: ShaderMaterial) -> ColorRect:
	var r := ColorRect.new()
	r.position = Vector2.ZERO
	r.size = Vector2(Cfg.WORLD_W, Cfg.WORLD_H)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.material = mat
	r.z_index = z
	return r

func setup(d: LevelData) -> void:
	data = d
	for e in d.secret_walls:
		for x in range(int(e[0]), int(e[1]) + 1):
			for y in range(d.h - int(e[3]), d.h - int(e[2])):
				_skip[y * d.w + x] = true
	occ_tex = TerrainTex.build(d)
	back_rect = _rect(Cfg.Z_BACKWALL, _mat("res://shaders/backwall.gdshader"))
	back_rect.name = "BackWall"
	add_child(back_rect)
	terrain_rect = _rect(Cfg.Z_TERRAIN, _mat("res://shaders/terrain.gdshader"))
	terrain_rect.name = "Terrain"
	add_child(terrain_rect)
	_build_occluders()

func _solid(i: int) -> bool:
	return data.t[i] == LevelData.T_SOLID and not _skip.has(i)

# Rettangoli massimi di tile solide (per ridurre il numero di occlusori)
func _rects() -> Array:
	var w := data.w
	var h := data.h
	var used := PackedByteArray()
	used.resize(w * h)
	var out: Array = []
	for y in h:
		var x := 0
		while x < w:
			if _solid(y * w + x) and used[y * w + x] == 0:
				var x2 := x
				while x2 + 1 < w and _solid(y * w + x2 + 1) and used[y * w + x2 + 1] == 0:
					x2 += 1
				var y2 := y
				while y2 + 1 < h:
					var ok := true
					for xx in range(x, x2 + 1):
						if not _solid((y2 + 1) * w + xx) or used[(y2 + 1) * w + xx] != 0:
							ok = false
							break
					if not ok:
						break
					y2 += 1
				for yy in range(y, y2 + 1):
					for xx in range(x, x2 + 1):
						used[yy * w + xx] = 1
				out.append(Rect2i(x, y, x2 - x + 1, y2 - y + 1))
				x = x2 + 1
			else:
				x += 1
	return out

func _build_occluders() -> void:
	for r in _rects():
		var rr: Rect2i = r
		var T := float(Cfg.TILE)
		var x0 := rr.position.x * T
		var y0 := rr.position.y * T
		var x1 := (rr.position.x + rr.size.x) * T
		var y1 := (rr.position.y + rr.size.y) * T
		var op := OccluderPolygon2D.new()
		op.polygon = PackedVector2Array([Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)])
		op.cull_mode = cull_mode
		var occ := LightOccluder2D.new()
		occ.occluder = op
		add_child(occ)
		occluders.append(occ)
	for i in data.secret_walls.size():
		secret_occ.append(_secret_occluder(i))

func _secret_occluder(i: int) -> LightOccluder2D:
	var e: Array = data.secret_walls[i]
	var T := float(Cfg.TILE)
	var x0 := float(e[0]) * T
	var x1 := float(int(e[1]) + 1) * T
	var y0 := float(data.h - int(e[3])) * T
	var y1 := float(data.h - int(e[2])) * T
	var op := OccluderPolygon2D.new()
	op.polygon = PackedVector2Array([Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)])
	op.cull_mode = cull_mode
	var occ := LightOccluder2D.new()
	occ.occluder = op
	add_child(occ)
	return occ

# il muro incrinato i salta (open = true) o torna intero (nuova partita)
func set_secret_open(i: int, open: bool) -> void:
	data.set_secret(i, LevelData.T_AIR if open else LevelData.T_SOLID)
	TerrainTex.refresh(occ_tex, data)
	if open:
		if secret_occ[i] != null:
			secret_occ[i].queue_free()
			secret_occ[i] = null
	elif secret_occ[i] == null:
		secret_occ[i] = _secret_occluder(i)

func set_cull_mode(mode: int) -> void:
	cull_mode = mode
	for o in occluders:
		(o as LightOccluder2D).occluder.cull_mode = mode
	for o in secret_occ:
		if o != null:
			(o as LightOccluder2D).occluder.cull_mode = mode
