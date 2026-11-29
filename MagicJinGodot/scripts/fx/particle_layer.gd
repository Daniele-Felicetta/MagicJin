class_name ParticleLayer
extends Node2D
# Strato di particelle CPU (additive = emettono luce, non additive = fumo/polvere illuminati dalle luci).

var additive := true
var cap := 1400
var n := 0
var px := PackedFloat32Array()
var py := PackedFloat32Array()
var vx := PackedFloat32Array()
var vy := PackedFloat32Array()
var life := PackedFloat32Array()
var maxl := PackedFloat32Array()
var s0 := PackedFloat32Array()
var s1 := PackedFloat32Array()
var drag := PackedFloat32Array()
var grav := PackedFloat32Array()
var kind := PackedByteArray()      # 0 = sfera morbida, 1 = scintilla allungata
var coll := PackedByteArray()
var c0 := PackedColorArray()
var c1 := PackedColorArray()
var level: Level = null
var tex: Texture2D

func _ready() -> void:
	tex = U.glow_tex()
	if additive:
		material = U.add_mat()
	for a in [px, py, vx, vy, life, maxl, s0, s1, drag, grav]:
		a.resize(cap)
	kind.resize(cap)
	coll.resize(cap)
	c0.resize(cap)
	c1.resize(cap)

func spawn(pos: Vector2, vel: Vector2, lf: float, size0: float, size1: float, col0: Color, col1: Color, dr: float, gr: float, knd: int, cl: bool) -> void:
	var i := n
	if n >= cap:
		i = randi() % cap
	else:
		n += 1
	px[i] = pos.x
	py[i] = pos.y
	vx[i] = vel.x
	vy[i] = vel.y
	life[i] = lf
	maxl[i] = lf
	s0[i] = size0
	s1[i] = size1
	drag[i] = dr
	grav[i] = gr
	kind[i] = knd
	coll[i] = 1 if cl else 0
	c0[i] = col0
	c1[i] = col1

func tick(dt: float) -> void:
	var i := 0
	while i < n:
		life[i] -= dt
		if life[i] <= 0.0:
			var l := n - 1
			if i != l:
				px[i] = px[l]; py[i] = py[l]; vx[i] = vx[l]; vy[i] = vy[l]
				life[i] = life[l]; maxl[i] = maxl[l]; s0[i] = s0[l]; s1[i] = s1[l]
				drag[i] = drag[l]; grav[i] = grav[l]; kind[i] = kind[l]; coll[i] = coll[l]
				c0[i] = c0[l]; c1[i] = c1[l]
			n -= 1
			continue
		var vxx := vx[i]
		var vyy := vy[i] + grav[i] * dt
		if drag[i] > 0.0:
			var k := maxf(0.0, 1.0 - drag[i] * dt)
			vxx *= k
			vyy *= k
		var nx := px[i] + vxx * dt
		var ny := py[i] + vyy * dt
		if coll[i] == 1 and level != null:
			if level.solid_px(nx, py[i]):
				vxx *= -0.4
				nx = px[i]
			if vyy > 0.0 and level.ground_at(floori(px[i] / 64.0), floori(ny / 64.0)):
				vyy *= -0.35
				vxx *= 0.7
				ny = py[i]
				if absf(vyy) < 50.0:
					vyy = 0.0
		vx[i] = vxx
		vy[i] = vyy
		px[i] = nx
		py[i] = ny
		i += 1
	if n > 0 or drawn_n > 0:
		Redraw.req_always(self)
	drawn_n = n

var drawn_n := 0

func _draw() -> void:
	for i in n:
		var f := life[i] / maxl[i]
		var sz := lerpf(s1[i], s0[i], f)
		var col := c0[i].lerp(c1[i], 1.0 - f)
		col.a *= minf(1.0, f * 2.0)
		if kind[i] == 1:
			var p := Vector2(px[i], py[i])
			draw_line(p, p - Vector2(vx[i], vy[i]) * 0.035, col, maxf(sz, 1.0))
		else:
			var h := sz * 0.5
			draw_texture_rect(tex, Rect2(px[i] - h, py[i] - h, sz, sz), false, col)

func clear() -> void:
	n = 0
	queue_redraw()
