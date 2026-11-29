class_name PropGlow
extends Node2D
# Strato emissivo additivo degli elementi di scena: fiamme, aloni dei cristalli, fuochi fatui.

var game: Game
var em: Array = []

func _ready() -> void:
	material = U.add_mat()
	z_index = Cfg.Z_PROJ
	z_as_relative = false

func _process(_dt: float) -> void:
	Redraw.lazy(self)

func _draw() -> void:
	var _p := Prof.t0()
	_draw_impl()
	Prof.add("PropGlow", _p)

func _draw_impl() -> void:
	if game == null:
		return
	var cam := game.cam_pos
	var half := (View.size * 0.5 + Vector2(140.0, 100.0)) / game.cam.zoom.x
	var t := game.time
	var tex := U.glow_tex()
	for e in em:
		var p: Vector2 = e["p"]
		if absf(p.x - cam.x) > half.x + 200.0 or absf(p.y - cam.y) > half.y + 200.0:
			continue
		var col: Color = e["col"]
		var ph: float = e["ph"]
		if e.has("wisp"):
			_draw_wisp(e, t, tex)
			continue
		var fw: Array = e["fw"]
		var fs: float = e["fs"]
		var wind := game.wind_at(p).x
		for i in fw.size():
			var sc := fs * (0.88 + 0.24 * fposmod(sin(ph * 3.7 + float(i) * 2.3) * 43.0, 1.0))
			FlameArt.draw(self, fw[i], 52.0 * sc, 26.0 * sc, t, ph + float(i) * 1.9, int(e["fk"]), wind)
		var gl: float = e["gl"]
		if gl > 0.0:
			var pulse := 0.65 + 0.35 * sin(t * 1.6 + ph)
			var r := gl * (0.9 + 0.15 * sin(t * 2.3 + ph))
			draw_texture_rect(tex, Rect2(p.x - r, p.y - r, r * 2.0, r * 2.0), false, Color(col.r * 1.1, col.g * 1.1, col.b * 1.1, 0.5 * pulse))

func _draw_wisp(e: Dictionary, t: float, tex: Texture2D) -> void:
	var col: Color = e["col"]
	var ph: float = e["ph"]
	var fl := 0.75 + 0.25 * sin(t * 5.0 + ph) * sin(t * 2.3 + ph)
	for k in 7:
		var q := PropLayer.wisp_pos(e, t - float(k) * 0.07)
		var f := 1.0 - float(k) / 7.0
		var r := 9.0 * f + 2.0
		draw_texture_rect(tex, Rect2(q.x - r, q.y - r, r * 2.0, r * 2.0), false, Color(col.r * 1.4, col.g * 1.4, col.b * 1.4, 0.55 * f * fl))
	var p: Vector2 = e["p"]
	draw_texture_rect(tex, Rect2(p.x - 7.0, p.y - 7.0, 14.0, 14.0), false, Color(1.6, 2.0, 1.8, fl))
	draw_texture_rect(tex, Rect2(p.x - 54.0, p.y - 54.0, 108.0, 108.0), false, Color(col.r, col.g, col.b, 0.2 * fl))
