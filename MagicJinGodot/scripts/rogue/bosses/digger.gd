class_name Digger
extends BossBase
# Il Becchino: colpi di pala, schianti che fanno eruttare le tombe, lapidi lanciate ad arco, e la fossa: si sotterra e
# risale sotto i piedi della strega. Sotto meta' vita le tombe si spalancano: servi, fuoco spettrale e doppio scavo.

const SINK := 240.0
const TOUCH := ["walk", "recover", "shovel_wind", "slam_wind", "throw_wind", "summon_wind", "roar"]

var clip_mat: ShaderMaterial
var sink := 0.0                # 0 = fuori terra, 1 = sepolto
var dig_x := 0.0               # dove si muove sottoterra
var again := 0                 # scavi di fila ancora da fare
var swung := false
var swung_m := false

func setup(game: Game, feet: Vector2) -> void:
	kind = "digger"
	boss_init(game, feet, 92.0, 196.0, 110.0)
	title = "IL BECCHINO"
	subtitle = "L'ultima fossa è la tua."
	bar_col = Color(0.68, 0.84, 0.18)
	chase_speed = 150.0
	rise = 1.6
	rise_max = 1.6
	go("walk", 0.0)
	view = SkelView.new()
	clip_mat = ShaderMaterial.new()
	clip_mat.shader = load("res://shaders/clip_y.gdshader")
	view.material = clip_mat
	add_child(view)
	view.build(self, "digger", 1.75)
	_bury(1.0)
	fire_light.texture_scale = 4.4
	Sfx.play("roar", 0.9, 0.8)
	Fx.I.shake(20.0, 1.2)

func pose_state() -> String:
	match state:
		"shovel_wind", "slam_wind", "dig":
			return "windup"
		"shovel", "slam":
			return "attack"
		"throw_wind", "summon_wind", "roar":
			return "windup2"
		"walk":
			return "chase" if absf(b.vx) > 8.0 else "idle"
	return "idle"

func underground() -> bool:
	return state == "under" or state == "warn"

# quanto e' affondato nel terreno (la parte sotto il pavimento non si vede)
func _bury(k: float) -> void:
	sink = k
	view.position.y = k * SINK
	clip_mat.set_shader_parameter("clip_y", b.y + 4.0 if k > 0.001 else 1.0e9)
	view.visible = k < 0.999
	view.glow.visible = k < 0.35

func _dirt(dt: float, x: float, wide: float) -> void:
	if randf() < dt * 40.0:
		Fx.I.burst(Vector2(x + randf_range(-wide, wide), floor_y()), 1, {"ang": -PI / 2.0, "spread": 1.4, "speed": [80.0, 340.0], "life": [0.3, 0.8], "size": [8.0, 20.0], "colors": [Color(0.3, 0.22, 0.14, 0.85), Color(0.45, 0.36, 0.24, 0.8)], "add": false, "grav": 1100.0})

func tick(dt: float) -> void:
	t += dt
	flash = maxf(0.0, flash - dt)
	if rise > 0.0:
		rise -= dt
		_bury(clampf(rise / rise_max, 0.0, 1.0))
		_dirt(dt * 2.0, b.x, 66.0)
		view.tick_view(dt)
		return
	tick_burn(dt)
	if dead:
		return
	if enter_phase(2, 0.5, "Le fosse si spalancano!"):
		_surface()
		go("roar", 1.2)
	state_t -= dt
	atk_cd -= dt
	if g.args.has("noai"):
		b.vx = 0.0
	else:
		_think(dt)
	if not underground():
		b.vy = minf(b.vy + 3920.0 * dt, 1680.0)
		g.level.move_body(b, dt)
	position = Vector2(b.x, b.y)
	_bury(sink)
	fire_light.visible = not underground()
	if state in TOUCH:
		contact(1)
	view.tick_view(dt)

func _surface() -> void:
	if underground():
		b.y = floor_y()
	sink = 0.0
	again = 0
	untargetable = false
	invuln = false

