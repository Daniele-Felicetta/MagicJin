class_name RunSummary
extends RefCounted
# La schermata di fine discesa: com'e' andata, cosa si portava addosso e quanta Cenere torna al Santuario.

static func draw(s: Screens, a: float) -> void:
	var g := s.g
	var r := g.run
	if r == null:
		return
	var won := r.result == "vittoria"
	s._veil(0.72 * a)
	s._vignette(Color(0.03, 0.0, 0.1) if won else Color(0.26, 0.0, 0.04), 0.92 * a)
	var h := s.size.y
	var cx := s.size.x * 0.5
	var head := "Vittoria" if won else ("Sei caduta" if r.result == "morte" else "Discesa interrotta")
	s._glow_text(UiFont.title(), h * 0.17, head, 150, Color(0.95, 0.9, 1.0) if won else Color(0.88, 0.18, 0.22), Color(0.6, 1.0, 0.7) if won else Color(1.0, 0.1, 0.1), a)
	var line := "Il Re delle Ossa è tornato polvere. La discesa è compiuta." if won else "Ti sei fermata qui:  %s" % r.label()
	s._ctext(UiFont.text(), h * 0.235, line, 40, Color(0.86, 0.82, 0.95, a), 7)
	HudArt.flourish(s, Vector2(cx, h * 0.268), 330.0 * a, Color(0.7, 0.55, 0.92, 0.9 * a))
	var tm := int(r.time)
	var f := UiFont.text()
	var c := Color(0.82, 0.78, 0.9, a)
	s._ctext(f, h * 0.325, "tempo  %02d:%02d      nemici abbattuti  %d      campioni  %d" % [tm / 60, tm % 60, r.kills, r.elites], 34, c, 6)
	s._ctext(f, h * 0.368, "sale ripulite  %d      boss sconfitti  %d      ossa raccolte  %d" % [r.rooms_cleared, r.bosses, r.ossa_total], 34, c, 6)
	_haul(s, h * 0.475, a)
	var got := "Cenere raccolta  +%d" % r.cenere
	var fb := UiFont.bold()
	var w := fb.get_string_size(got, 0, -1.0, 54).x
	RogueHud.ash_icon(s, Vector2(cx - w * 0.5 - 38.0, h * 0.625 - 18.0), 17.0, s.t, a)
	s._ctext(fb, h * 0.625, got, 54, Color(0.84, 0.76, 0.98, a), 8)
	s._ctext(f, h * 0.67, "nel Santuario ora ce n'è  %d" % Meta.cenere, 28, Color(0.7, 0.64, 0.84, a), 5)
	s._ctext(fb, h * 0.745, "PUNTI  %d" % g.score, 54, Color(0.95, 0.88, 0.7, a), 8)
	if g.new_record:
		s._ctext(fb, h * 0.79, "Nuovo record!", 36, Color(1.0, 0.82, 0.4, a * (0.7 + 0.3 * sin(s.t * 5.0))), 6)
	if s.summary_ready():
		s._prompt(h * 0.87, "INVIO  —  al Santuario")
		s._ctext(f, h * 0.915, "ESC  —  torna al titolo", 26, Color(0.66, 0.62, 0.78, 0.9), 5)

# le icone di arcano, poteri, doni e reliquie che si avevano addosso
static func _haul(s: Screens, y: float, a: float) -> void:
	var g := s.g
	var r := g.run
	var list: Array = []
	if r.arcano != "":
		list.append(["arcano", r.arcano])
	for id in r.powers:
		list.append(["power", id])
	for id in g.boons:
		list.append(["boon", id])
	for id in r.items:
		list.append(["relic", id])
	if list.is_empty():
		s._ctext(UiFont.text(), y + 8.0, "Avevi con te solo il tuo bastone.", 28, Color(0.64, 0.58, 0.76, a), 5)
		return
	var n := list.size()
	var step := minf(86.0, (s.size.x - 160.0) / float(n))
	var rad := minf(27.0, step * 0.34)
	var x := s.size.x * 0.5 - float(n - 1) * step * 0.5
	for e: Array in list:
		var c := Vector2(x, y)
		s.draw_circle(c, rad * 1.45, Color(0.03, 0.02, 0.07, 0.85 * a))
		s.draw_arc(c, rad * 1.45, 0.0, TAU, 28, Color(HudArt.BRONZE_HI.r, HudArt.BRONZE_HI.g, HudArt.BRONZE_HI.b, a), 1.6)
		ItemArt.draw(s, e[0], e[1], c, rad, s.t, a)
		x += step
