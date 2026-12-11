class_name Hud
extends Control
# Interfaccia di gioco: cuori, ampolla di anima, sigilli degli incantesimi e dello scatto, punti, combo, reliquie,
# barra del boss, titoli, epitaffi e suggerimenti. Si adatta alla forma dello schermo (View.size).

const BONE := Color(0.88, 0.83, 0.72)
const VIOLET := Color(0.72, 0.5, 1.0)
const SOULGREEN := Color(0.5, 1.0, 0.7)

var g: Game
var t := 0.0
var hp_disp := 6.0
var mana_disp := 100.0
var boss_disp := 1.0
var hint_t := 16.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = View.size

func _process(dt: float) -> void:
	if g == null:
		return
	t += dt
	hp_disp = move_toward(hp_disp, float(g.player.hp), dt * 5.0)
	mana_disp = U.damp(mana_disp, g.player.mana, 14.0, dt)
	var bg = _big()
	if bg != null:
		boss_disp = U.damp(boss_disp, float(bg.hp) / float(bg.max_hp), 3.0, dt)
	else:
		boss_disp = 1.0
	if g.state == "play" and hint_t > 0.0:
		hint_t -= dt
	if g.focus_interact != null and g.state == "play":
		queue_redraw()                  # il cartellino segue la camera: va ridisegnato a ogni immagine
	else:
		Redraw.lazy(self)

func _draw() -> void:
	var _p := Prof.t0()
	_draw_impl()
	Prof.add("Hud", _p)

func _draw_impl() -> void:
	if g == null or g.state == "title" or g.state == "runover":
		return
	var rogue := g.run != null
	_hearts()
	if rogue and g.state == "paused":
		return                          # nella pausa della discesa parlano i pannelli ai lati
	_mana()
	_boons()
	if rogue:
		RogueHud.relics(self)
	_spells()
	if rogue:
		if g.state != "boon":               # davanti alle carte, in basso a destra ci sono i tasti per scegliere
			RogueHud.arcano(self)
		RogueHud.panel_right(self)
	else:
		_score()
	_boss()
	_banner()
	_lore()
	_note()
	if rogue:
		RogueHud.prompt(self)
		RogueHud.hints(self)
	else:
		_hint()

func _hearts() -> void:
	var p := g.player
	for i in p.max_hp:
		var c := Vector2(76.0 + float(i) * 60.0, 68.0)
		if p.hp > i:
			var beat := 1.0
			if p.hp <= 2:
				beat += 0.1 * pow(maxf(sin(t * 8.0), 0.0), 3.0)
			HudArt.heart(self, c, 25.0 * beat, Color(1.0, 0.22, 0.3), Color(0.5, 0.04, 0.1))
		else:
			var k := clampf(hp_disp - float(i), 0.0, 1.0)
			if k > 0.01:
				HudArt.heart(self, c, 25.0 * (0.6 + 0.4 * k), Color(1.0, 0.85, 0.85, k), Color(0.9, 0.3, 0.35, k))
			else:
				HudArt.heart_empty(self, c, 25.0)

func _mana() -> void:
	var f := mana_disp / g.player.max_mana
	HudArt.vial(self, Rect2(64.0, 118.0, 330.0, 22.0), f, t, Color(0.3, 0.08, 0.7), Color(0.78, 0.5, 1.0))
	HudArt.text(self, UiFont.text(), Vector2(64.0, 176.0), "ANIMA", 22, Color(0.72, 0.62, 0.9), 0, -1.0, 4)
	HudArt.text(self, UiFont.text(), Vector2(394.0, 176.0), "%d" % roundi(g.player.mana), 22, Color(0.72, 0.62, 0.9), 2, 0.0, 4)

