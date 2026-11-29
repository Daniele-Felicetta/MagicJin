class_name Prop
extends Node2D
# Un elemento di scena statico: legge il tipo e disegna con PropArt.

const BAKE_SCALE := 2.0            # la texture si disegna al doppio della risoluzione: resta nitida anche a 4K
static var bake_on := true         # --nobake la spegne (per confronti)
static var draws := 0              # solo per --perf: quante volte viene ridisegnato un prop
static var _premult: CanvasItemMaterial = null

var kind := ""
var s := 0
var q := {}
var baked: Texture2D = null
var bake_rect := Rect2()

func setup(d: Dictionary) -> void:
	q = d
	kind = d["k"]
	s = d["s"]
	position = Vector2(d["x"], d["y"])
	z_index = d["z"]
	z_as_relative = false
	if bake_on and kind == "skullwall":
		_bake()

# Le pareti di teschi hanno migliaia di comandi di disegno e sono ferme: si disegnano una volta in una texture.
func _bake() -> void:
	var w := float(q["w"])
	var h := float(q["h"])
	bake_rect = Rect2(-w * 0.5 - 34.0, -h - 34.0, w + 68.0, h + 52.0)
	var vp := SubViewport.new()
	vp.size = Vector2i(ceili(bake_rect.size.x * BAKE_SCALE), ceili(bake_rect.size.y * BAKE_SCALE))
	vp.transparent_bg = true
	vp.msaa_2d = Viewport.MSAA_DISABLED
	vp.use_hdr_2d = true
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var painter := BakePainter.new()
	painter.prop = self
	vp.add_child(painter)
	add_child(vp)
	# la trasformazione si imposta solo quando il viewport e' nell'albero, altrimenti la sua tela non esiste ancora
	vp.canvas_transform = Transform2D(Vector2(BAKE_SCALE, 0.0), Vector2(0.0, BAKE_SCALE), -bake_rect.position * BAKE_SCALE)
	_finish_bake(vp)

func _finish_bake(vp: SubViewport) -> void:
	# prima il painter disegna sulla sua tela, poi il viewport si aggiorna una volta sola; finche' la texture non e' pronta
	# si vede il disegno normale, quindi nessun salto visibile
	await RenderingServer.frame_post_draw
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	if not is_inside_tree():
		return
	if _premult == null:
		_premult = CanvasItemMaterial.new()
		_premult.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	material = _premult
	baked = vp.get_texture()
	queue_redraw()

func _draw() -> void:
	draws += 1
	if baked != null:
		draw_texture_rect(baked, bake_rect, false)
		return
	paint(self)

# Il disegno vero e proprio: serve sia per il normale _draw sia per la texture preparata in anticipo.
func paint(ci: CanvasItem) -> void:
	match kind:
		"grave": PropArt.grave(ci, int(q.get("v", 0)), s)
		"tree": PropArt.dead_tree(ci, s, float(q.get("h", 360.0)))
		"fence": PropArt.fence(ci, int(q.get("n", 4)))
		"pillar": PropArt.pillar(ci, float(q["h"]), float(q.get("w", 64.0)))
		"bones": PropArt.bone_pile(ci, s)
		"skullwall": PropArt.skull_wall(ci, s, float(q["w"]), float(q["h"]))
		"spikes": PropArt.spikes(ci, int(q["n"]), s)
		"plat": PropArt.platform(ci, int(q["n"]), int(q["zone"]), s)
		"arch": PropArt.arch(ci, float(q["w"]), float(q["h"]))
		"torch": PropArt.torch(ci, true)
		"torch_stand": PropArt.torch(ci, false)
		"brazier": PropArt.brazier(ci)
		"candles": PropArt.candles(ci, s)
		"crystal": PropArt.crystal(ci, s, q["col"])
		"urn": PropArt.urn(ci)
		"chain": PropArt.chain(ci, float(q["len"]), s, bool(q.get("orn", true)))
		"banner": PropArt.banner(ci, float(q["h"]))
		"cobweb": PropArt2.cobweb(ci, float(q.get("size", 120.0)), float(q.get("flip", 1.0)))
		"niche": PropArt2.niche(ci, float(q["w"]), float(q["h"]), s)
		"coffin": PropArt2.coffin(ci, float(q.get("w", 120.0)), float(q.get("h", 52.0)), float(q.get("tilt", 0.0)))
		"ribs": PropArt2.ribs(ci, float(q["h"]), float(q["w"]), s)
		"throne": PropArt2.throne(ci)
		"chandelier": PropArt2.chandelier(ci, float(q.get("r", 90.0)))
		"lantern": PropArt2.lantern(ci)
		"lamp": PropArt2.lamp_post(ci)
