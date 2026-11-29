class_name BoonScreen
extends Control
# Scelta del dono di un altare: tre carte, con tastiera, mouse o gamepad. Il gioco resta fermo finche' non si sceglie.

const CARD_W := 430.0
const CARD_H := 580.0
const GAP := 56.0

var g: Game
var t := 0.0
var lock := 0.0                 # appena si apre, i tasti non scelgono (si potrebbe stare ancora saltando)
var offers: Array = []
var sel := 1
var rects: Array = []
var mouse_prev := Vector2(-1.0, -1.0)
var click_prev := false
var key_prev := [false, false, false]

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = View.size
	visible = false

func open(list: Array) -> void:
	offers = list
	sel = mini(1, offers.size() - 1)
	t = 0.0
	lock = 0.75
	mouse_prev = get_local_mouse_position()
	click_prev = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	for i in 3:
		key_prev[i] = Input.is_physical_key_pressed((KEY_1 + i) as Key)
	visible = true
	Sfx.play("ui_ok", 0.8)

func pick(i: int) -> void:
	if i < 0 or i >= offers.size():
		return
	var id: String = offers[i]
	visible = false
	g.resume()
	Boons.apply(g, id)

func _layout() -> void:
	var n := offers.size()
	var total := float(n) * CARD_W + float(n - 1) * GAP
	var x0 := (size.x - total) * 0.5
	var y0 := size.y * 0.5 - CARD_H * 0.5 + 40.0
	rects.clear()
	for i in n:
		rects.append(Rect2(x0 + float(i) * (CARD_W + GAP), y0, CARD_W, CARD_H))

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
	var n := offers.size()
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
	for i in mini(n, 3):
		var k := Input.is_physical_key_pressed((KEY_1 + i) as Key)
		if k and not key_prev[i] and lock <= 0.0:
			pick(i)
			return
		key_prev[i] = k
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
	if g == null or g.state != "boon" or rects.size() != offers.size():
		return
	var a := clampf(t / 0.35, 0.0, 1.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.01, 0.0, 0.03, 0.74 * a))
	var ty: float = (rects[0] as Rect2).position.y - 78.0
	HudArt.text(self, UiFont.title(), Vector2(size.x * 0.5, ty), "Un dono dell'altare", 112, Color(0.92, 0.86, 1.0, a), 1, -1.0, 12)
	HudArt.flourish(self, Vector2(size.x * 0.5, ty + 34.0), 300.0 * a, Color(0.7, 0.55, 0.92, 0.9 * a))
	for i in offers.size():
		_card(i, a)
	HudArt.text(self, UiFont.text(), Vector2(size.x - 60.0, size.y - 52.0), "←  →  scegli      INVIO  conferma      oppure  1  2  3  o un clic", 24, Color(0.62, 0.58, 0.74, a), 2, -1.0, 5)

func _card(i: int, a: float) -> void:
	var id: String = offers[i]
	var col: Color = Boons.COLOR[id]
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
	BoonArt.icon(self, id, Vector2(cx, r.position.y + 170.0), 78.0, t, al)
	HudArt.text(self, UiFont.bold(), Vector2(cx, r.position.y + 332.0), Boons.NAME[id], 44, Color(0.96, 0.92, 1.0, al), 1, -1.0, 7)
	HudArt.flourish(self, Vector2(cx, r.position.y + 356.0), 110.0, Color(col.r, col.g, col.b, 0.8 * al))
	var lines := String(Boons.DESC[id]).split("\n")
	for j in lines.size():
		HudArt.text(self, UiFont.text(), Vector2(cx, r.position.y + 404.0 + float(j) * 40.0), lines[j], 29, Color(0.84, 0.8, 0.92, al), 1, -1.0, 5)
	HudArt.text(self, UiFont.bold(), Vector2(cx, r.end.y - 26.0), "[ %d ]" % (i + 1), 28, Color(col.r, col.g, col.b, al * (1.0 if on else 0.6)), 1, -1.0, 5)
