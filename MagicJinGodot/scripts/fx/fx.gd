class_name Fx
extends Node2D
# Effetti: particelle, bagliori temporanei con luce, scossoni, lampeggi e hit-stop.

static var I: Fx = null

var add_l: ParticleLayer
var mix_l: ParticleLayer
var pulse_l: Node2D
var x: FxExtra                  # onde d'urto morbide, lingue di fuoco, scariche, onde sul terreno
var pulses: Array = []          # [pos, raggio, t, tmax, colore]
var lights: Array = []          # pool di PointLight2D
var light_t: PackedFloat32Array = PackedFloat32Array()
var light_max: PackedFloat32Array = PackedFloat32Array()
var light_e: PackedFloat32Array = PackedFloat32Array()
var shake_amp := 0.0
var shake_t := 0.0
var shake_max := 1.0
var freeze_t := 0.0
var flash_a := 0.0
var flash_c := Color.WHITE

func _ready() -> void:
	I = self
	mix_l = ParticleLayer.new()
	mix_l.additive = false
	mix_l.z_index = Cfg.Z_PROJ - 1
	add_child(mix_l)
	add_l = ParticleLayer.new()
	add_l.additive = true
	add_l.z_index = Cfg.Z_PROJ + 2
	add_child(add_l)
	pulse_l = Node2D.new()
	pulse_l.material = U.add_mat()
	pulse_l.z_index = Cfg.Z_PROJ + 3
	pulse_l.draw.connect(_draw_pulses)
	add_child(pulse_l)
	x = FxExtra.new()
	add_child(x)
	for i in 8:
		var l := PointLight2D.new()
		l.texture = U.light_tex()
		l.height = 150.0
		l.enabled = false
		l.shadow_enabled = false
		add_child(l)
		lights.append(l)
		light_t.append(0.0)
		light_max.append(1.0)
		light_e.append(1.0)

func set_level(lv: Level) -> void:
	mix_l.level = lv
	add_l.level = lv

# n particelle da pos. o: speed[2] life[2] size[2] colors[] grav drag add ang spread coll kind energy
func burst(pos: Vector2, n: int, o: Dictionary = {}) -> void:
	var speed: Array = o.get("speed", [80.0, 300.0])
	var lf: Array = o.get("life", [0.3, 0.7])
	var size: Array = o.get("size", [6.0, 14.0])
	var colors: Array = o.get("colors", [Color.WHITE])
	var ang: float = o.get("ang", 0.0)
	var spread: float = o.get("spread", TAU)
	var gr: float = o.get("grav", 0.0)
	var dr: float = o.get("drag", 0.0)
	var add: bool = o.get("add", true)
	var cl: bool = o.get("coll", false)
	var kd: int = o.get("kind", 0)
	var en: float = o.get("energy", 1.6)
	var layer := add_l if add else mix_l
	for i in n:
		var a := ang + (randf() - 0.5) * spread
		var s := randf_range(speed[0], speed[1])
		var col: Color = colors[randi() % colors.size()]
		if add:
			col = Color(col.r * en, col.g * en, col.b * en, col.a)
		var c1 := Color(col.r, col.g, col.b, 0.0)
		var sz := randf_range(size[0], size[1])
		layer.spawn(pos + Vector2(randf_range(-3, 3), randf_range(-3, 3)), Vector2(cos(a), sin(a)) * s, randf_range(lf[0], lf[1]), sz, sz * o.get("end", 0.15), col, c1, dr, gr, kd, cl)

# Lampo luminoso temporaneo: luce + alone che si espande
func pulse(pos: Vector2, radius: float, t: float, col: Color, energy: float = 1.4, ring: bool = false) -> void:
	pulses.append([pos, radius, t, t, col])
	if ring:
		x.ring(pos, radius * 0.9, t * 1.15, Color(col.r * 1.8, col.g * 1.8, col.b * 1.8, 1.0))     # anello morbido (vedi FxExtra)
	flash_light(pos, col, energy, radius / 128.0 * 1.4, t)

func flash_light(pos: Vector2, col: Color, energy: float, scale_f: float, t: float) -> void:
	var best := 0
	var bt := 1e9
	for i in lights.size():
		if not lights[i].enabled:
			best = i
			break
		if light_t[i] < bt:
			bt = light_t[i]
			best = i
	var l: PointLight2D = lights[best]
	l.position = pos
	l.color = col
	l.texture_scale = scale_f
	l.energy = energy
	l.enabled = true
	light_t[best] = t
	light_max[best] = t
	light_e[best] = energy

func shake(a0: float, t: float = 0.25) -> void:
	var a := a0 * Settings.shake
	if a > 0.0 and a >= shake_amp * (shake_t / shake_max):
		shake_amp = a
		shake_t = t
		shake_max = t

func freeze(t: float) -> void:
	freeze_t = maxf(freeze_t, t)

func flash(c: Color, a: float) -> void:
	flash_c = c
	flash_a = a

func shake_offset() -> Vector2:
	if shake_t <= 0.0:
		return Vector2.ZERO
	var a := shake_amp * (shake_t / shake_max)
	return Vector2(randf_range(-a, a), randf_range(-a, a))

var pulse_had := false

func tick(dt: float) -> void:
	mix_l.tick(dt)
	add_l.tick(dt)
	x.tick(dt)
	for i in range(pulses.size() - 1, -1, -1):
		pulses[i][2] -= dt
		if pulses[i][2] <= 0.0:
			pulses.remove_at(i)
	if not pulses.is_empty() or pulse_had:
		Redraw.req_always(pulse_l)
	pulse_had = not pulses.is_empty()
	for i in lights.size():
		if lights[i].enabled:
			light_t[i] -= dt
			if light_t[i] <= 0.0:
				lights[i].enabled = false
			else:
				lights[i].energy = light_e[i] * pow(light_t[i] / light_max[i], 1.4)
	if shake_t > 0.0:
		shake_t -= dt
	if flash_a > 0.0:
		flash_a = maxf(0.0, flash_a - dt * 2.2)

func _draw_pulses() -> void:
	var tex := U.glow_tex()
	for p in pulses:
		var f: float = p[2] / p[3]
		var r: float = p[1] * (0.45 + 0.55 * (1.0 - f))
		var col: Color = p[4]
		var c := Color(col.r * 1.4, col.g * 1.4, col.b * 1.4, f * 0.9)
		pulse_l.draw_texture_rect(tex, Rect2(p[0].x - r, p[0].y - r, r * 2.0, r * 2.0), false, c)

func clear() -> void:
	mix_l.clear()
	add_l.clear()
	x.clear()
	pulses.clear()
	for i in lights.size():
		lights[i].enabled = false
	shake_t = 0.0
	freeze_t = 0.0
	flash_a = 0.0
