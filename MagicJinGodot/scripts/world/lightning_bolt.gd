class_name LightningBolt
extends Node2D
# Fulmine nel cielo: un tracciato spezzato dal bordo alto verso l'orizzonte, con qualche ramo. Sta nel Backdrop (nello
# schermo, sotto gli alberi) e prende la luminosita' dal lampo: segue il doppio guizzo del cielo e poi si spegne.

var main := PackedVector2Array()
var branches: Array = []        # spezzate dei rami
var k := 0.0                    # intensita' attuale (0..1), la imposta il Backdrop

func _ready() -> void:
	material = U.add_mat()

# nuovo fulmine per un campo visivo grande vs
func strike(vs: Vector2) -> void:
	var x0 := randf_range(vs.x * 0.15, vs.x * 0.85)
	var x1 := x0 + randf_range(-vs.x * 0.1, vs.x * 0.1)
	main = _path(Vector2(x0, -16.0), Vector2(x1, vs.y * randf_range(0.5, 0.64)), 12, vs.x * 0.028)
	branches.clear()
	for i in randi_range(2, 4):
		var j := randi_range(2, main.size() - 4)
		var dir := Vector2(randf_range(-1.0, 1.0), randf_range(0.5, 1.0)).normalized()
		branches.append(_path(main[j], main[j] + dir * vs.y * randf_range(0.12, 0.28), 6, vs.x * 0.014))

# spezzata da a a b in n tratti: ogni punto intermedio e' spostato di lato a caso (j = spostamento massimo)
func _path(a: Vector2, b: Vector2, n: int, j: float) -> PackedVector2Array:
	var pts := PackedVector2Array([a])
	var side := (b - a).normalized().orthogonal()
	for i in range(1, n):
		pts.append(a.lerp(b, float(i) / float(n)) + side * randf_range(-j, j))
	pts.append(b)
	return pts

func _draw() -> void:
	if k < 0.02 or main.is_empty():
		return
	draw_polyline(main, Color(0.5, 0.6, 1.0, 0.2 * k), 22.0)
	draw_polyline(main, Color(0.7, 0.8, 1.3, 0.45 * k), 8.0)
	draw_polyline(main, Color(1.6, 1.7, 2.2, minf(1.0, k * 1.4)), 2.8)
	for br in branches:
		draw_polyline(br, Color(0.6, 0.7, 1.2, 0.3 * k), 6.0)
		draw_polyline(br, Color(1.5, 1.6, 2.1, minf(1.0, k * 1.2) * 0.9), 1.8)
