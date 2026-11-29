class_name Body
extends RefCounted
# Corpo con collisioni a tile. x = centro, y = piedi (asse y verso il basso).

var x := 0.0
var y := 0.0
var w := 36.0
var h := 108.0
var vx := 0.0
var vy := 0.0
var on_ground := false
var hit_head := false
var wall_dir := 0
var drop_t := 0.0

func _init(width: float = 36.0, height: float = 108.0) -> void:
	w = width
	h = height

func left() -> float:
	return x - w * 0.5

func right() -> float:
	return x + w * 0.5

func top() -> float:
	return y - h

func mid_y() -> float:
	return y - h * 0.5

func center() -> Vector2:
	return Vector2(x, y - h * 0.5)

func rect() -> Rect2:
	return Rect2(x - w * 0.5, y - h, w, h)

func pos() -> Vector2:
	return Vector2(x, y)
