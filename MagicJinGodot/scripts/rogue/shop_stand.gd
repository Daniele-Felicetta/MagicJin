class_name ShopStand
extends Interact
# Un banco della Bancarella del Becchino: una reliquia, un cuore o un arcano in cambio di ossa.

var what := "relic"
var item := ""
var price := 0

func _init_params(params: Dictionary) -> void:
	what = String(params.get("what", "relic"))
	reach = 72.0
	unlit_z = Cfg.Z_PROJ + 1 - Cfg.Z_PROP       # il prezzo si legge anche accanto alle candele
	match what:
		"relic":
			item = Items.random(g, [50.0, 38.0, 6.0, 6.0], _offered())
			if item == "":
				used = true
			else:
				price = Items.price(g, item)
		"heart":
			item = "heart"
			price = roundi(25.0 * g.run.price_mul())
		"arcano":
			item = Arcana.random(g.run.rng, g.run.arcano if g.run.arcano_lvl >= 3 else "")
			price = roundi(90.0 * g.run.price_mul())
	light_col = _color()
	light_e = 0.85

# le reliquie gia' sugli altri banchi, per non mettere doppioni
func _offered() -> Array:
	var out: Array = []
	for it in g.interactables:
		if it is ShopStand and it.what == "relic":
			out.append(it.item)
	return out

func _color() -> Color:
	if item == "":
		return Color(0.6, 0.55, 0.7)
	match what:
		"relic":
			return Items.color(item)
		"arcano":
			return Arcana.COLOR[item]
	return Color(1.0, 0.3, 0.4)

func item_name() -> String:
	match what:
		"relic":
			return Items.title(item) if item != "" else ""
		"arcano":
			return String(Arcana.NAME[item]) + (" (potenziamento)" if g.run.arcano == item else "")
	return "Cuore pulsante"

func label() -> String:
	return "Compra %s  ·  %d ossa" % [item_name(), price]

func info() -> String:
	match what:
		"relic":
			return Items.desc(item).replace("\n", " ") if item != "" else ""
		"arcano":
			return String(Arcana.DESC[item]).replace("\n", " ")
	return "Recupera due cuori."

func use() -> void:
	if used:
		return
	if what == "heart" and g.player.hp >= g.player.max_hp:
		g.hud_note("Sei già in piena salute", 1.6)
		Sfx.play("ui_move", 0.7, 0.6)
		return
	if not g.run.spend(price):
		g.hud_note("Ti servono ancora %d ossa" % (price - g.run.ossa), 1.6)
		Sfx.play("ui_move", 0.8, 0.5)
		return
	used = true
	var top := position + Vector2(0.0, -108.0)
	Sfx.play("pick", 0.9, 1.3)
	Fx.I.pulse(top, 260.0, 0.4, light_col, 1.4, true)
	Fx.I.burst(top, 18, {"speed": [80.0, 360.0], "life": [0.3, 0.8], "size": [5.0, 11.0], "colors": [light_col, Color.WHITE], "grav": -80.0})
	match what:
		"relic":
			Items.give(g, item)
		"arcano":
			Arcana.learn(g, item)
		"heart":
			g.player.heal(2)
			g.hud_note("+2 vita", 1.4)

func _draw() -> void:
	var stone := Color(0.36, 0.33, 0.43)
	var dark := stone.darkened(0.5)
	var hi := stone.lightened(0.25)
	var cloth := Color(0.4, 0.12, 0.3)
	BoneArt.quad(self, Vector2(-40, 0), Vector2(40, 0), Vector2(36, -12), Vector2(-36, -12), dark)
	BoneArt.quad(self, Vector2(-28, -12), Vector2(28, -12), Vector2(25, -48), Vector2(-25, -48), stone)
	BoneArt.quad(self, Vector2(-28, -12), Vector2(-18, -12), Vector2(-16, -48), Vector2(-25, -48), dark)
	BoneArt.quad(self, Vector2(-40, -48), Vector2(40, -48), Vector2(38, -60), Vector2(-38, -60), stone)
	draw_line(Vector2(-38, -60), Vector2(38, -60), hi, 2.0)
	BoneArt.quad(self, Vector2(-30, -60), Vector2(30, -60), Vector2(30, -55), Vector2(-30, -55), cloth)
	BoneArt.tri(self, Vector2(-13, -55), Vector2(13, -55), Vector2(0, -40), cloth)

func _draw_unlit() -> void:
	if used or item == "":
		return
	var bob := sin(t * 2.2) * 4.0
	var kind := "heart" if what == "heart" else ("arcano" if what == "arcano" else "relic")
	ItemArt.draw(unlit, kind, item, Vector2(0.0, -104.0 + bob), 26.0, t, 1.0)
	var ok := g.run != null and g.run.ossa >= price
	var col := Color(1.0, 0.88, 0.5) if ok else Color(1.0, 0.5, 0.46)
	var font := UiFont.bold()
	var num := str(price)
	var tw := font.get_string_size(num, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 23).x
	var x0 := -(tw + 21.0) * 0.5
	var plate := Rect2(x0 - 8.0, -39.0, tw + 37.0, 27.0)      # targhetta scura: il prezzo si legge anche sopra le fiamme
	unlit.draw_rect(plate, Color(0.04, 0.025, 0.08, 0.9))
	unlit.draw_rect(plate, Color(HudArt.BRONZE_HI.r, HudArt.BRONZE_HI.g, HudArt.BRONZE_HI.b, 0.75), false, 1.5)
	unlit.draw_circle(Vector2(x0 + 8.0, -26.0), 8.0, Color(0.55, 0.46, 0.3))
	unlit.draw_circle(Vector2(x0 + 8.0, -26.0), 6.0, Color(0.95, 0.88, 0.66))
	HudArt.text(unlit, font, Vector2(x0 + 21.0, -18.0), num, 23, col, 0, -1.0, 5)

func _draw_glow() -> void:
	if used or item == "":
		return
	var p := 0.85 + 0.15 * sin(t * 3.0)
	halo(Vector2(0.0, -104.0), 58.0 * p, Color(light_col.r, light_col.g, light_col.b, 0.22))
	glow.draw_set_transform(Vector2(0.0, -61.0), 0.0, Vector2(1.0, 0.2))
	glow.draw_arc(Vector2.ZERO, 30.0, 0.0, TAU, 28, Color(light_col.r, light_col.g, light_col.b, 0.7 * p), 5.0)
	glow.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
