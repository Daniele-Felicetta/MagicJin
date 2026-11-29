class_name SecretWall
extends Node2D
# Muro rattoppato e pieno di crepe: sembra fragile perche' lo e'. Salta quando un barile gli esplode vicino.

var rect := Rect2()

func setup(r: Rect2) -> void:
	rect = r
	position = r.position
	z_index = Cfg.Z_TERRAIN + 1

func _draw() -> void:
	var w := rect.size.x
	var h := rect.size.y
	# toppa di mattoni piu' chiari e disordinati
	draw_rect(Rect2(0.0, 0.0, w, h), Color(0.34, 0.30, 0.34, 0.42))
	var rows := int(h / 32.0)
	for r in rows + 1:
		draw_line(Vector2(0.0, float(r) * 32.0), Vector2(w, float(r) * 32.0), Color(0.04, 0.03, 0.05, 0.6), 2.4)
		var off := 0.0 if r % 2 == 0 else 32.0
		var x := off
		while x < w:
			if x > 0.0:
				draw_line(Vector2(x, float(r) * 32.0), Vector2(x, minf(float(r + 1) * 32.0, h)), Color(0.04, 0.03, 0.05, 0.6), 2.4)
			x += 64.0
	var rng := RandomNumberGenerator.new()
	rng.seed = int(rect.position.x) * 31 + int(rect.position.y)
	# crepe: spezzate frastagliate dall'alto verso il basso, con il bordo chiaro
	for k in 4:
		var pts := PackedVector2Array()
		var x0 := w * (0.15 + 0.7 * rng.randf())
		var y := -4.0
		var x1 := x0
		while y < h + 4.0:
			pts.append(Vector2(x1, y))
			y += rng.randf_range(12.0, 26.0)
			x1 = clampf(x1 + rng.randf_range(-16.0, 16.0), 4.0, w - 4.0)
		draw_polyline(pts, Color(0.7, 0.65, 0.58, 0.28), 4.4)
		draw_polyline(pts, Color(0.01, 0.01, 0.02, 0.95), 2.6)
	# due mattoni sbeccati
	for k in 3:
		var bx := rng.randf_range(6.0, w - 40.0)
		var by := rng.randf_range(6.0, h - 24.0)
		draw_rect(Rect2(bx, by, 26.0, 10.0), Color(0.02, 0.02, 0.03, 0.55))

# il muro salta: pioggia di mattoni e polvere dal punto in cui stava
func crumble() -> void:
	var c := position + rect.size * 0.5
	Sfx.play("slam", 0.8)
	Fx.I.shake(10.0, 0.25)
	Fx.I.burst(c, 34, {"speed": [80.0, 560.0], "life": [0.5, 1.2], "size": [8.0, 20.0], "colors": [Color(0.5, 0.42, 0.38), Color(0.36, 0.3, 0.3), Color(0.24, 0.2, 0.22)], "add": false, "grav": 1500.0, "coll": true, "end": 0.7})
	Fx.I.burst(c, 14, {"speed": [40.0, 240.0], "life": [1.0, 2.0], "size": [30.0, 70.0], "colors": [Color(0.4, 0.36, 0.36, 0.5)], "add": false, "grav": -30.0, "drag": 1.5, "end": 1.9})
	queue_free()
