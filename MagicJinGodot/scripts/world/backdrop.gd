class_name Backdrop
extends CanvasLayer
# Sfondo: cielo (shader) + due strati di alberi morti con parallasse.

var sky: ColorRect
var mat: ShaderMaterial
var layers: Array = []     # [Node2D, fattore, offset y]
var flash := 0.0
var gloom := 0.0
var bolt: LightningBolt

func _ready() -> void:
	layer = -100
	sky = ColorRect.new()
	sky.size = View.size
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mat = ShaderMaterial.new()
	mat.shader = load("res://shaders/sky.gdshader")
	mat.set_shader_parameter("view", View.size)
	sky.material = mat
	add_child(sky)
	bolt = LightningBolt.new()
	add_child(bolt)
	_add_layer(0.30, 420.0, 520.0, Color(0.014, 0.016, 0.034), 11, 150.0)
	_add_layer(0.52, 560.0, 430.0, Color(0.004, 0.005, 0.012), 23, 250.0)

func _add_layer(f: float, spacing: float, h: float, c: Color, s: int, y_off: float) -> void:
	var n := TreeLayer.new()
	n.setup(f, spacing, h, c, s)
	add_child(n)
	layers.append([n, f, y_off])

# un fulmine nuovo (la luminosita' arriva dal lampo, vedi update_cam)
func strike() -> void:
	bolt.strike(View.size)

func set_view(s: Vector2) -> void:
	sky.size = s
	mat.set_shader_parameter("view", s)

# cam = centro della camera in coordinate mondo
func update_cam(cam: Vector2, t: float) -> void:
	mat.set_shader_parameter("cam", cam)
	mat.set_shader_parameter("time_s", t)
	mat.set_shader_parameter("flash", flash)
	mat.set_shader_parameter("gloom", gloom)
	var bk := flash * 1.25
	if bk > 0.02 or bolt.k > 0.02:             # lo ridisegna finche' si vede (e una volta per cancellarlo)
		bolt.k = bk
		bolt.queue_redraw()
	var hy := 640.0 - (cam.y - 1500.0) * 0.05
	var cx := View.size.x * 0.5
	for l in layers:
		var n: Node2D = l[0]
		n.position = Vector2(cx - cam.x * l[1], hy + l[2])
