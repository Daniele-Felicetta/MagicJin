class_name Interact
extends Node2D
# Base degli oggetti usabili della discesa: luce, bagliore, un disegno che non si scurisce con il buio (unlit)
# e il tasto E (o F) quando la strega e' abbastanza vicina.

var g: Game
var used := false
var t := randf() * 6.0
var reach := 96.0
var offer_t := -1.0            # dopo l'uso, la scelta si apre con un attimo di ritardo
var light: PointLight2D
var glow: Node2D               # additivo: bagliori
var unlit: Node2D              # normale ma non illuminato: icone e prezzi
var unlit_z := 1               # sopra l'oggetto; le bancarelle lo alzano sopra i bagliori dei props
var light_col := Color(0.7, 0.55, 1.0)
var light_e := 0.9

static var _unlit_mat: CanvasItemMaterial = null

func setup(game: Game, pos: Vector2, params: Dictionary) -> void:
	g = game
	position = pos
	z_index = Cfg.Z_PROP
	_init_params(params)
	light = PointLight2D.new()
	light.texture = U.light_tex()
	light.height = 110.0
	light.position = Vector2(0.0, -80.0)
	light.texture_scale = 2.4
	light.color = light_col
	light.energy = light_e
	add_child(light)
	if _unlit_mat == null:
		_unlit_mat = CanvasItemMaterial.new()
		_unlit_mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	unlit = Node2D.new()
	unlit.material = _unlit_mat
	unlit.z_index = unlit_z
	unlit.draw.connect(_draw_unlit)
	add_child(unlit)
	glow = Node2D.new()
	glow.material = U.add_mat()
	glow.z_index = 1
	glow.draw.connect(_draw_glow)
	add_child(glow)

# ---------- da ridefinire ----------
func _init_params(_params: Dictionary) -> void:
	pass

func label() -> String:
	return "Usa"

func info() -> String:
	return ""

func use() -> void:
	pass

func offer() -> void:
	pass

func _draw_unlit() -> void:
	pass

func _draw_glow() -> void:
	pass

# ---------- comune ----------
func can_use() -> bool:
	return not used

func in_reach(p: Witch) -> bool:
	return absf(p.b.x - position.x) < reach and absf(p.b.y - position.y) < 120.0

func tick(dt: float) -> void:
	t += dt
	if offer_t > 0.0:
		offer_t -= dt
		if offer_t <= 0.0:
			if g.state == "play" and not g.player.dead:
				offer()
			else:
				offer_t = 0.15              # c'e' gia' un'altra scelta aperta: si riprova subito dopo
	light.energy = light_e * (0.35 if used else 1.0) * (0.94 + 0.06 * sin(t * 7.0))
	Redraw.req(self)
	Redraw.req(unlit)
	Redraw.req(glow)

# alone morbido sul canvas additivo
func halo(c: Vector2, r: float, col: Color) -> void:
	glow.draw_texture_rect(U.glow_tex(), Rect2(c.x - r, c.y - r, r * 2.0, r * 2.0), false, col)
