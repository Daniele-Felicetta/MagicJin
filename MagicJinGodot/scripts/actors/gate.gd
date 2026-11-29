class_name Gate
extends Node2D
# Cancellata della sala del boss: cala dall'alto dietro la strega e si risolleva alla fine.

var g: Game
var rect: Rect2
var closed := false
var drop := 0.0           # 0 = alzata, 1 = chiusa
var landed := true
var occ: LightOccluder2D

func setup(game: Game) -> void:
	g = game
	rect = g.level.gate_rect()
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
	closed = true
	landed = false
	g.level.gate_closed = true
	Sfx.play("gate")
	Fx.I.shake(12.0, 0.8)

func open() -> void:
	closed = false
	g.level.gate_closed = false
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