# i doni scelti agli altari: una fila di medaglioni sotto l'anima
func _boons() -> void:
	for i in g.boons.size():
		var c := Vector2(86.0 + float(i) * 50.0, 232.0)
		draw_circle(c, 23.0, HudArt.BRONZE)
		draw_circle(c, 20.0, Color(0.04, 0.03, 0.06))
		BoonArt.icon(self, g.boons[i], c, 15.0, t)
		draw_arc(c, 22.0, 0.0, TAU, 24, HudArt.BRONZE_HI, 1.4)

func _spells() -> void:
	var p := g.player
	var y := size.y - 118.0
	var cf := clampf(p.cd_fire / Cfg.FIRE_CD, 0.0, 1.0)
	var ca := clampf(p.cd_arcane / Cfg.ARCANE_CD, 0.0, 1.0)
	var cs := clampf(p.cd_soul / Cfg.SOUL_CD, 0.0, 1.0)
	var cd := clampf(p.dash_cd / Cfg.DASH_CD, 0.0, 1.0)
	HudArt.sigil(self, Vector2(110.0, y), 44.0, Color(1.0, 0.55, 0.2), 0, cf, p.mana >= Cfg.FIRE_MANA, t, 0.0)
	HudArt.sigil(self, Vector2(236.0, y), 44.0, VIOLET, 1, ca, p.mana >= Cfg.ARCANE_MANA, t, p.charge if p.charging else 0.0)
	HudArt.sigil(self, Vector2(362.0, y), 44.0, SOULGREEN, 2, cs, p.mana >= p.soul_cost(), t, 0.0)
	var cr := clampf(p.cd_raise / Cfg.RAISE_CD, 0.0, 1.0)
	var near := Minions.nearest_remains(g, p) != null
	HudArt.sigil(self, Vector2(488.0, y), 44.0, Color(0.4, 1.0, 0.85), 4, cr, p.mana >= Cfg.RAISE_MANA, t, 0.0, near)
	HudArt.sigil(self, Vector2(604.0, y + 8.0), 34.0, Color(0.7, 0.6, 1.0), 3, cd, true, t, 0.0)
	for i in g.minions.size():                                 # un cerchietto per ogni servo vivo
		HudArt.pip(self, Vector2(488.0 - float(g.minions.size() - 1) * 11.0 + float(i) * 22.0, y - 62.0), clampf(g.minions[i].life / 4.0, 0.25, 1.0))
	var f := UiFont.bold()
	var keys := ["J", "K", "L", "E"]
	var names := ["fiamma", "energia", "anime", "risveglio"]
	var cols := [Color(1.0, 0.7, 0.4, 0.85), Color(0.78, 0.62, 1.0, 0.85), Color(0.6, 1.0, 0.78, 0.85), Color(0.55, 1.0, 0.9, 0.9 if near else 0.6)]
	for i in 4:
		var x := 110.0 + 126.0 * float(i)
		HudArt.text(self, f, Vector2(x, y + 76.0), keys[i], 28, BONE, 1, 0.0, 5)
		HudArt.text(self, UiFont.text(), Vector2(x, y + 102.0), names[i], 21, cols[i], 1, 0.0, 4)
	HudArt.text(self, f, Vector2(604.0, y + 76.0), "MAIUSC", 20, BONE, 1, 0.0, 5)
	HudArt.text(self, UiFont.text(), Vector2(604.0, y + 102.0), "scatto", 21, Color(0.78, 0.74, 1.0, 0.85), 1, 0.0, 4)

func _score() -> void:
	var f := UiFont.text()
	var x := size.x - 60.0
	HudArt.text(self, f, Vector2(x, 52.0), "PUNTI", 22, Color(0.7, 0.62, 0.85), 2, 0.0, 4)
	HudArt.text(self, UiFont.bold(), Vector2(x, 104.0), "%06d" % g.score, 52, BONE, 2, 0.0, 7)
	HudArt.text(self, f, Vector2(x, 146.0), "scheletri  %d" % g.kills, 26, Color(0.72, 0.68, 0.6), 2, 0.0, 5)
	var rc := Color(0.62, 1.0, 0.8) if g.relics >= g.relics_total and g.relics_total > 0 else Color(0.7, 0.86, 0.82)
	HudArt.text(self, f, Vector2(x, 180.0), "reliquie  %d / %d" % [g.relics, g.relics_total], 26, rc, 2, 0.0, 5)
	var gx := x - f.get_string_size("reliquie  %d / %d" % [g.relics, g.relics_total], 0, -1.0, 26).x - 26.0
	draw_colored_polygon(PackedVector2Array([Vector2(gx, 160.0), Vector2(gx + 9.0, 171.0), Vector2(gx, 182.0), Vector2(gx - 9.0, 171.0)]), Color(0.5, 1.0, 0.8, 0.9))
	combo_panel(x, 252.0)

