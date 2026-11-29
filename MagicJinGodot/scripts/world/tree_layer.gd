class_name TreeLayer
extends Node2D
# Strato di alberi morti e lapidi in silhouette (parallasse), disegnato una volta sola.

var factor := 0.3
var spacing := 380.0
var tree_h := 420.0
var col := Color(0.006, 0.006, 0.013)
var seed_v := 1
var span := 6000.0
var rng := RandomNumberGenerator.new()

func setup(f: float, spacing_px: float, h: float, c: Color, s: int) -> void:
	factor = f
	spacing = spacing_px
	tree_h = h
	col = c
	seed_v = s
	span = Cfg.WORLD_W * f + 2600.0
	rng.seed = s
	queue_redraw()

func _branch(pos: Vector2, ang: float, ln: float, w: float, depth: int) -> void:
	var end := pos + Vector2(cos(ang), sin(ang)) * ln
	draw_line(pos, end, col, maxf(w, 1.2), false)
	if depth <= 0 or ln < 10.0:
		return
	var n := 2 + (1 if rng.randf() < 0.4 else 0)
	for i in n:
		var a := ang + rng.randf_range(-0.55, 0.55) + (float(i) - (n - 1) * 0.5) * 0.45
		_branch(end, a, ln * rng.randf_range(0.62, 0.82), w * 0.66, depth - 1)

func _tree(x: float, h: float) -> void:
	var lean := rng.randf_range(-0.12, 0.12)
	var base_w := h * 0.045
	var trunk_top := Vector2(x, 0.0) + Vector2(sin(lean), -cos(lean)) * h * 0.42
	# tronco rastremato
	var pts := PackedVector2Array([Vector2(x - base_w, 6.0), Vector2(x + base_w, 6.0), trunk_top + Vector2(base_w * 0.45, 0.0), trunk_top - Vector2(base_w * 0.45, 0.0)])
	draw_colored_polygon(pts, col)
	_branch(trunk_top, -PI / 2.0 + lean, h * 0.3, base_w * 0.9, 5)
	# rami bassi
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		var p := Vector2(x, 0.0).lerp(trunk_top, rng.randf_range(0.35, 0.8))
		_branch(p, -PI / 2.0 + s * rng.randf_range(0.9, 1.3), h * rng.randf_range(0.16, 0.26), base_w * 0.55, 4)

func _stone(x: float, h: float) -> void:
	var w := h * 0.42
	var pts := PackedVector2Array([Vector2(x - w, 6.0), Vector2(x - w, -h * 0.7), Vector2(x - w * 0.5, -h), Vector2(x + w * 0.5, -h), Vector2(x + w, -h * 0.7), Vector2(x + w, 6.0)])
	draw_colored_polygon(pts, col)
	if rng.randf() < 0.5:
		draw_rect(Rect2(x - w * 0.15, -h * 1.35, w * 0.3, h * 0.7), col)
		draw_rect(Rect2(x - w * 0.55, -h * 1.2, w * 1.1, w * 0.3), col)

func _draw() -> void:
	rng.seed = seed_v
	var x := rng.randf_range(0.0, spacing)
	while x < span:
		var r := rng.randf()
		if r < 0.55:
			_tree(x, tree_h * rng.randf_range(0.65, 1.25))
		elif r < 0.85:
			_stone(x, tree_h * rng.randf_range(0.1, 0.2))
		x += spacing * rng.randf_range(0.5, 1.5)
	# fascia di terreno sotto gli alberi per chiudere i vuoti
	draw_rect(Rect2(-200.0, 0.0, span + 400.0, 900.0), col)
