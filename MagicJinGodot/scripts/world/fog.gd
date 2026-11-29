class_name Fog
extends ColorRect
# Nebbia: un rettangolo grande come lo schermo che segue la camera; il rumore è calcolato in coordinate mondo.

var mat: ShaderMaterial
var density := 0.5
var tint := Color(0.7, 0.78, 1.0)
var haze := 0.05
var height := 240.0

func _init() -> void:
	size = Vector2(1920, 1080)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = Cfg.Z_ENEMY - 1   # dietro ai personaggi: la nebbia vela lo sfondo ma non li nasconde
	z_as_relative = false
	mat = ShaderMaterial.new()
	mat.shader = load("res://shaders/fog.gdshader")
	material = mat

func setup(occ: Texture2D, grid: Vector2) -> void:
	mat.set_shader_parameter("occ", occ)
	mat.set_shader_parameter("grid", grid)
	mat.set_shader_parameter("tile", float(Cfg.TILE))

func update_view(cam: Vector2, zoom: float, t: float, floor_y: float) -> void:
	var s := View.size / zoom
	size = s
	position = cam - s * 0.5
	mat.set_shader_parameter("origin", position)
	mat.set_shader_parameter("view", s)
	mat.set_shader_parameter("time_s", t)
	mat.set_shader_parameter("floor_y", floor_y)
	mat.set_shader_parameter("density", density)
	mat.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
	mat.set_shader_parameter("haze", haze)
	mat.set_shader_parameter("height", height)