# moltiplicatore e durata della serie, allineati a destra in x
func combo_panel(x: float, y: float) -> void:
	if g.combo < 2:
		return
	var k := clampf(g.combo_t / 3.4, 0.0, 1.0)
	var m := g.combo_mult()
	var pulse := 1.0 + 0.06 * sin(t * 12.0) * float(m)
	HudArt.text(self, UiFont.title(), Vector2(x, y), "x%d" % m, int(64.0 * pulse), Color(1.0, 0.82, 0.4), 2, 0.0, 8)
	HudArt.text(self, UiFont.text(), Vector2(x, y + 36.0), "serie di %d" % g.combo, 24, Color(0.9, 0.78, 0.55), 2, 0.0, 5)
	draw_rect(Rect2(x - 150.0, y + 48.0, 150.0, 6.0), Color(0, 0, 0, 0.55))
	draw_rect(Rect2(x - 150.0 * k, y + 48.0, 150.0 * k, 6.0), Color(1.0, 0.78, 0.35, 0.9))

# il nemico grande che ha la barra della vita in basso: il re, oppure il Custode del Mausoleo
func _big():
	if g.boss != null and g.boss_state == 1:
		return g.boss
	if g.guardian != null and not g.guardian.dead and g.guardian.announced:
		return g.guardian
	return null

func _boss() -> void:
	var bg = _big()
	if bg == null:
		return
	var cx := size.x * 0.5
	var bw := minf(980.0, size.x - 1360.0)       # in 16:9 lascia libere le icone degli incantesimi a sinistra
	var r := Rect2(cx - bw * 0.5, size.y - 64.0, bw, 22.0)
	var frac := clampf(float(bg.hp) / float(bg.max_hp), 0.0, 1.0)
	var big: BossBase = bg as BossBase                      # null per il Custode del Mausoleo
	var rage := big != null and big.phase >= 2
	draw_rect(Rect2(r.position - Vector2(6, 6), r.size + Vector2(12, 12)), HudArt.BRONZE)
	draw_rect(Rect2(r.position - Vector2(6, 6), r.size + Vector2(12, 12)), HudArt.BRONZE_HI, false, 1.5)
	draw_rect(r, Color(0.04, 0.01, 0.02))
	draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(boss_disp, 0.0, 1.0), r.size.y)), Color(0.85, 0.75, 0.55, 0.6))
	var c1 := big.bar_col if big != null else Color(1.0, 0.2, 0.2)
	if rage:
		c1 = c1.lerp(Color(1.0, 0.22, 0.6), 0.55)
	var c0 := c1.darkened(0.52)
	var w := r.size.x * frac
	draw_primitive(PackedVector2Array([r.position, r.position + Vector2(w, 0), r.position + Vector2(w, r.size.y), r.position + Vector2(0, r.size.y)]),
		PackedColorArray([c0, c1, c1.darkened(0.3), c0.darkened(0.3)]), HudArt._uv4)
	for i in range(1, 10):
		var x := r.position.x + r.size.x * float(i) / 10.0
		draw_line(Vector2(x, r.position.y), Vector2(x, r.end.y), Color(0, 0, 0, 0.45), 2.0)
	draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 7.0), Color(1, 1, 1, 0.1))
	var title: String = big.title if big != null else "CUSTODE DEL MAUSOLEO"
	HudArt.text(self, UiFont.bold(), Vector2(cx, r.position.y - 12.0), title, 30, Color(0.95, 0.85, 0.7), 1, -1.0, 6)
	var half := UiFont.bold().get_string_size(title, 0, -1.0, 30).x * 0.5 + 40.0
	for s in [-1.0, 1.0]:                        # i teschi ai lati del nome: ai lati della barra coprirebbero i sigilli
		BoneArt.skull(self, Vector2(cx + s * half, r.position.y - 24.0), s, 0.0, 0.0)

