class_name RibArt
extends RefCounted
# Gabbia toracica degli scheletri, vista di profilo. Tutta la forma (cavita' scura, colonna, vertebre, costole, sterno)
# e' geometria COSTANTE in coordinate locali (x = in avanti, y = lungo la colonna dal bacino al collo): si costruisce una
# volta sola e a ogni disegno si trasforma in blocco (Transform2D * PackedVector2Array, in C++) e si manda con UNA
# chiamata. Prima erano una trentina di chiamate e una decina di cicli con seno e coseno per ogni scheletro.

const LEN0 := 42.0        # lunghezza di riferimento della colonna; la vera (circa uguale) la scala in y

static var _pts := PackedVector2Array()
static var _idx := PackedInt32Array()
static var _kind := PackedInt32Array()       # per vertice: 0 cavita', 1 osso in ombra, 2 osso
static var _cols := PackedColorArray()
static var _fl := -1.0

static func _fan(c: Vector2, ring: PackedVector2Array, kind: int) -> void:
	var base := _pts.size()
	_pts.append(c)
	_kind.append(kind)
	_pts.append_array(ring)
	for i in ring.size():
		_kind.append(kind)
		_idx.append(base)
		_idx.append(base + 1 + i)
		_idx.append(base + 1 + (i + 1) % ring.size())

# nastro di larghezza w lungo una spezzata (la normale e' la media dei due segmenti vicini)
static func _strip(pts: PackedVector2Array, w: float, kind: int) -> void:
	var base := _pts.size()
	var n := pts.size()
	for i in n:
		var d0 := (pts[i] - pts[i - 1]).normalized() if i > 0 else Vector2.ZERO
		var d1 := (pts[i + 1] - pts[i]).normalized() if i < n - 1 else Vector2.ZERO
		var d := (d0 + d1).normalized()
		var nr := Vector2(-d.y, d.x) * w * 0.5
		_pts.append(pts[i] + nr)
		_pts.append(pts[i] - nr)
		_kind.append(kind)
		_kind.append(kind)
	for i in n - 1:
		var a := base + i * 2
		_idx.append(a)
		_idx.append(a + 1)
		_idx.append(a + 3)
		_idx.append(a)
		_idx.append(a + 3)
		_idx.append(a + 2)

static func _circle(c: Vector2, r: float, kind: int) -> void:
	var ring := PackedVector2Array()
	for i in 8:
		var a := TAU * float(i) / 8.0
		ring.append(c + Vector2(cos(a), sin(a)) * r)
	_fan(c, ring, kind)

static func _build() -> void:
	# cavita' scura
	var cav := PackedVector2Array()
	for i in 12:
		var a := TAU * float(i) / 12.0
		cav.append(Vector2(cos(a) * 9.0 + 4.0, LEN0 * 0.5 + sin(a) * LEN0 * 0.5))
	_fan(Vector2(4.0, LEN0 * 0.5), cav, 0)
	# colonna vertebrale con le vertebre
	_strip(PackedVector2Array([Vector2(-1.5, 0.0), Vector2(-1.5, LEN0)]), 3.0, 1)
	for i in 6:
		_circle(Vector2(-1.5, LEN0 * float(i) / 5.0), 2.2, 2)
	# costole: prima il bordo in ombra (largo), poi l'osso (stretto)
	for i in 5:
		var u := (float(i) + 0.4) / 5.2
		var reach := (10.0 + sin(u * PI) * 6.0) * (1.0 - u * 0.15)
		var pts := PackedVector2Array()
		for k in 6:
			var s := float(k) / 5.0
			pts.append(Vector2(s * reach, u * LEN0 - (sin(s * PI * 0.8) * 3.0 - s * 6.0)))
		_strip(pts, 3.4, 1)
		_strip(pts, 2.2, 2)
	# sterno
	_strip(PackedVector2Array([Vector2(14.0, LEN0 * 0.88), Vector2(12.0, LEN0 * 0.45)]), 2.0, 2)

static func draw(ci: CanvasItem, top: Vector2, bot: Vector2, f: float, fl: float) -> void:
	var up := top - bot
	var len := up.length()
	if len < 1.0:
		return
	if _pts.is_empty():
		_build()
	if fl != _fl:
		_fl = fl
		var cc := [BoneArt.DARK, BoneArt.tint(BoneArt.BONE_SH, fl), BoneArt.tint(BoneArt.BONE, fl)]
		_cols.resize(_pts.size())
		for i in _pts.size():
			_cols[i] = cc[_kind[i]]
	var uy := up / len
	var sx := Vector2(-uy.y, uy.x) * f
	var xf := Transform2D(sx, uy * (len / LEN0), bot)
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), _idx, xf * _pts, _cols)
