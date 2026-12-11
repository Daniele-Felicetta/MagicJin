class_name LadyEcho
extends Enemy
# Un'eco della Dama: una copia pallida che fluttua e ogni tanto lancia un globo. Si dissolve con pochi colpi.

var look: LadyView
var home := Vector2.ZERO
var shoot_t := 1.6

func setup(game: Game, feet: Vector2) -> void:
	kind = "echo"
	init_enemy(game, feet, 56.0, 148.0)
	b.y = feet.y - 120.0
	home = Vector2(b.x, b.y)
	position = home
	hp = maxi(1, roundi(6.0 * Settings.enemy_hp_mul()))
	max_hp = hp
	score_v = 150
	bones = false
	loot_mana = 0.7
	loot_hp = 0.12
	kb_mul = 0.2
	burn_mul = 0.5
	shoot_t = randf_range(1.2, 2.2)
	look = LadyView.new()
	look.e = self
	look.echo = true
	look.scale = Vector2(0.84, 0.84)
	add_child(look)
	fire_light.texture_scale = 2.6
	go("drift", 0.0)

func tick(dt: float) -> void:
	t += dt
	flash = maxf(0.0, flash - dt)
	bar_t = maxf(0.0, bar_t - dt)
	if rise > 0.0:
		rise -= dt
		look.alpha = 1.0 - clampf(rise / rise_max, 0.0, 1.0)
		look.tick_view(dt)
		return
	look.alpha = 1.0
	tick_burn(dt)
	if dead:
		return
	var p := g.player
	face = 1 if p.b.x > b.x else -1
	var want := home + Vector2(sin(t * 1.1) * 90.0, sin(t * 1.9) * 40.0)
	b.x = U.damp(b.x, want.x, 1.5, dt)
	b.y = U.damp(b.y, want.y, 1.5, dt)
	position = Vector2(b.x, b.y)
	if not g.args.has("noai"):
		_shoot(dt)
	look.tick_view(dt)

func _shoot(dt: float) -> void:
	var p := g.player
	if state == "orbs_wind":
		state_t -= dt
		if state_t <= 0.0:
			var c := position + Vector2(0.0, -100.0)
			BossProj.shoot(g, "orb", c, (p.mid() - c).normalized() * 250.0)
			Sfx.play("whisper", 0.6, 1.6)
			go("drift", 0.0)
		return
	shoot_t -= dt
	if shoot_t <= 0.0 and not p.dead:
		shoot_t = randf_range(2.4, 3.4) * Settings.pace_mul()
		go("orbs_wind", 0.55)

func death_fx(_o: Dictionary, m: Vector2) -> void:
	look.visible = false
	Sfx.play("ghost", 0.5, 1.8)
	Fx.I.burst(m, 24, {"speed": [60.0, 360.0], "life": [0.4, 0.9], "size": [8.0, 18.0], "colors": [Color(0.7, 0.85, 1.6), Color.WHITE], "grav": -140.0, "drag": 1.5})
	Fx.I.pulse(m, 260.0, 0.4, Color(0.5, 0.65, 1.0), 1.1, true)