func _think(dt: float) -> void:
	var p := g.player
	var dx := p.b.x - b.x
	var adx := absf(dx)
	var fast := phase >= 2
	match state:
		"walk":
			face = 1 if dx > 0.0 else -1
			b.vx = face * chase_speed * (1.4 if fast else 1.0) if adx > 140.0 else 0.0
			if atk_cd <= 0.0 and not p.dead:
				_next(adx)
		"roar":
			b.vx = 0.0
			if state_t <= 0.0:
				_summon()
				go("walk", 0.0)
		"shovel_wind":
			b.vx = 0.0
			if state_t <= 0.0:
				go("shovel", 0.24)
				swung = false
				swung_m = false
				b.vx = face * 340.0
				Sfx.play("swing", 0.9, 0.65)
		"shovel":
			b.vx = U.approach(b.vx, 0.0, 1500.0 * dt)
			_shovel_hit()
			if state_t <= 0.0:
				_rest(0.65)
		"slam_wind":
			b.vx = 0.0
			if state_t <= 0.0:
				go("slam", 0.16)
				_slam()
		"slam":
			b.vx = 0.0
			if state_t <= 0.0:
				_rest(0.9)
		"throw_wind":
			b.vx = 0.0
			face = 1 if dx > 0.0 else -1
			if state_t <= 0.0:
				_throw()
				_rest(0.6)
		"summon_wind":
			b.vx = 0.0
			if state_t <= 0.0:
				_summon()
				_rest(0.5)
		"dig":
			b.vx = 0.0
			sink = 1.0 - clampf(state_t / state_max, 0.0, 1.0)
			_dirt(dt * 1.6, b.x, 70.0)
			if sink > 0.45:
				untargetable = true
				invuln = true
			if state_t <= 0.0:
				sink = 1.0
				dig_x = b.x
				b.y = floor_y()
				go("under", 0.95 if fast else 1.35)
		"under":                                    # un cumulo di terra corre verso la strega
			dig_x = move_toward(dig_x, clamp_x(p.b.x, 70.0), (660.0 if fast else 520.0) * dt)
			b.x = dig_x
			_dirt(dt * 1.5, dig_x, 34.0)
			if state_t <= 0.0:
				dig_x = clamp_x(p.b.x, 70.0)
				b.x = dig_x
				Eruption.spawn(g, Vector2(dig_x, floor_y()), 0.0, 190.0)
				go("warn", Eruption.WARN)
		"warn":
			_dirt(dt * 2.0, b.x, 50.0)
			if state_t <= 0.0:
				_emerge()
		"emerge":
			b.vx = 0.0
			sink = clampf(state_t / state_max, 0.0, 1.0)
			if sink < 0.55:
				untargetable = false
				invuln = false
			if state_t <= 0.0:
				sink = 0.0
				if again > 0:
					again -= 1
					go("dig", 0.45)
				else:
					_rest(1.25)
		_:
			b.vx = 0.0
			if state_t <= 0.0:
				go("walk", 0.0)

func _next(adx: float) -> void:
	var fast := phase >= 2
	var cycle: Array = ["dig", "throw", "slam", "summon", "dig", "throw"] if fast else ["throw", "slam", "dig", "summon", "throw", "slam", "dig"]
	var a: String = cycle[pattern % cycle.size()]
	if adx < 175.0 and a != "dig" and randf() < 0.75:
		a = "shovel"
	else:
		pattern += 1
	if a == "summon" and summoned_alive() >= 2:
		a = "slam"
	match a:
		"shovel":
			go("shovel_wind", 0.45 if fast else 0.6)
		"throw":
			go("throw_wind", 0.55 if fast else 0.75)
		"slam":
			go("slam_wind", 0.6 if fast else 0.8)
		"summon":
			go("summon_wind", 0.9)
			Sfx.play("summon")
		_:
			again = 1 if fast else 0
			go("dig", 0.6)
			Sfx.play("scrape", 0.9, 0.7)

func _rest(tm: float) -> void:
	var fast := phase >= 2
	atk_cd = (randf_range(0.35, 0.8) if fast else randf_range(0.8, 1.3)) * Settings.pace_mul()
	go("recover", tm * (0.75 if fast else 1.0))

