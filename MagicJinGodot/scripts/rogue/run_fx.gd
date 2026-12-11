class_name RunFx
extends RefCounted
# Effetti delle reliquie sul combattimento della discesa.

# danno inflitto dalla strega: moltiplicatori e colpi critici (arrotondamento a caso per non perdere le frazioni)
static func damage(g: Game, e: Enemy, dmg: int, o: Dictionary) -> int:
	if dmg <= 0:
		return dmg
	var v := float(dmg) * g.run.damage_mul()
	if randf() < g.run.crit_chance():
		v *= 2.0
		o["crit"] = true
		var m := e.mid()
		Fx.I.pulse(m, 150.0, 0.18, Color(1.0, 0.85, 0.3), 1.4)
		Fx.I.x.ring(m, 70.0, 0.18, Color(2.2, 1.7, 0.5, 1.0))
	var n := int(v)
	if randf() < v - float(n):
		n += 1
	return maxi(1, n)

# mantello di nebbia: ogni 20 secondi un colpo passa attraverso
static func cloak(g: Game, w: Witch) -> bool:
	if g.run == null or not g.run.has("mantello") or w.cloak_cd > 0.0:
		return false
	w.cloak_cd = 20.0
	w.inv = 0.9
	Sfx.play("dodge")
	Fx.I.pulse(w.mid(), 280.0, 0.4, Color(0.75, 0.7, 1.0), 1.5, true)
	Fx.I.burst(w.mid(), 24, {"speed": [80.0, 340.0], "life": [0.4, 0.9], "size": [14.0, 30.0], "colors": [Color(0.7, 0.68, 0.9, 0.5)], "add": false, "grav": -40.0, "drag": 2.0, "end": 2.0})
	g.hud_note("Il mantello di nebbia ha schivato il colpo")
	return true

# dopo un colpo subito: rovo di spine e clessidra incrinata
static func on_hurt(g: Game, w: Witch) -> void:
	if g.run == null:
		return
	if g.run.has("spine"):
		var m := w.mid()
		Fx.I.pulse(m, 300.0, 0.35, Color(0.9, 0.85, 0.6), 1.4, true)
		Fx.I.x.ring(m, 190.0, 0.3, Color(1.8, 1.6, 1.0, 1.0))
		Fx.I.burst(m, 22, {"speed": [260.0, 620.0], "life": [0.2, 0.5], "size": [4.0, 9.0], "colors": [Color(0.92, 0.88, 0.74)], "add": false, "grav": 900.0})
		Boons.hit_area(g, m, 190.0, 3, 0.0, true)
	if g.run.has("clessidra") and w.hp == 1:
		g.slow_t = maxf(g.slow_t, 3.0)
		g.hud_note("La clessidra rallenta il tempo", 2.0)
		Sfx.play("whisper", 0.8, 0.6)

# campana dei morti: ogni terzo scatto un rintocco
static func bell(g: Game, w: Witch) -> void:
	w.dash_count += 1
	if g.run == null or not g.run.has("campana") or w.dash_count % 3 != 0:
		return
	var m := w.mid()
	Sfx.play("clang", 0.9, 0.45)
	Fx.I.pulse(m, 420.0, 0.45, Color(0.95, 0.8, 0.45), 1.6, true)
	Fx.I.x.ring(m, 260.0, 0.4, Color(2.0, 1.6, 0.8, 1.0))
	Boons.hit_area(g, m, 260.0, 2, 0.0, true)

# brace eterna: dopo un'esplosione il terreno resta acceso
static func brace(g: Game, pos: Vector2) -> void:
	if g.run == null or not g.run.has("brace"):
		return
	var fy := g.level.floor_below(pos.x, pos.y - 10.0, 3)
	if fy > 0.0 and fy - pos.y < 130.0:
		FirePool.spawn(g, Vector2(pos.x, fy), 3.0, 64.0, true)

# ossa e cuori lasciati da un nemico
static func drop_ossa(g: Game, pos: Vector2, total: int) -> void:
	var left := total
	while left > 0:
		var v := mini(left, 3 if total < 18 else 6)
		left -= v
		var p := Pickup.new()
		p.value = v
		g.world.add_child(p)
		p.setup(g, "ossa", pos + Vector2(randf_range(-14.0, 14.0), randf_range(-20.0, 4.0)), false)
		g.pickups.append(p)
