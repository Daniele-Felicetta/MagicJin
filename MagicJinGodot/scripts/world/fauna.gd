class_name Fauna
extends Node2D
# Vita di sfondo: corvi appollaiati sulle lapidi che scappano al tuo passaggio, pipistrelli appesi al soffitto che si destano
# quando passi sotto, e cenere / polvere / braci nell'aria. Non tocca il gioco: serve solo all'atmosfera.

const FLAKES := 70

var g: Game
var crows: Array = []       # {x, y, st: "sit"|"fly", t, vx, vy, face, ph}
var bats: Array = []        # {hx, hy, x, y, st: "hang"|"fly"|"home", t, vx, vy, tx, ty, ph, zl, zr, floor_y}
var flakes: Array = []      # {p, v, ph, sz, col, kind}
var back: Node2D            # corvi e pipistrelli: illuminati dalle luci della scena
var front: Node2D           # cenere e braci: additiva, davanti a tutto
var t := 0.0
var caw_cd := 0.0
var bat_cd := 0.0

func setup(game: Game) -> void:
	g = game
	back = Node2D.new()
	back.z_index = Cfg.Z_PROP + 3
	back.draw.connect(_draw_back)
	add_child(back)
	front = Node2D.new()
	front.z_index = Cfg.Z_FOG - 1
	front.material = U.add_mat()
	front.draw.connect(_draw_front)
	add_child(front)
	reset()

# all'inizio di ogni partita
func reset() -> void:
	var d := g.level.data
	crows.clear()
	bats.clear()
	flakes.clear()
	for s in d.crow_spots:
		var cs: Vector2 = s
		crows.append({"x": cs.x + randf_range(-6.0, 6.0), "y": cs.y, "st": "sit", "t": randf() * 10.0, "vx": 0.0, "vy": 0.0, "face": 1 if randf() < 0.5 else -1, "ph": randf() * 6.0})
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	# pipistrelli: ogni soffitto ha i suoi (catacombe, ossario, sala del re; nella discesa le sale con soffitto)
	for rst in d.bat_roosts:
		var x0 := int(rst["x0"])
		var x1 := int(rst["x1"])
		var avoid: Array = rst.get("avoid", [])
		for i in int(rst["n"]):
			var hx := rng.randf_range(float(x0 + 3), float(x1 - 2)) * 64.0
			if avoid.size() == 2 and hx > float(avoid[0]) * 64.0 and hx < float(avoid[1]) * 64.0:
				hx += 5.0 * 64.0                  # non sotto la nicchia della reliquia
			var hy := float(rst["ceil"]) + 6.0
			bats.append({"hx": hx, "hy": hy, "x": hx, "y": hy, "st": "hang", "t": rng.randf() * 10.0, "vx": 0.0, "vy": 0.0, "tx": hx, "ty": hy, "ph": rng.randf() * 6.0,
				"zl": float(x0) * 64.0 + 40.0, "zr": float(x1 + 1) * 64.0 - 40.0, "floor": float(rst["floor"]), "ceil": hy})
	for i in FLAKES:
		flakes.append(_new_flake(true))
	if g.args.has("trace"):
		var xs := []
		for b in bats:
			xs.append(int(float(b["hx"]) / 64.0))
		print("[fauna] pipistrelli (tile): ", xs)

func _zone_flake(x: float, y: float) -> Dictionary:
	var z := g.level.data.theme_at(x, y)
	match z:
		0:
			return {"col": Color(0.78, 0.84, 1.0, 0.33), "vy": randf_range(22.0, 52.0), "kind": 0, "sz": randf_range(1.6, 3.4)}
		1:
			return {"col": Color(1.0, 0.82, 0.55, 0.26), "vy": randf_range(-6.0, 12.0), "kind": 0, "sz": randf_range(1.4, 2.6)}
		2:
			return {"col": Color(0.7, 1.0, 0.85, 0.3), "vy": randf_range(-34.0, -10.0), "kind": 0, "sz": randf_range(1.5, 3.0)}
	return {"col": Color(0.85, 0.55, 1.0, 0.7), "vy": randf_range(-95.0, -40.0), "kind": 1, "sz": randf_range(5.0, 11.0)}

func _view_rect(margin: float) -> Rect2:
	var half := View.size * 0.5 / g.cam.zoom.x
	return Rect2(g.cam_pos - half - Vector2(margin, margin), half * 2.0 + Vector2(margin, margin) * 2.0)

func _new_flake(anywhere: bool) -> Dictionary:
	var r := _view_rect(120.0)
	var x := r.position.x + randf() * r.size.x
	var y := r.position.y + randf() * r.size.y
	var f := _zone_flake(x, y)
	var vy: float = f["vy"]
	if not anywhere:
		y = r.position.y if vy >= 0.0 else r.end.y
	return {"p": Vector2(x, y), "vy": vy, "ph": randf() * 6.0, "sz": f["sz"], "col": f["col"], "kind": f["kind"]}

func tick(dt: float) -> void:
	t += dt
	caw_cd = maxf(0.0, caw_cd - dt)
	bat_cd = maxf(0.0, bat_cd - dt)
	var p := g.player
	_tick_crows(dt, p)
	_tick_bats(dt, p)
	_tick_flakes(dt)
	Redraw.req_always(back)
	Redraw.req_always(front)

