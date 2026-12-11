class_name Screens
extends Control
# Schermate a tutto campo: titolo, pausa, impostazioni, comandi, Santuario, morte, vittoria, fine della discesa.
# Le voci sono dei Menu (tastiera, mouse, gamepad).

const BONE := Color(0.88, 0.83, 0.72)

var g: Game
var t := 0.0
var enter_t := 0.0
var prev := ""
var pages: Dictionary = {}
var stack: Array = []           # pagine aperte: l'ultima e' quella visibile
var after_title := ""           # pagina da aprire appena si torna al titolo (il Santuario dopo una discesa)
var toast_text := ""
var toast_t := 0.0
var _page_done := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = View.size

func setup(game: Game) -> void:
	g = game
	pages = MenuPages.build(g, self)
	stack = ["title"]

# ---------- pagine ----------
func open(page: String) -> void:
	stack.append(page)
	(pages[page] as Menu).reset()
	Sfx.play("ui_ok", 0.7)

func back() -> void:
	if stack.size() > 1:
		stack.pop_back()
		Sfx.play("ui_move", 0.6, 0.8)

func confirm(text: String, yes: Callable) -> void:
	var m: Menu = pages["confirm"]
	m.items.clear()
	m.sub = text
	m.add_act("No", func(): back())
	m.add_act("Sì", yes)
	m.back_cb = func(): back()
	open("confirm")

func open_after_title(page: String) -> void:
	after_title = page

func toast(text: String) -> void:
	toast_text = text
	toast_t = 2.2

# il riepilogo di fine discesa accetta i tasti solo dopo un attimo (si potrebbe stare ancora premendo)
func summary_ready() -> bool:
	return g.state == "runover" and prev == "runover" and t - enter_t > 1.4

func _top(page: String, m: Menu) -> float:
	match page:
		"title":
			return size.y * 0.5
		"pause", "pause_run":
			return size.y * 0.41
		"confirm":
			return size.y * 0.5
		"controls":
			return size.y - 120.0 - m.total_h()
		"santuario":
			return maxf(size.y * 0.5 - m.total_h() * 0.5 + 40.0, 270.0)
	return maxf(size.y * 0.5 - m.total_h() * 0.5 + 46.0, 200.0)

# posiziona le voci della pagina (serve anche prima del primo _process: Godot puo' disegnare prima)
func _arrange(page: String) -> Menu:
	var m: Menu = pages[page]
	m.arrange(size, _top(page, m))
	return m

func _process(dt: float) -> void:
	if g == null:
		return
	t += dt
	toast_t = maxf(0.0, toast_t - dt)
	var changed := g.state != prev
	if changed:
		prev = g.state
		enter_t = t
		toast_t = 0.0
		var root := "title" if g.state == "title" else ("pause_run" if g.run != null else "pause")
		stack = [root]
		(pages[root] as Menu).reset(int(g.args.get("sel", "0")) if not g.args.has("page") else 0)
		if root == "title" and after_title != "":
			stack.append(after_title)
			after_title = ""
			(pages[stack.back()] as Menu).reset()
		elif g.args.has("page") and not _page_done and g.state != "play":   # solo per le prove: --page=settings|santuario apre subito quella pagina
			_page_done = true
			stack.append(String(g.args["page"]))
			(pages[stack.back()] as Menu).reset(int(g.args.get("sel", "0")))
	if g.state == "title" or g.state == "paused":
		var m := _arrange(stack.back())
		if not changed:
			m.update(dt, get_local_mouse_position(), DisplayServer.window_is_focused())
	# durante il gioco non c'e' niente da disegnare: ridisegna solo all'uscita dallo stato precedente
	if g.state != "play" or changed:
		queue_redraw()

func _draw() -> void:
	if g == null:
		return
	match g.state:
		"title":
			_title()
		"paused":
			_paused()
		"dead":
			_dead()
		"win":
			_win()
		"runover":
			RunSummary.draw(self, clampf((t - enter_t) / 1.2, 0.0, 1.0))

# ---------- elementi comuni ----------
func _veil(a: float) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, a))

func _vignette(col: Color, a: float) -> void:
	var u := HudArt._uv4
	var edge := Color(col.r, col.g, col.b, a)
	var none := Color(col.r, col.g, col.b, 0.0)
	var w := size.x
	var h := size.y
	draw_primitive(PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, 330), Vector2(0, 330)]), PackedColorArray([edge, edge, none, none]), u)
	draw_primitive(PackedVector2Array([Vector2(0, h - 330.0), Vector2(w, h - 330.0), Vector2(w, h), Vector2(0, h)]), PackedColorArray([none, none, edge, edge]), u)
	draw_primitive(PackedVector2Array([Vector2(0, 0), Vector2(520, 0), Vector2(520, h), Vector2(0, h)]), PackedColorArray([edge, none, none, edge]), u)
	draw_primitive(PackedVector2Array([Vector2(w - 520.0, 0), Vector2(w, 0), Vector2(w, h), Vector2(w - 520.0, h)]), PackedColorArray([none, edge, edge, none]), u)

