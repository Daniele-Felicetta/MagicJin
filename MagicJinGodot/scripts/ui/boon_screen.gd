class_name BoonScreen
extends Control
# Schermata di scelta (doni, reliquie, grimori, premi, strade): carte con tastiera, mouse o gamepad.
# Il gioco resta fermo finche' non si sceglie. R rimescola quando la discesa lo permette.

const CARD_W := 430.0
const CARD_H := 580.0
const GAP := 56.0

var g: Game
var t := 0.0
var lock := 0.0                 # appena si apre, i tasti non scelgono (si potrebbe stare ancora saltando)
var title := ""
var cards: Array = []
var offers: Array = []          # id delle carte (per le prove)
var on_pick: Callable
var on_reroll: Callable
var sel := 1
var rects: Array = []
var mouse_prev := Vector2(-1.0, -1.0)
var click_prev := false
var key_prev := [false, false, false, false]
var r_prev := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = View.size
	visible = false

# doni dell'altare
func open(list: Array) -> void:
	Choices.open_boons(g, list)

func open_cards(p_title: String, p_cards: Array, p_pick: Callable, p_reroll: Callable = Callable()) -> void:
	title = p_title
	on_pick = p_pick
	on_reroll = p_reroll
	_set_cards(p_cards)
	lock = 0.75
	click_prev = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	for i in 4:
		key_prev[i] = Input.is_physical_key_pressed((KEY_1 + i) as Key)
	r_prev = true
	g.state = "boon"
	visible = true
	Sfx.play("ui_ok", 0.8)

func _set_cards(list: Array) -> void:
	cards = list
	offers = []
	for c in cards:
		offers.append(c["id"])
	sel = mini(1, cards.size() - 1)
	t = 0.0
	mouse_prev = get_local_mouse_position()

func pick(i: int) -> void:
	if i < 0 or i >= cards.size():
		return
	var c: Dictionary = cards[i]
	visible = false
	g.resume()
	if on_pick.is_valid():
		on_pick.call(c)

func can_reroll() -> bool:
	return on_reroll.is_valid() and g.run != null and g.run.rerolls > 0

func reroll() -> void:
	if not can_reroll():
		return
	var list: Array = on_reroll.call()
	if list.is_empty():
		return
	g.run.rerolls -= 1
	_set_cards(list)
	lock = 0.35
	Sfx.play("ui_move")

func _layout() -> void:
	var n := cards.size()
	var gap := GAP if n < 4 else 36.0
	var cw := minf(CARD_W, (size.x - 60.0 - float(n - 1) * gap) / float(maxi(n, 1)))
	var total := float(n) * cw + float(n - 1) * gap
	var x0 := (size.x - total) * 0.5
	var y0 := size.y * 0.5 - CARD_H * 0.5 + 40.0
	rects.clear()
	for i in n:
		rects.append(Rect2(x0 + float(i) * (cw + gap), y0, cw, CARD_H))

func _process(dt: float) -> void:
	if g == null:
		return
	var on := g.state == "boon"
	if visible != on:
		visible = on
	if not on:
		return
	t += dt
	lock = maxf(0.0, lock - dt)
	_layout()
	var n := cards.size()
	if n == 0:
		g.resume()
		return
	var mp := get_local_mouse_position()
	if mp.distance_to(mouse_prev) > 2.0:
		mouse_prev = mp
		for i in n:
			if (rects[i] as Rect2).has_point(mp):
				sel = i
	var click := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if click and not click_prev and lock <= 0.0:
		for i in n:
			if (rects[i] as Rect2).has_point(mp):
				pick(i)
				return
	click_prev = click
	for i in mini(n, 4):
		var k := Input.is_physical_key_pressed((KEY_1 + i) as Key)
		if k and not key_prev[i] and lock <= 0.0:
			pick(i)
			return
		key_prev[i] = k
	var rk := Input.is_physical_key_pressed(KEY_R) or Input.is_joy_button_pressed(0, JOY_BUTTON_Y)
	if rk and not r_prev and lock <= 0.0:
		reroll()
	r_prev = rk
	if lock <= 0.0 and Inp.pressed("accept"):
		pick(sel)
		return
	if Inp.pressed("left"):
		sel = (sel + n - 1) % n
		Sfx.play("ui_move", 0.6)
	if Inp.pressed("right"):
		sel = (sel + 1) % n
		Sfx.play("ui_move", 0.6)
	queue_redraw()