func _tick_crows(dt: float, p: Witch) -> void:
	var alive: Array = []
	for c in crows:
		c["t"] += dt
		if c["st"] == "sit":
			if absf(p.b.x - float(c["x"])) < 340.0 and absf(p.b.y - float(c["y"])) < 520.0:
				c["st"] = "fly"
				c["t"] = 0.0
				var away := -1.0 if p.b.x > float(c["x"]) else 1.0
				c["face"] = int(away)
				c["vx"] = away * randf_range(170.0, 280.0)
				c["vy"] = -randf_range(300.0, 420.0)
				if caw_cd <= 0.0:
					caw_cd = 0.3
					Sfx.play("caw", clampf(1.0 - absf(p.b.x - float(c["x"])) / 700.0, 0.3, 0.7), randf_range(0.9, 1.15))
		else:
			c["ph"] += dt * 17.0
			c["x"] += float(c["vx"]) * dt
			c["y"] += float(c["vy"]) * dt
			c["vy"] = lerpf(float(c["vy"]), -140.0, minf(1.0, dt * 1.6))
			if float(c["t"]) > 5.0 or float(c["y"]) < 0.0:
				continue
		alive.append(c)
	crows = alive

func _wake_bat(b: Dictionary, center: float) -> void:
	b["st"] = "fly"
	b["t"] = 0.0
	b["tx"] = center + randf_range(-300.0, 300.0)
	b["ty"] = float(b["hy"]) + randf_range(80.0, 260.0)
	b["vx"] = randf_range(-80.0, 80.0)
	b["vy"] = randf_range(60.0, 160.0)

func _tick_bats(dt: float, p: Witch) -> void:
	for b in bats:
		b["t"] += dt
		var st: String = b["st"]
		if st == "hang":
			if absf(p.b.x - float(b["hx"])) < 360.0 and absf(p.b.y - float(b["hy"])) < 620.0:
				_wake_bat(b, p.b.x)
				if bat_cd <= 0.0:
					bat_cd = 0.4
					Sfx.play("bat", 0.35, randf_range(0.9, 1.2))
				for o in bats:                       # tutto il gruppo vicino si desta insieme
					if o["st"] == "hang" and absf(float(o["hx"]) - float(b["hx"])) < 420.0:
						_wake_bat(o, p.b.x)
			continue
		b["ph"] += dt * (26.0 if st == "fly" else 20.0)
		var tx: float = b["tx"]
		var ty: float = b["ty"]
		if st == "fly":
			if float(b["t"]) > 2.0 or Vector2(float(b["x"]) - tx, float(b["y"]) - ty).length() < 40.0:
				# nuova meta vicino alla strega, dentro la sala
				b["t"] = 0.0
				b["tx"] = clampf(p.b.x + randf_range(-420.0, 420.0), float(b["zl"]), float(b["zr"]))
				b["ty"] = randf_range(float(b["ceil"]) + 60.0, float(b["floor"]) - 260.0)
				if randf() < 0.18 and bat_cd <= 0.0 and absf(p.b.x - float(b["x"])) < 900.0:
					bat_cd = 0.5
					Sfx.play("bat", 0.25, randf_range(0.9, 1.25))
			if absf(p.b.x - float(b["x"])) > 1500.0:
				b["st"] = "home"
		else:
			tx = float(b["hx"])
			ty = float(b["hy"])
			if Vector2(float(b["x"]) - tx, float(b["y"]) - ty).length() < 14.0:
				b["st"] = "hang"
				b["x"] = b["hx"]
				b["y"] = b["hy"]
				b["vx"] = 0.0
				b["vy"] = 0.0
				continue
		var want := Vector2(tx - float(b["x"]), ty - float(b["y"]))
		var wl := maxf(want.length(), 1.0)
		var sp := 300.0 if st == "fly" else 240.0
		var wob := Vector2(sin(t * 7.0 + float(b["ph"])), cos(t * 9.0 + float(b["ph"]) * 1.3)) * 90.0     # volo a scatti, tipico dei pipistrelli
		var vel := Vector2(float(b["vx"]), float(b["vy"]))
		vel = vel.lerp(want / wl * sp + wob, minf(1.0, dt * 3.0))
		b["vx"] = vel.x
		b["vy"] = vel.y
		b["x"] = clampf(float(b["x"]) + vel.x * dt, float(b["zl"]), float(b["zr"]))
		b["y"] = clampf(float(b["y"]) + vel.y * dt, float(b["ceil"]), float(b["floor"]) - 120.0)

func _tick_flakes(dt: float) -> void:
	var r := _view_rect(140.0)
	var cw := g.wind_at(g.cam_pos)
	for i in flakes.size():
		var f: Dictionary = flakes[i]
		var pos: Vector2 = f["p"]
		var ph: float = f["ph"]
		pos.x += (cw.x * 0.5 + sin(t * 0.9 + ph) * 16.0) * dt
		pos.y += float(f["vy"]) * dt + sin(t * 1.3 + ph * 1.7) * 6.0 * dt
		f["p"] = pos
		if not r.has_point(pos):
			flakes[i] = _new_flake(false) if absf(pos.y - g.cam_pos.y) > r.size.y * 0.5 - 20.0 else _new_flake(true)

func _draw_back() -> void:
	var v := _view_rect(80.0)
	for c in crows:
		if v.has_point(Vector2(float(c["x"]), float(c["y"]))):
			FaunaArt.crow(back, c)
	for b in bats:
		if v.has_point(Vector2(float(b["x"]), float(b["y"]))):
			FaunaArt.bat(back, b)

func _draw_front() -> void:
	for f in flakes:
		FaunaArt.flake(front, f, t)