func _banner() -> void:
	if g.banner_t <= 0.0 or g.banner_text == "":
		return
	var el := g.banner_max - g.banner_t
	var a := minf(el / 0.5, 1.0) * minf(g.banner_t / 0.9, 1.0)
	var cx := size.x * 0.5
	HudArt.text(self, UiFont.title(), Vector2(cx, 300.0), g.banner_text, 92, Color(0.92, 0.86, 0.98, a), 1, -1.0, 10)
	HudArt.flourish(self, Vector2(cx, 334.0), 260.0 * minf(el / 0.8 + 0.3, 1.0), Color(0.7, 0.55, 0.9, a * 0.8))
	if g.banner_sub != "":
		HudArt.text(self, UiFont.text(), Vector2(cx, 392.0), g.banner_sub, 36, Color(0.8, 0.74, 0.92, a * 0.92), 1, -1.0, 6)

# epitaffi: il testo compare vicino alle lapidi
func _lore() -> void:
	if g.lore_a <= 0.01 or g.lore_text == "":
		return
	var a := g.lore_a
	var w := 980.0
	var f := UiFont.text()
	var lines := g.lore_text.split("\n")
	var h := 54.0 + float(lines.size()) * 38.0
	var r := Rect2((size.x - w) * 0.5, size.y * 0.22 - h * 0.5, w, h)       # in alto: non copre il campo di gioco
	MenuDraw.panel(self, r, a * 0.9)
	var y := r.position.y + 54.0
	for i in lines.size():
		var col := Color(0.92, 0.88, 0.78, a) if i > 0 else Color(0.78, 0.64, 1.0, a)
		var fs := 31 if i > 0 else 26
		HudArt.text(self, f if i > 0 else UiFont.bold(), Vector2(size.x * 0.5, y + float(i) * 38.0 - (6.0 if i == 0 else 0.0)), lines[i], fs, col, 1, -1.0, 5)

func _note() -> void:
	if g.note_t <= 0.0 or g.note_text == "":
		return
	var a := clampf(g.note_t / 0.4, 0.0, 1.0)
	HudArt.text(self, UiFont.text(), Vector2(size.x * 0.5, size.y - 196.0), g.note_text, 32, Color(0.95, 0.75, 0.8, a), 1, -1.0, 6)

func _hint() -> void:
	if hint_t <= 0.0 or g.state != "play":
		return
	var a := clampf(hint_t / 2.0, 0.0, 1.0) * 0.9
	var f := UiFont.text()
	var c := Color(0.8, 0.76, 0.9, a)
	var cx := size.x * 0.5
	HudArt.text(self, f, Vector2(cx, size.y - 268.0), "A / D  muoviti    ·    SPAZIO  salta (in aria: doppio salto, contro un muro: salto a muro)    ·    MAIUSC  Passo d'ombra", 26, c, 1, -1.0, 5)
	HudArt.text(self, f, Vector2(cx, size.y - 230.0), "J  fiamma    ·    K  energia viola (tieni premuto)    ·    L  anime erranti    ·    il mouse mira, clic sinistro / destro / centrale lanciano", 26, c, 1, -1.0, 5)
	HudArt.text(self, f, Vector2(cx, size.y - 306.0), "E  risveglia i resti di uno scheletro: combatterà per te    ·    gli altari ti offrono un dono", 26, Color(0.62, 0.95, 0.85, a), 1, -1.0, 5)
