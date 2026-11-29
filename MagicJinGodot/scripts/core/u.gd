class_name U
extends RefCounted
# Funzioni di utilità matematiche e di rumore (statiche).

static func approach(v: float, t: float, s: float) -> float:
	if v < t:
		return minf(v + s, t)
	return maxf(v - s, t)

static func damp(cur: float, target: float, lam: float, dt: float) -> float:
	return lerpf(cur, target, 1.0 - exp(-lam * dt))

static func damp_v(cur: Vector2, target: Vector2, lam: float, dt: float) -> Vector2:
	return cur.lerp(target, 1.0 - exp(-lam * dt))

static func sgn(v: float) -> float:
	if v < 0.0:
		return -1.0
	if v > 0.0:
		return 1.0
	return 0.0

static func remap(v: float, a0: float, a1: float, b0: float, b1: float) -> float:
	return lerpf(b0, b1, clampf((v - a0) / (a1 - a0), 0.0, 1.0))

static func smooth(a: float, b: float, x: float) -> float:
	var t := clampf((x - a) / (b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func hash2(x: int, y: int, seed_v: int = 0) -> float:
	var h: int = (x * 374761393 + y * 668265263 + seed_v * 1442695041) & 0xFFFFFFFF
	h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
	h = h ^ (h >> 16)
	return float(h & 0xFFFFFF) / 16777216.0

static func vnoise(x: float, y: float, seed_v: int = 0) -> float:
	var xi := floori(x)
	var yi := floori(y)
	var fx := x - xi
	var fy := y - yi
	fx = fx * fx * (3.0 - 2.0 * fx)
	fy = fy * fy * (3.0 - 2.0 * fy)
	var a := hash2(xi, yi, seed_v)
	var b := hash2(xi + 1, yi, seed_v)
	var c := hash2(xi, yi + 1, seed_v)
	var d := hash2(xi + 1, yi + 1, seed_v)
	return lerpf(lerpf(a, b, fx), lerpf(c, d, fx), fy)

static func fbm(x: float, y: float, octaves: int = 4, seed_v: int = 0) -> float:
	var s := 0.0
	var amp := 0.5
	var norm := 0.0
	var f := 1.0
	for o in octaves:
		s += vnoise(x * f, y * f, seed_v + o * 17) * amp
		norm += amp
		amp *= 0.5
		f *= 2.0
	return s / norm

static func ang_diff(a: float, b: float) -> float:
	return wrapf(b - a, -PI, PI)

# Cinematica inversa a due ossa: ritorna la posizione del giunto (gomito/ginocchio). bend = +1 / -1
static func ik2(a: Vector2, c: Vector2, l1: float, l2: float, bend: float) -> Vector2:
	var d := c - a
	var dist := clampf(d.length(), 0.001, l1 + l2 - 0.01)
	var cos_a := (l1 * l1 + dist * dist - l2 * l2) / (2.0 * l1 * dist)
	var ang := acos(clampf(cos_a, -1.0, 1.0))
	return a + Vector2.from_angle(d.angle() + bend * ang) * l1

# Nastro rastremato lungo una spezzata: disegna sul CanvasItem ci con colore che sfuma verso la punta
static func ribbon(ci: CanvasItem, pts: PackedVector2Array, w0: float, w1: float, col0: Color, col1: Color) -> void:
	var n := pts.size()
	if n < 2:
		return
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var cols := PackedColorArray()
	for i in n:
		var dir: Vector2
		if i == 0:
			dir = pts[1] - pts[0]
		elif i == n - 1:
			dir = pts[i] - pts[i - 1]
		else:
			dir = pts[i + 1] - pts[i - 1]
		if dir.length_squared() < 0.0001:
			dir = Vector2.DOWN
		var nrm := dir.normalized().orthogonal()
		var f := float(i) / float(n - 1)
		var w := lerpf(w0, w1, f) * 0.5
		left.append(pts[i] + nrm * w)
		right.append(pts[i] - nrm * w)
		cols.append(col0.lerp(col1, f))
	var uv := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
	for i in n - 1:
		ci.draw_primitive(PackedVector2Array([left[i], left[i + 1], right[i + 1], right[i]]), PackedColorArray([cols[i], cols[i + 1], cols[i + 1], cols[i]]), uv)

static func rect_circle(r: Rect2, c: Vector2, rad: float) -> bool:
	var px := clampf(c.x, r.position.x, r.end.x)
	var py := clampf(c.y, r.position.y, r.end.y)
	var dx := c.x - px
	var dy := c.y - py
	return dx * dx + dy * dy < rad * rad

static func rpick(arr: Array) -> Variant:
	return arr[randi() % arr.size()]

static func col_a(c: Color, a: float) -> Color:
	return Color(c.r, c.g, c.b, a)

# Materiale additivo non illuminato (emissivo): ignora CanvasModulate e le luci.
static var _add_mat: CanvasItemMaterial = null

static func add_mat() -> CanvasItemMaterial:
	if _add_mat == null:
		_add_mat = CanvasItemMaterial.new()
		_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_add_mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return _add_mat

# Cerchio di luce radiale (usato per PointLight2D e per i bagliori additivi).
static var _glow_tex: GradientTexture2D = null
static var _light_tex: GradientTexture2D = null

static func glow_tex() -> GradientTexture2D:
	if _glow_tex == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.25, 0.6, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.45), Color(1, 1, 1, 0.08), Color(1, 1, 1, 0)])
		_glow_tex = GradientTexture2D.new()
		_glow_tex.gradient = g
		_glow_tex.fill = GradientTexture2D.FILL_RADIAL
		_glow_tex.fill_from = Vector2(0.5, 0.5)
		_glow_tex.fill_to = Vector2(1.0, 0.5)
		_glow_tex.width = 128
		_glow_tex.height = 128
	return _glow_tex

# Anello morbido (onda d'urto): il picco sta al 93 % del raggio, con bordi sfumati; si disegna in un quadrato di lato 2R / 0,93
static var _ring_tex: GradientTexture2D = null

static func ring_tex() -> GradientTexture2D:
	if _ring_tex == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.84, 0.93, 0.975, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.0), Color(1, 1, 1, 1), Color(1, 1, 1, 0.3), Color(1, 1, 1, 0)])
		_ring_tex = GradientTexture2D.new()
		_ring_tex.gradient = g
		_ring_tex.fill = GradientTexture2D.FILL_RADIAL
		_ring_tex.fill_from = Vector2(0.5, 0.5)
		_ring_tex.fill_to = Vector2(1.0, 0.5)
		_ring_tex.width = 256
		_ring_tex.height = 256
	return _ring_tex

static func light_tex() -> GradientTexture2D:
	if _light_tex == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.3, 0.65, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(0.55, 0.55, 0.55, 0.55), Color(0.14, 0.14, 0.14, 0.14), Color(0, 0, 0, 0)])
		_light_tex = GradientTexture2D.new()
		_light_tex.gradient = g
		_light_tex.fill = GradientTexture2D.FILL_RADIAL
		_light_tex.fill_from = Vector2(0.5, 0.5)
		_light_tex.fill_to = Vector2(1.0, 0.5)
		_light_tex.width = 256
		_light_tex.height = 256
	return _light_tex
