class_name FxExtra
extends Node2D
# Effetti di contorno, tutti additivi: onde d'urto morbide, lingue di fuoco, scariche elettriche, onde sul terreno e
# macchie di luce. Vivono dentro Fx (Fx.I.x). Ogni elemento ha un tempo che scende da tmax a 0; il disegno si rifa solo
# finche' c'e' qualcosa da mostrare.

const CAP := 40

var rings: Array = []      # [pos, raggio, t, tmax, colore]
var tongues: Array = []    # [pos, angolo, altezza, larghezza, t, tmax, fase, tipo]
var arcs: Array = []       # [punti, t, tmax, colore, spessore]
var ripples: Array = []    # [pos, t, tmax, raggio]
var glows: Array = []      # [pos, raggio, t, tmax, colore, schiacciamento]
var clock := 0.0
var had := false

func _ready() -> void:
	material = U.add_mat()
	z_index = Cfg.Z_PROJ + 3

func _push(arr: Array, item: Array) -> void:
	if arr.size() >= CAP:
		arr.remove_at(0)
	arr.append(item)

# onda d'urto: un anello morbido che si allarga in fretta e poi rallenta, fino a "radius"
func ring(pos: Vector2, radius: float, life: float, col: Color) -> void:
	_push(rings, [pos, radius, life, life, col])

# n lingue di fuoco a ventaglio verso l'alto (spread = apertura totale in radianti); tipo 0 fuoco, 1 spettrale, 2 viola, 3 esplosione
func tongue_burst(pos: Vector2, n: int, h: float, w: float, life: float, kind: int = 0, spread: float = 1.9) -> void:
	for i in n:
		var u := 0.5 if n == 1 else float(i) / float(n - 1)
		var ang := (u - 0.5) * spread + randf_range(-0.12, 0.12)
		var hh := h * (1.0 - 0.45 * absf(u - 0.5) * 2.0) * randf_range(0.8, 1.1)
		_push(tongues, [pos, ang, hh, w * randf_range(0.8, 1.15), life, life, randf() * 6.0, kind])

# scariche: n archi spezzati che partono da pos in direzioni a caso e si spengono in "life" secondi
func crackle(pos: Vector2, n: int, length: float, life: float, col: Color, width: float = 2.0) -> void:
	for i in n:
		var d := Vector2.from_angle(randf() * TAU)
		var pts := PackedVector2Array([pos])
		var step := length * randf_range(0.7, 1.15) / 5.0
		var cur := pos
		for k in 5:
			d = d.rotated(randf_range(-0.7, 0.7))
			cur += d * step
			pts.append(cur)
		_push(arcs, [pts, life, life, col, width])

# cerchio d'acqua sul terreno (schiacciato): le gocce di pioggia che cadono
func ripple(pos: Vector2, radius: float = 22.0, life: float = 0.5) -> void:
	_push(ripples, [pos, life, life, radius])

# macchia di luce che svanisce (squash < 1 la schiaccia in un'ellisse: bruciatura sul terreno)
func glow(pos: Vector2, radius: float, life: float, col: Color, squash: float = 1.0) -> void:
	_push(glows, [pos, radius, life, life, col, squash])

func tick(dt: float) -> void:
	clock += dt
	_age(rings, 2, dt)
	_age(tongues, 4, dt)
	_age(arcs, 1, dt)
	_age(ripples, 1, dt)
	_age(glows, 2, dt)
	var any := not (rings.is_empty() and tongues.is_empty() and arcs.is_empty() and ripples.is_empty() and glows.is_empty())
	if any or had:
		Redraw.req_always(self)
	had = any

func _age(arr: Array, idx: int, dt: float) -> void:
	var i := arr.size() - 1
	while i >= 0:
		arr[i][idx] -= dt
		if arr[i][idx] <= 0.0:
			arr.remove_at(i)
		i -= 1

func _draw() -> void:
	var rt := U.ring_tex()
	for g in glows:
		var f: float = g[2] / g[3]
		var c: Color = g[4]
		var r: float = g[1]
		draw_set_transform(g[0], 0.0, Vector2(1.0, g[5]))
		draw_texture_rect(U.glow_tex(), Rect2(-r, -r, r * 2.0, r * 2.0), false, Color(c.r, c.g, c.b, c.a * f))
	for rp in ripples:
		var f: float = rp[1] / rp[2]
		var big: float = float(rp[3]) * (0.3 + 0.7 * (1.0 - f)) / 0.93
		draw_set_transform(rp[0], 0.0, Vector2(1.0, 0.32))
		draw_texture_rect(rt, Rect2(-big, -big, big * 2.0, big * 2.0), false, Color(0.75, 0.9, 1.3, 0.8 * f))
		var sm := big * 0.6                                                                         # secondo cerchio, interno
		draw_texture_rect(rt, Rect2(-sm, -sm, sm * 2.0, sm * 2.0), false, Color(0.75, 0.9, 1.3, 0.5 * f))
	for r in rings:
		var f: float = r[2] / r[3]
		var k := 1.0 - f
		var rr: float = float(r[1]) * (1.0 - pow(1.0 - k, 2.4)) + 4.0
		var big := rr / 0.93
		var c: Color = r[4]
		draw_set_transform(r[0], 0.0, Vector2.ONE)
		draw_texture_rect(rt, Rect2(-big, -big, big * 2.0, big * 2.0), false, Color(c.r, c.g, c.b, pow(f, 1.3)))
	for tg in tongues:
		var f: float = tg[4] / tg[5]
		var grow := minf(1.0, (1.0 - f) * 4.5)
		var fade := minf(1.0, f * 2.4)
		var h: float = float(tg[2]) * grow * (0.3 + 0.7 * fade)
		if h < 8.0:
			continue
		draw_set_transform(tg[0], tg[1], Vector2.ONE)
		FlameArt.draw(self, Vector2.ZERO, h, float(tg[3]) * (0.55 + 0.45 * fade), clock, tg[6], tg[7], 0.0, false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for a in arcs:
		var f: float = a[1] / a[2]
		var c: Color = a[3]
		draw_polyline(a[0], Color(c.r, c.g, c.b, f * 0.35), float(a[4]) * 3.5)
		draw_polyline(a[0], Color(c.r * 1.6, c.g * 1.6, c.b * 1.6, f), float(a[4]))

func clear() -> void:
	rings.clear()
	tongues.clear()
	arcs.clear()
	ripples.clear()
	glows.clear()
	had = false
	queue_redraw()
