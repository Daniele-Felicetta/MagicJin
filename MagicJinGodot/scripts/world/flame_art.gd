class_name FlameArt
extends RefCounted
# Fiamme animate in additivo: tre nastri rastremati sovrapposti (esterno, medio, nucleo) con spina luminosa e bordi
# trasparenti. Ogni fiamma e' UN solo gruppo di triangoli (72 vertici, indici costanti) invece di 42 primitive, e le
# parti che dipendono solo dall'altezza (larghezza e trasparenza lungo il nastro) sono tabelle calcolate una volta.

const PAL := [
	[Color(1.0, 0.36, 0.06), Color(1.0, 0.68, 0.2), Color(1.5, 1.25, 0.85)],     # fuoco
	[Color(0.1, 0.8, 0.38), Color(0.38, 1.0, 0.6), Color(1.15, 1.6, 1.3)],       # spettrale
	[Color(0.5, 0.14, 0.95), Color(0.74, 0.44, 1.0), Color(1.4, 1.1, 1.75)],     # viola
	[Color(1.3, 0.38, 0.05), Color(1.5, 0.8, 0.2), Color(1.9, 1.4, 0.8)],        # esplosione: molto piu' luminosa, regge anche su sfondi chiari
]
const N := 7                  # segmenti per nastro: ogni nastro ha N+1 punti sulla spina, N+1 a sinistra, N+1 a destra

static var _idx := PackedInt32Array()
static var _half := PackedFloat32Array()      # semi-larghezza relativa lungo il nastro
static var _alpha := PackedFloat32Array()     # trasparenza della spina lungo il nastro
static var _u2 := PackedFloat32Array()        # u al quadrato
static var _s26 := PackedFloat32Array()       # sin / cos di u * 2.6 e u * 4.0 (per le oscillazioni)
static var _c26 := PackedFloat32Array()
static var _s40 := PackedFloat32Array()
static var _c40 := PackedFloat32Array()

static func _build() -> void:
	for i in N + 1:
		var u := float(i) / float(N)
		_half.append(0.5 * pow(sin(PI * pow(u, 0.6)), 0.85) * (1.0 - u * 0.2))
		_alpha.append(1.0 - pow(u, 2.4))
		_u2.append(u * u)
		_s26.append(sin(u * 2.6))
		_c26.append(cos(u * 2.6))
		_s40.append(sin(u * 4.0))
		_c40.append(cos(u * 4.0))
	var k := N + 1
	for r in 3:
		var b := r * k * 3
		for i in N:
			for side in 2:
				var e := b + k * (1 + side)
				_idx.append_array(PackedInt32Array([b + i, b + i + 1, e + i + 1, b + i, e + i + 1, e + i]))

# pos = base della fiamma, h = altezza, w = larghezza, kind = 0 fuoco / 1 spettrale / 2 viola / 3 esplosione;
# glow = false salta l'alone dietro la fiamma (utile quando molte fiamme stanno nello stesso punto: gli aloni si sommerebbero)
static func draw(ci: CanvasItem, pos: Vector2, h: float, w: float, t: float, ph: float, kind: int, wind: float = 0.0, glow: bool = true) -> void:
	if _idx.is_empty():
		_build()
	var pal: Array = PAL[kind]
	var k := N + 1
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	pts.resize(k * 9)
	cols.resize(k * 9)
	_ribbon(pts, cols, 0, pos, h, w, t, ph, wind, pal[0])
	_ribbon(pts, cols, k * 3, pos, h * 0.8, w * 0.64, t, ph + 1.3, wind, pal[1])
	_ribbon(pts, cols, k * 6, pos, h * 0.5, w * 0.36, t, ph + 2.1, wind, pal[2])
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), _idx, pts, cols)
	if not glow:
		return
	var r := h * 1.5
	var c: Color = pal[1]
	ci.draw_texture_rect(U.glow_tex(), Rect2(pos.x - r, pos.y - h * 0.55 - r, r * 2.0, r * 2.0), false, Color(c.r, c.g, c.b, 0.34))

# riempie i vertici di un nastro: [spina, bordo sinistro, bordo destro], ognuno di N+1 punti
static func _ribbon(pts: PackedVector2Array, cols: PackedColorArray, base: int, pos: Vector2, h: float, w: float, t: float, ph: float, wind: float, col: Color) -> void:
	var k := N + 1
	var flick := 1.0 + 0.09 * sin(t * 11.0 + ph * 2.0) + 0.05 * sin(t * 27.0 + ph)
	var a1 := t * 7.0 + ph
	var a2 := t * 13.0 + ph * 1.7
	var sa1 := sin(a1)
	var ca1 := cos(a1)
	var sa2 := sin(a2)
	var ca2 := cos(a2)
	var amp := w * 0.32
	var wd := wind * w * 0.004
	var edge := Color(col.r, col.g, col.b, 0.0)
	for i in k:
		var u2: float = _u2[i]
		var sway := ((sa1 * _c26[i] + ca1 * _s26[i]) + 0.6 * (sa2 * _c40[i] + ca2 * _s40[i])) * amp * u2 + wd * u2
		var sp := pos + Vector2(sway, -float(i) / float(N) * h * flick)
		var hw: float = _half[i] * w
		pts[base + i] = sp
		pts[base + k + i] = sp - Vector2(hw, 0.0)
		pts[base + 2 * k + i] = sp + Vector2(hw, 0.0)
		cols[base + i] = Color(col.r, col.g, col.b, _alpha[i])
		cols[base + k + i] = edge
		cols[base + 2 * k + i] = edge
