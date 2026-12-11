class_name Gate
extends Node2D
# Cancellata di un passaggio: cala dall'alto (o scorre di traverso su un passaggio nel pavimento), blocca la strada
# e si riapre. Chiusa, le sue tile contano come solide.

var g: Game
var tiles := Rect2i()
var rect: Rect2
var flat := false         # passaggio verticale (una grata orizzontale)
var closed := false
var drop := 0.0           # 0 = aperta, 1 = chiusa
var landed := true
var occ: LightOccluder2D

func setup(game: Game, r: Rect2i) -> void:
	g = game
	tiles = r
	rect = Rect2(Vector2(r.position * Cfg.TILE), Vector2(r.size * Cfg.TILE))
	flat = r.size.y == 1
	position = rect.position
	z_index = Cfg.Z_FRONTPROP - 4
	var op := OccluderPolygon2D.new()
	op.polygon = PackedVector2Array([Vector2.ZERO, Vector2(rect.size.x, 0), rect.size, Vector2(0, rect.size.y)])
	op.cull_mode = OccluderPolygon2D.CULL_COUNTER_CLOCKWISE
	occ = LightOccluder2D.new()
	occ.occluder = op
	occ.visible = false
	add_child(occ)

func close() -> void:
	if closed:
		return
	closed = true
	landed = false
	g.level.closed_gates.append(tiles)
	Sfx.play("gate")
	Fx.I.shake(12.0, 0.8)

func open() -> void:
	if not closed:
		return
	closed = false
	g.level.closed_gates.erase(tiles)
	occ.visible = false
	Sfx.play("gate")

func tick(dt: float) -> void:
	var target := 1.0 if closed else 0.0
	var old := drop
	drop = move_toward(drop, target, dt * (2.4 if closed else 0.9))
	if closed and not landed and drop >= 1.0:
		landed = true
		occ.visible = true
		Fx.I.shake(18.0, 0.5)
		Fx.I.burst(position + Vector2(rect.size.x * 0.5, rect.size.y), 24, {"ang": -PI / 2.0, "spread": 2.8, "speed": [120.0, 520.0], "life": [0.3, 0.9], "size": [10.0, 28.0], "colors": [Color(0.3, 0.27, 0.4, 0.7), Color(0.45, 0.42, 0.55, 0.7)], "add": false, "grav": 500.0, "end": 1.4})
		Sfx.play("slam")
	if old != drop or closed:
		Redraw.req_always(self)

func _draw() -> void:
	if drop <= 0.001:
		return
	if flat:
		_draw_flat()
		return
	var h := rect.size.y
	var w := rect.size.x
	var y0 := -h * (1.0 - drop)
	var iron := Color(0.26, 0.24, 0.32)
	var hi := Color(0.5, 0.48, 0.62)
	# montanti verticali
	var n := 8
	for i in n + 1:
		var x := w * float(i) / float(n)
		draw_rect(Rect2(x - 5.0, y0, 10.0, h), iron)
		draw_line(Vector2(x - 2.0, y0), Vector2(x - 2.0, y0 + h), hi, 1.4)
		# punte in basso
		BoneArt.tri(self, Vector2(x - 5.0, y0 + h), Vector2(x + 5.0, y0 + h), Vector2(x, y0 + h + 18.0), iron)
	# traverse orizzontali
	for k in 4:
		var y := y0 + h * (0.12 + k * 0.26)
		draw_rect(Rect2(-6.0, y - 5.0, w + 12.0, 10.0), iron)
		draw_line(Vector2(-6.0, y - 3.0), Vector2(w + 6.0, y - 3.0), hi, 1.4)
	# teschio sul portone
	BoneArt.skull(self, Vector2(w * 0.5, y0 + h * 0.5), 1.0, 0.0, 0.0)

# grata di ferro che si chiude dai due lati sopra una botola
func _draw_flat() -> void:
	var w := rect.size.x
	var half := w * 0.5 * drop
	var iron := Color(0.26, 0.24, 0.32)
	var hi := Color(0.5, 0.48, 0.62)
	for side in 2:
		var x0 := 0.0 if side == 0 else w - half
		draw_rect(Rect2(x0, 0.0, half, 22.0), iron)
		draw_line(Vector2(x0, 3.0), Vector2(x0 + half, 3.0), hi, 2.0)
		var x := x0 + 10.0
		while x < x0 + half - 4.0:
			BoneArt.tri(self, Vector2(x - 6.0, 2.0), Vector2(x + 6.0, 2.0), Vector2(x, -14.0), iron)
			x += 26.0
	if drop > 0.95:
		BoneArt.skull(self, Vector2(w * 0.5, 12.0), 1.0, 0.0, 0.0)