func _ctext(font: Font, y: float, s: String, fs: int, col: Color, outline: int = 7) -> void:
	HudArt.text(self, font, Vector2(size.x * 0.5, y), s, fs, col, 1, -1.0, outline)

func _glow_text(font: Font, y: float, s: String, fs: int, col: Color, glow: Color, a: float) -> void:
	var cx := size.x * 0.5
	var sw := font.get_string_size(s, 0, -1.0, fs).x
	for i in 12:
		var ang := TAU * float(i) / 12.0
		draw_string(font, Vector2(cx - sw * 0.5 + cos(ang) * 7.0, y + sin(ang) * 7.0), s, 0, -1.0, fs, Color(glow.r, glow.g, glow.b, 0.06 * a))
	_ctext(font, y, s, fs, Color(col.r, col.g, col.b, a), 14)

func _prompt(y: float, s: String) -> void:
	var a := 0.55 + 0.45 * sin(t * 3.2)
	_ctext(UiFont.bold(), y, s, 42, Color(0.95, 0.9, 0.8, a))

# pagina secondaria (impostazioni, comandi, Santuario, conferma) sopra titolo o pausa
func _page(page: String) -> void:
	var m := _arrange(page)
	var a := minf((t - enter_t) / 0.35, 1.0)
	_veil(0.82)
	_vignette(Color(0.0, 0.0, 0.03), 0.6)
	var top: float = _top(page, m)
	match page:
		"santuario":
			SantuarioPage.header(self, top)
			MenuDraw.panel(self, Rect2((size.x - m.width) * 0.5 - 44.0, top - 24.0, m.width + 88.0, m.total_h() + 44.0))
			if toast_t > 0.0:
				_ctext(UiFont.bold(), top + m.total_h() + 110.0, toast_text, 30, Color(0.95, 0.86, 0.62, minf(toast_t, 1.0)), 6)
		"settings", "stile":
			_ctext(UiFont.title(), top - 96.0, m.title, 100, Color(0.9, 0.85, 1.0), 12)
			MenuDraw.panel(self, Rect2((size.x - m.width) * 0.5 - 44.0, top - 28.0, m.width + 88.0, m.total_h() + 56.0))
		"controls":
			_ctext(UiFont.title(), 150.0, m.title, 100, Color(0.9, 0.85, 1.0), 12)
			MenuDraw.lines(self, m, size, 205.0)
		"confirm":
			_ctext(UiFont.title(), top - 150.0, "Sicura?", 100, Color(0.9, 0.85, 1.0), 12)
			_ctext(UiFont.text(), top - 70.0, m.sub, 44, Color(0.88, 0.84, 0.95), 7)
	MenuDraw.items(self, m, size, t, a)
	MenuDraw.footer(self, m, size)

# ---------- schermate ----------
func _title() -> void:
	if stack.back() != "title":
		_page(stack.back())
		return
	var a := minf((t - enter_t) / 1.2, 1.0)
	_veil(0.42 * a)
	_vignette(Color(0.0, 0.0, 0.02), 0.85 * a)
	var fl := 0.94 + 0.06 * sin(t * 9.0) * sin(t * 2.3)
	_glow_text(UiFont.title(), size.y * 0.27, "MagicJin", 230, Color(0.9, 0.84, 1.0), Color(0.6, 0.35, 1.0), a * fl)
	HudArt.flourish(self, Vector2(size.x * 0.5, size.y * 0.348), 330.0 * a, Color(0.7, 0.55, 0.92, 0.9 * a))
	_ctext(UiFont.text(), size.y * 0.415, "la strega spettrale", 54, Color(0.76, 0.68, 0.9, a), 8)
	var tm_menu := _arrange("title")
	MenuDraw.items(self, tm_menu, size, t, a)
	var hint := String(tm_menu.items[tm_menu.sel].get("h", "")) if tm_menu.sel < tm_menu.items.size() else ""
	if hint != "":
		_ctext(UiFont.text(), tm_menu.end_y() + 40.0, hint, 26, Color(0.8, 0.74, 0.94, 0.92 * a), 5)
	if Meta.runs > 0 or Meta.cenere > 0:
		var d := "La discesa   cenere %d   ·   discese %d   ·   vittorie %d" % [Meta.cenere, Meta.runs, Meta.wins]
		if Meta.best_score > 0:
			d += "   ·   record %06d" % Meta.best_score
		_ctext(UiFont.text(), size.y - 100.0, d, 24, Color(0.78, 0.72, 0.9, 0.9 * a), 5)
	if Settings.best_score > 0:
		var tm := int(Settings.best_time)
		var rec := "Avventura   record %06d punti   ·   reliquie %d" % [Settings.best_score, Settings.best_relics]
		if Settings.best_time > 0.0:
			rec += "   ·   %02d:%02d" % [tm / 60, tm % 60]
		_ctext(UiFont.text(), size.y - 68.0, rec, 24, Color(0.74, 0.68, 0.6, 0.9 * a), 5)
	_ctext(UiFont.text(), size.y - 30.0, "↑ ↓ scegli     INVIO conferma     F11 schermo intero", 21, Color(0.6, 0.56, 0.72, 0.8 * a), 5)