func _draw() -> void:
	if g == null or g.state != "boon" or rects.size() != cards.size() or cards.is_empty():
		return
	var a := clampf(t / 0.35, 0.0, 1.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.01, 0.0, 0.03, 0.74 * a))
	var ty: float = (rects[0] as Rect2).position.y - 78.0
	HudArt.text(self, UiFont.title(), Vector2(size.x * 0.5, ty), title, 104, Color(0.92, 0.86, 1.0, a), 1, -1.0, 12)
	HudArt.flourish(self, Vector2(size.x * 0.5, ty + 34.0), 300.0 * a, Color(0.7, 0.55, 0.92, 0.9 * a))
	for i in cards.size():
		_card(i, a)
	var keys := "1  2" if cards.size() == 2 else ("1  2  3" if cards.size() == 3 else "1  2  3  4")
	var foot := "←  →  scegli      INVIO  conferma      oppure  %s  o un clic" % keys
	if can_reroll():
		foot += "      R  rimescola (%d)" % g.run.rerolls
	HudArt.text(self, UiFont.text(), Vector2(size.x - 60.0, size.y - 52.0), foot, 24, Color(0.62, 0.58, 0.74, a), 2, -1.0, 5)

# testo centrato che si rimpicciolisce finche' sta nella carta
func _fit(f: Font, pos: Vector2, s: String, px: int, col: Color, width: float, outline: int) -> void:
	var sz := px
	while sz > 16 and f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > width:
		sz -= 2
	HudArt.text(self, f, pos, s, sz, col, 1, -1.0, outline)

func _card(i: int, a: float) -> void:
	var c: Dictionary = cards[i]
	var col: Color = c["color"]
	var on := i == sel
	var k := clampf((t - float(i) * 0.08) / 0.4, 0.0, 1.0)         # le carte entrano una dopo l'altra
	var r: Rect2 = rects[i]
	r.position.y += (1.0 - k) * 60.0 - (14.0 if on else 0.0)
	var al := a * k
	if on:
		draw_texture_rect(U.glow_tex(), r.grow(90.0), false, Color(col.r, col.g, col.b, 0.2 * al))
	MenuDraw.panel(self, r, al * 0.97)
	if on:
		draw_rect(r.grow(5.0), Color(col.r, col.g, col.b, 0.9 * al), false, 3.0)
	var cx := r.position.x + r.size.x * 0.5
	var w := r.size.x - 34.0
	_fit(UiFont.text(), Vector2(cx, r.position.y + 48.0), c["tag"], 24, Color(col.r, col.g, col.b, al * 0.95), w, 4)
	ItemArt.draw(self, c["kind"], c["id"], Vector2(cx, r.position.y + 180.0), 76.0, t, al)
	_fit(UiFont.bold(), Vector2(cx, r.position.y + 332.0), c["name"], 42, Color(0.96, 0.92, 1.0, al), w, 7)
	HudArt.flourish(self, Vector2(cx, r.position.y + 356.0), 110.0, Color(col.r, col.g, col.b, 0.8 * al))
	var lines := String(c["desc"]).split("\n")
	for j in lines.size():
		_fit(UiFont.text(), Vector2(cx, r.position.y + 404.0 + float(j) * 40.0), lines[j], 29, Color(0.84, 0.8, 0.92, al), w, 5)
	HudArt.text(self, UiFont.bold(), Vector2(cx, r.end.y - 26.0), "[ %d ]" % (i + 1), 28, Color(col.r, col.g, col.b, al * (1.0 if on else 0.6)), 1, -1.0, 5)
