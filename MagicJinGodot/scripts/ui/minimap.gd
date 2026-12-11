class_name Minimap
extends RefCounted
# La mappa del livello, in alto a destra: le stanze viste, quelle accanto ancora ignote, il tipo di ognuna
# e un puntino dove si trova la strega.

const CW := 40.0
const CH := 26.0
const GAP := 7.0

const COL := {
	"exit": Color(0.5, 1.0, 0.65),
	"shop": Color(1.0, 0.8, 0.35),
	"treasure": Color(1.0, 0.62, 0.3),
	"grimoire": Color(0.74, 0.52, 1.0),
	"fountain": Color(0.45, 0.72, 1.0),
	"altar": Color(0.55, 1.0, 0.85),
	"challenge": Color(1.0, 0.36, 0.36),
	"secret": Color(0.88, 0.6, 1.0),
	"start": Color(0.72, 0.72, 0.84),
}

# disegna con l'angolo in alto a destra in "corner"; ritorna l'altezza occupata (0 se non c'e' mappa)
static func draw(ci: CanvasItem, g: Game, corner: Vector2, t: float) -> float:
	var d := g.level.data
	if d.rooms.is_empty() or not d.rooms.any(func(room): return room["seen"]):
		return 0.0
	var w := float(d.cols) * (CW + GAP) - GAP
	var h := float(d.rows) * (CH + GAP) - GAP
	var org := corner - Vector2(w, 0.0)
	var back := Rect2(org - Vector2(12.0, 12.0), Vector2(w + 24.0, h + 24.0))
	ci.draw_rect(back, Color(0.02, 0.015, 0.05, 0.6))
	ci.draw_rect(back, Color(HudArt.BRONZE_HI.r, HudArt.BRONZE_HI.g, HudArt.BRONZE_HI.b, 0.7), false, 1.5)
	var by := {}
	for room in d.rooms:
		by[room["cell"]] = room
	# viste = true, solo intraviste (accanto a una vista) = false; la camera murata non si tradisce
	var known := {}
	for room in d.rooms:
		if not room["seen"]:
			continue
		var c: Vector2i = room["cell"]
		known[c] = true
		for dir in room["links"]:
			var n: Vector2i = c + DungeonLayout.DIRS[dir]
			if by.has(n) and not known.has(n) and by[n]["type"] != "secret":
				known[n] = false
	for c: Vector2i in known:
		if not known[c]:
			continue
		for dir in by[c]["links"]:
			var n: Vector2i = c + DungeonLayout.DIRS[dir]
			if known.has(n):
				ci.draw_line(_rect(org, c).get_center(), _rect(org, n).get_center(), Color(0.55, 0.48, 0.75, 0.75), 4.0)
	var cur := g.director.tracker.cur
	for c: Vector2i in known:
		var r := _rect(org, c)
		if not known[c]:
			ci.draw_rect(r, Color(0.12, 0.1, 0.2, 0.85))
			ci.draw_rect(r, Color(0.42, 0.38, 0.58, 0.6), false, 1.0)
			continue
		var room: Dictionary = by[c]
		var here := c == cur
		ci.draw_rect(r, Color(0.4, 0.32, 0.62) if here else Color(0.23, 0.2, 0.35))
		ci.draw_rect(r, Color(0.62, 0.56, 0.8, 0.9), false, 1.2)
		_icon(ci, String(room["type"]), r.get_center())
		if here:
			ci.draw_rect(r.grow(2.5), Color(1.0, 0.95, 0.8, 0.65 + 0.35 * sin(t * 6.0)), false, 2.0)
	if by.has(cur):                                       # il puntino della strega dentro la stanza
		var o := RoomCarver.room_origin(d, cur)
		var fx := clampf((g.player.b.x / Cfg.TILE - float(o.x)) / float(RoomCarver.CW), 0.06, 0.94)
		var fy := clampf(((g.player.b.y - 40.0) / Cfg.TILE - float(o.y)) / float(RoomCarver.CH), 0.1, 0.9)
		var p := _rect(org, cur).position + Vector2(fx * CW, fy * CH)
		ci.draw_circle(p, 4.2, Color(0.05, 0.0, 0.1))
		ci.draw_circle(p, 2.8, Color(0.95, 0.75, 1.0))
	return h + 12.0

static func _rect(org: Vector2, c: Vector2i) -> Rect2:
	return Rect2(org + Vector2(float(c.x) * (CW + GAP), float(c.y) * (CH + GAP)), Vector2(CW, CH))

static func _icon(ci: CanvasItem, type: String, c: Vector2) -> void:
	if not COL.has(type):
		return
	var col: Color = COL[type]
	var ink := Color(0.05, 0.03, 0.1)
	match type:
		"exit":
			ci.draw_arc(c, 8.0, 0.0, TAU, 20, col, 3.0)
			ci.draw_circle(c, 3.0, Color(0.85, 1.0, 0.9))
		"shop":
			ci.draw_circle(c, 7.5, col)
			ci.draw_line(c + Vector2(0.0, -4.5), c + Vector2(0.0, 4.5), ink, 2.2)
		"treasure":
			ci.draw_rect(Rect2(c.x - 9.0, c.y - 5.0, 18.0, 12.0), col)
			ci.draw_line(c + Vector2(-9.0, -1.0), c + Vector2(9.0, -1.0), ink, 1.6)
			ci.draw_rect(Rect2(c.x - 2.0, c.y - 2.5, 4.0, 5.0), ink)
		"grimoire":
			ci.draw_rect(Rect2(c.x - 9.0, c.y - 6.0, 8.0, 12.0), col)
			ci.draw_rect(Rect2(c.x + 1.0, c.y - 6.0, 8.0, 12.0), col)
		"fountain":
			ci.draw_circle(c + Vector2(0.0, 2.0), 5.5, col)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-5.0, 0.0), c + Vector2(0.0, -9.0), c + Vector2(5.0, 0.0)]), col)
		"altar":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0.0, -8.0), c + Vector2(7.0, 0.0), c + Vector2(0.0, 8.0), c + Vector2(-7.0, 0.0)]), col)
		"challenge":
			ci.draw_line(c + Vector2(-7.0, -7.0), c + Vector2(7.0, 7.0), col, 3.0)
			ci.draw_line(c + Vector2(7.0, -7.0), c + Vector2(-7.0, 7.0), col, 3.0)
		"secret":
			HudArt.text(ci, UiFont.bold(), c + Vector2(0.0, 7.0), "?", 21, col, 1, -1.0, 0)
		"start":
			ci.draw_circle(c, 3.5, col)