func _shovel_hit() -> void:
	var hb := Rect2(b.right() - 20.0 if face > 0 else b.left() - 150.0, b.y - b.h + 30.0, 170.0, b.h - 30.0)
	var p := g.player
	if not swung and hb.intersects(p.rect()) and p.hurt(1, b.x):
		swung = true
	if not swung_m and Minions.strike(g, hb, b.x, 2):
		swung_m = true

# la pala nel terreno: le tombe eruttano a catena verso la strega (in seconda fase da entrambi i lati)
func _slam() -> void:
	Sfx.play("slam")
	Sfx.play("rockfall", 0.7)
	Fx.I.shake(24.0, 0.5)
	var hit := Vector2(b.x + face * 110.0, floor_y())
	Fx.I.pulse(hit + Vector2(0.0, -10.0), 420.0, 0.4, Color(0.7, 0.8, 0.3), 1.5, true)
	Fx.I.burst(hit, 24, {"ang": -PI / 2.0, "spread": 2.4, "speed": [160.0, 620.0], "life": [0.3, 0.9], "size": [8.0, 22.0], "colors": [Color(0.34, 0.25, 0.16), Color(0.5, 0.42, 0.3)], "add": false, "grav": 1400.0, "coll": true})
	var dirs: Array = [1.0, -1.0] if phase >= 2 else [float(face)]
	for d: float in dirs:
		for i in 9:
			var x := b.x + d * (125.0 + float(i) * 125.0)
			if x < arena_x0() + 40.0 or x > arena_x1() - 40.0:
				break
			Eruption.spawn(g, Vector2(x, floor_y()), 0.09 * float(i), 125.0)

# lapidi lanciate ad arco attorno alla strega
func _throw() -> void:
	var from := Vector2(b.x + face * 40.0, b.y - b.h + 30.0)
	var n := 4 if phase >= 2 else 2
	var p := g.player
	for i in n:
		var tx := p.b.x + (float(i) - float(n - 1) * 0.5) * 175.0 + randf_range(-30.0, 30.0)
		var fly := 0.85 + 0.12 * float(i)
		var vx := (tx - from.x) / fly
		var vy := (p.mid().y - from.y - 0.5 * 1250.0 * fly * fly) / fly
		BossProj.shoot(g, "stone", from, Vector2(vx, vy))
	Sfx.play("swing", 0.8, 0.55)

func _summon() -> void:
	if summoned_alive() >= 3:
		return
	var kinds: Array = ["warrior", "bomber"] if phase >= 2 else ["warrior", "warrior"]
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		var x := clamp_x(b.x + s * randf_range(230.0, 430.0), 60.0)
		summon(kinds[i], Vector2(floorf(x / 64.0) * 64.0 + 32.0, floor_y()))
	Sfx.play("summon")
	Fx.I.shake(8.0, 0.3)

func _emerge() -> void:
	b.y = floor_y()
	b.vy = 0.0
	face = 1 if g.player.b.x > b.x else -1
	position = Vector2(b.x, b.y)
	reset_physics_interpolation()
	go("emerge", 0.28)
	Sfx.play("slam")
	Sfx.play("rise", 0.8, 0.7)
	Fx.I.shake(20.0, 0.4)
	Fx.I.pulse(Vector2(b.x, b.y - 30.0), 360.0, 0.4, Color(0.7, 0.85, 0.3), 1.6, true)
	Fx.I.burst(Vector2(b.x, b.y), 28, {"ang": -PI / 2.0, "spread": 2.0, "speed": [200.0, 720.0], "life": [0.35, 1.0], "size": [8.0, 22.0], "colors": [Color(0.34, 0.25, 0.16), Color(0.5, 0.42, 0.3)], "add": false, "grav": 1500.0, "coll": true})
	if not g.player.dead and Rect2(b.x - 80.0, b.y - 190.0, 160.0, 190.0).intersects(g.player.rect()):
		g.player.hurt(2, b.x)
	if phase >= 2:
		for s: float in [-1.0, 1.0]:
			FirePool.spawn(g, Vector2(clamp_x(b.x + s * 190.0, 60.0), floor_y()), 3.6, 56.0, false, 1)