func _paused() -> void:
	var root: String = stack[0]
	if stack.back() != root:
		_page(stack.back())
		return
	_veil(0.62)
	_vignette(Color(0.0, 0.0, 0.03), 0.7)
	_ctext(UiFont.title(), size.y * 0.27, "Pausa", 170, Color(0.9, 0.85, 1.0), 12)
	HudArt.flourish(self, Vector2(size.x * 0.5, size.y * 0.315), 260.0, Color(0.7, 0.55, 0.92, 0.9))
	if g.run != null:
		_ctext(UiFont.text(), size.y * 0.362, "%s      seme %d" % [g.run.label(), g.run.seed_v], 28, Color(0.8, 0.74, 0.92), 5)
	var pm := _arrange(root)
	MenuDraw.items(self, pm, size, t)
	MenuDraw.footer(self, pm, size)
	if g.run != null:
		RunInventory.draw(self)

func _dead() -> void:
	var a := clampf((t - enter_t) / 1.3, 0.0, 1.0)
	_veil(0.5 * a)
	_vignette(Color(0.3, 0.0, 0.03), 0.95 * a)
	_glow_text(UiFont.title(), size.y * 0.435, "Sei morta", 190, Color(0.85, 0.12, 0.16), Color(1.0, 0.1, 0.1), a)
	_ctext(UiFont.text(), size.y * 0.52, "Le ossa reclamano un'altra anima...", 46, Color(0.82, 0.72, 0.72, a), 7)
	_ctext(UiFont.text(), size.y * 0.58, "punti  %d      scheletri  %d      reliquie  %d / %d" % [g.score, g.kills, g.relics, g.relics_total], 34, Color(0.75, 0.7, 0.7, a), 6)
	if a >= 0.95:
		_prompt(size.y * 0.69, "INVIO  —  riprova dall'ultimo altare")

func _win() -> void:
	var a := clampf((t - enter_t) / 1.4, 0.0, 1.0)
	_veil(0.55 * a)
	_vignette(Color(0.03, 0.0, 0.08), 0.9 * a)
	_glow_text(UiFont.title(), size.y * 0.30, "Vittoria", 200, Color(0.95, 0.9, 1.0), Color(0.6, 1.0, 0.7), a)
	HudArt.flourish(self, Vector2(size.x * 0.5, size.y * 0.345), 300.0 * a, Color(0.6, 1.0, 0.75, 0.9 * a))
	_ctext(UiFont.text(), size.y * 0.405, "Il Re delle Ossa è tornato polvere.", 50, Color(0.85, 0.82, 0.95, a), 8)
	var tm := int(g.play_time)
	var f := UiFont.text()
	var c := Color(0.82, 0.78, 0.9, a)
	_ctext(f, size.y * 0.48, "tempo  %02d:%02d      scheletri distrutti  %d      cadute  %d" % [tm / 60, tm % 60, g.kills, g.deaths], 38, c, 6)
	_ctext(f, size.y * 0.53, "reliquie  %d / %d      schivate perfette  %d      combo massima  %d" % [g.relics, g.relics_total, g.dodges, g.combo_max], 38, c, 6)
	_ctext(UiFont.bold(), size.y * 0.61, "PUNTI  %d" % g.score, 60, Color(0.95, 0.88, 0.7, a), 8)
	_ctext(UiFont.title(), size.y * 0.70, g.rank_name(), 84, Color(0.78, 1.0, 0.82, a), 10)
	if g.new_record:
		_ctext(UiFont.bold(), size.y * 0.745, "Nuovo record!", 38, Color(1.0, 0.82, 0.4, a * (0.7 + 0.3 * sin(t * 5.0))), 6)
	if a >= 0.95:
		_prompt(size.y * 0.84, "INVIO  —  torna al titolo")
