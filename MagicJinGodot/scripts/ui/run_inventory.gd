class_name RunInventory
extends RefCounted
# Nella pausa della discesa, ai lati del menu: reliquie da una parte, arcano, poteri e doni dall'altra.

const ROW := 68.0

static func draw(s: Screens) -> void:
	var g := s.g
	var r := g.run
	if r == null:
		return
	var w := minf(540.0, s.size.x * 0.5 - 430.0)
	if w < 280.0:
		return
	var relics: Array = []
	for id in r.items:
		relics.append(["relic", id, Items.title(id), Items.desc(id), Items.color(id)])
	var magic: Array = []
	if r.arcano != "":
		magic.append(["arcano", r.arcano, "%s  %s" % [Arcana.NAME[r.arcano], Arcana.ROMAN[r.arcano_lvl - 1]], Arcana.DESC[r.arcano], Arcana.COLOR[r.arcano]])
	for id in r.powers:
		magic.append(["power", id, Powers.NAME[id], Powers.DESC[id], Powers.COLOR[id]])
	for id in g.boons:
		magic.append(["boon", id, Boons.NAME[id], Boons.DESC[id], Boons.COLOR[id]])
	_column(s, Rect2(36.0, 150.0, w, s.size.y - 230.0), "Reliquie", relics, "Nessuna reliquia, per ora.")
	_column(s, Rect2(s.size.x - 36.0 - w, 150.0, w, s.size.y - 230.0), "Arcano, poteri e doni", magic, "Nulla di speciale, per ora.")

static func _column(s: Screens, area: Rect2, head: String, list: Array, empty: String) -> void:
	var rows := maxi(1, int((area.size.y - 90.0) / ROW))
	var shown := mini(list.size(), rows)
	var box := Rect2(area.position, Vector2(area.size.x, 80.0 + float(maxi(shown, 1)) * ROW))
	s.draw_rect(box, Color(0.02, 0.012, 0.05, 0.72))
	MenuDraw.panel(s, box)
	var cx := box.position.x + box.size.x * 0.5
	HudArt.text(s, UiFont.bold(), Vector2(cx, box.position.y + 46.0), head, 30, MenuDraw.GOLD, 1, -1.0, 5)
	if list.is_empty():
		HudArt.text(s, UiFont.text(), Vector2(cx, box.position.y + 114.0), empty, 21, Color(0.66, 0.6, 0.8), 1, -1.0, 4)
		return
	var y := box.position.y + 68.0
	for i in shown:
		if i == shown - 1 and list.size() > shown:
			HudArt.text(s, UiFont.text(), Vector2(cx, y + 40.0), "... e altre %d" % (list.size() - i), 22, Color(0.7, 0.64, 0.84), 1, -1.0, 4)
			break
		var e: Array = list[i]
		ItemArt.draw(s, e[0], e[1], Vector2(box.position.x + 44.0, y + 32.0), 19.0, s.t, 1.0)
		var col: Color = e[4]
		var x := box.position.x + 84.0
		HudArt.text(s, UiFont.bold(), Vector2(x, y + 22.0), e[2], 22, col, 0, -1.0, 4)
		s.draw_multiline_string(UiFont.text(), Vector2(x, y + 42.0), String(e[3]).replace("\n", " "), HORIZONTAL_ALIGNMENT_LEFT, box.size.x - 100.0, 17, 2, Color(0.82, 0.78, 0.92))
		y += ROW
