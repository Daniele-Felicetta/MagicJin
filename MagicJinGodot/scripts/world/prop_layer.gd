class_name PropLayer
extends Node2D
# Costruisce e anima gli elementi di scena: prop statici, luci tremolanti, fiamme, braci, fuochi fatui.

const EMBER_COL := [Color(1.0, 0.55, 0.15), Color(0.3, 1.0, 0.55), Color(0.75, 0.45, 1.0)]

var g: Game
var glow: PropGlow
var em: Array = []

func build(game: Game) -> void:
	g = game
	for e in PropBuild.build(g.level.data):
		if e["k"] == "wisp":
			_add_wisp(e)
			continue
		if e["k"] == "pit":
			_add_emitter(e)
			continue
		var p := Prop.new()
		add_child(p)
		p.setup(e)
		if e.has("e"):
			_add_emitter(e)
	glow = PropGlow.new()
	glow.game = g
	glow.em = em
	add_child(glow)

func _light(pos: Vector2, col: Color, en: float, r: float, sh: bool) -> PointLight2D:
	var l := PointLight2D.new()
	l.texture = U.light_tex()
	l.texture_scale = r / 128.0
	l.color = col
	l.energy = en
	l.height = 130.0
	l.position = pos
	l.shadow_enabled = sh
	if sh:
		l.shadow_filter = Light2D.SHADOW_FILTER_PCF5
		l.shadow_filter_smooth = 2.0
	l.set_meta("sh", sh)
	if g.args.has("noshadow"):
		l.shadow_enabled = false
	add_child(l)
	return l

# qualita' grafica: con "bassa" le luci dei props non proiettano ombre
func set_shadows(on: bool) -> void:
	for e in em:
		var l: PointLight2D = e["light"]
		l.shadow_enabled = on and bool(l.get_meta("sh", false))

func _add_emitter(e: Dictionary) -> void:
	var s: Dictionary = e["e"]
	var base := Vector2(e["x"], e["y"])
	var pos := base + Vector2(0.0, float(s["ly"]))
	var l := _light(pos, s["col"], s["en"], s["r"], s["sh"])
	var fw: Array = []
	for f in s["fl"]:
		fw.append(base + f)
	em.append({"p": pos, "col": s["col"], "light": l, "base": s["en"], "ph": randf() * 100.0, "fw": fw,
		"fs": s["fs"], "fk": s["fk"], "gl": s.get("gl", 0.0), "souls": s.get("souls", false), "w": s.get("w", 0.0)})

func _add_wisp(e: Dictionary) -> void:
	var col := Color(0.4, 1.0, 0.75)
	var c := Vector2(e["x"], e["y"])
	var l := _light(c, col, 0.6, 300.0, false)
	em.append({"p": c, "c": c, "col": col, "light": l, "base": 0.6, "ph": randf() * 100.0, "wisp": true,
		"rx": 150.0 + randf() * 90.0, "ry": 40.0 + randf() * 40.0, "fw": [], "fs": 0.0, "fk": 0, "gl": 0.0})

static func wisp_pos(e: Dictionary, t: float) -> Vector2:
	var ph: float = e["ph"]
	var c: Vector2 = e["c"]
	return c + Vector2(sin(t * 0.42 + ph) * float(e["rx"]), sin(t * 0.67 + ph * 1.3) * float(e["ry"]) + sin(t * 1.9 + ph) * 7.0)

func tick(dt: float) -> void:
	var t := g.time
	var cx := g.cam_pos.x
	var cy := g.cam_pos.y
	var reach := 1500.0 / g.cam.zoom.x
	var reach_y := 1150.0 / g.cam.zoom.x
	for e in em:
		var l: PointLight2D = e["light"]
		if e.has("wisp"):
			var wp := wisp_pos(e, t)
			e["p"] = wp
			l.position = wp
		var ep: Vector2 = e["p"]
		var near := absf(ep.x - cx) < reach and absf(ep.y - cy) < reach_y and not g.args.has("nolights")
		if l.visible != near:
			l.visible = near
		if not near:
			continue
		var ph: float = e["ph"]
		var f := 1.0 + 0.10 * sin(t * 8.3 + ph) + 0.07 * sin(t * 19.1 + ph * 1.7) + 0.04 * sin(t * 41.0 + ph * 3.1)
		if e.has("wisp"):
			f = 0.8 + 0.2 * sin(t * 2.0 + ph)
		l.energy = float(e["base"]) * f
		var fw: Array = e["fw"]
		if e.get("souls", false) and Fx.I != null and randf() < dt * 4.0:
			var pp: Vector2 = e["p"]
			var half := float(e["w"]) * 0.5
			Fx.I.burst(Vector2(pp.x + randf_range(-half, half), pp.y + 130.0), 1, {"ang": -PI / 2.0, "spread": 0.5, "speed": [40.0, 120.0],
				"life": [2.0, 3.6], "size": [5.0, 10.0], "colors": [Color(0.55, 1.0, 0.85, 0.8)], "grav": -8.0, "drag": 0.25, "energy": 1.1})
		if fw.is_empty() or float(e["fs"]) < 0.45 or Fx.I == null:
			continue
		if randf() < dt * 2.2 * float(fw.size()):
			var fp: Vector2 = fw[randi() % fw.size()]
			Fx.I.burst(fp + Vector2(0.0, -20.0 * float(e["fs"])), 1, {"ang": -PI / 2.0, "spread": 0.9, "speed": [24.0, 90.0],
				"life": [0.8, 1.8], "size": [3.0, 6.0], "colors": [EMBER_COL[int(e["fk"])]], "grav": -42.0, "drag": 0.4, "energy": 1.5})
