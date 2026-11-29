class_name Chain
extends RefCounted
# Catena verlet per capelli, mantello, orli della gonna e nastri (coordinate mondo).

var pts := PackedVector2Array()
var prev := PackedVector2Array()
var seg := 10.0
var grav := 900.0
var damp := 0.985
var stiff := 0.0          # richiamo verso la posa di riposo (0 = libera)
var n := 0

func _init(count: int, origin: Vector2, seg_len: float, g: float = 900.0, d: float = 0.985, st: float = 0.0) -> void:
	n = count
	seg = seg_len
	grav = g
	damp = d
	stiff = st
	pts.resize(n)
	prev.resize(n)
	for i in n:
		pts[i] = origin + Vector2(0, seg * i)
		prev[i] = pts[i]

# anchor: punto di attacco; rest: direzione di riposo (in mondo, già ruotata); wind: accelerazione extra
func step(anchor: Vector2, dt: float, rest: Vector2 = Vector2.DOWN, wind: Vector2 = Vector2.ZERO) -> void:
	pts[0] = anchor
	var acc := Vector2(0.0, grav) + wind
	for i in range(1, n):
		var v := (pts[i] - prev[i]) * damp
		prev[i] = pts[i]
		var p := pts[i] + v + acc * dt * dt
		if stiff > 0.0:
			var target := anchor + rest * seg * float(i)
			p += (target - p) * stiff
		pts[i] = p
	for i in range(1, n):
		var d := pts[i] - pts[i - 1]
		var l := d.length()
		if l > 0.0001:
			pts[i] = pts[i - 1] + d * (seg / l)

func teleport(delta: Vector2) -> void:
	for i in n:
		pts[i] += delta
		prev[i] += delta

func reset_to(origin: Vector2) -> void:
	for i in n:
		pts[i] = origin + Vector2(0, seg * i)
		prev[i] = pts[i]
