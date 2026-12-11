class_name Settings
extends RefCounted
# Impostazioni del giocatore (menu Impostazioni). Si salvano in user://impostazioni.cfg e si applicano subito.
# Nelle prove automatiche (dev = true) il file non si legge ne' si scrive e finestra e vsync restano quelli della riga di comando.

const PATH := "user://impostazioni.cfg"
const WIN_SIZES: Array = [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440)]
const FPS_CAPS: Array = [0, 60, 100, 120, 144, 165, 240]
const QUALITY_NAMES: Array = ["Bassa", "Media", "Alta"]
const DIFF_NAMES: Array = ["Facile", "Normale", "Difficile"]

static var dev := false
static var fullscreen := false
static var win_idx := 1
static var vsync := true
static var fps_idx := 0
static var quality := 2
static var bright := 1.0
static var vol_music := 0.8
static var vol_sfx := 0.9
static var shake := 1.0
static var show_fps := false
static var hints := true
static var sketch_int := 1.0       # stile disegnato a mano: intensita' (0 = spento), poi contorni, tratteggio e tremolio
static var sketch_ink := 1.0
static var sketch_hatch := 1.0
static var sketch_wob := 1.0
static var difficulty := 1
static var best_score := 0
static var best_time := 0.0
static var best_relics := 0

# ---------- difficolta' ----------
static func enemy_hp_mul() -> float:
	return [0.7, 1.0, 1.35][difficulty]

static func mana_mul() -> float:
	return [1.35, 1.0, 0.8][difficulty]

static func pace_mul() -> float:        # attesa tra gli attacchi dei nemici
	return [1.25, 1.0, 0.8][difficulty]

static func telegraph_mul() -> float:   # tempo di avviso prima del colpo del fuciliere
	return [1.3, 1.0, 0.82][difficulty]

# ---------- file ----------
static func load_all() -> void:
	if dev:
		return
	var c := ConfigFile.new()
	if c.load(PATH) != OK:
		return
	fullscreen = bool(c.get_value("video", "schermo_intero", fullscreen))
	win_idx = clampi(int(c.get_value("video", "finestra", win_idx)), 0, WIN_SIZES.size() - 1)
	vsync = bool(c.get_value("video", "vsync", vsync))
	fps_idx = clampi(int(c.get_value("video", "limite_fps", fps_idx)), 0, FPS_CAPS.size() - 1)
	quality = clampi(int(c.get_value("video", "qualita", quality)), 0, 2)
	bright = clampf(float(c.get_value("video", "luminosita", bright)), 0.6, 1.6)
	show_fps = bool(c.get_value("video", "contatore_fps", show_fps))
	sketch_int = clampf(float(c.get_value("video", "disegno_intensita", sketch_int)), 0.0, 1.0)
	sketch_ink = clampf(float(c.get_value("video", "disegno_contorni", sketch_ink)), 0.0, 2.0)
	sketch_hatch = clampf(float(c.get_value("video", "disegno_tratteggio", sketch_hatch)), 0.0, 2.0)
	sketch_wob = clampf(float(c.get_value("video", "disegno_tremolio", sketch_wob)), 0.0, 2.0)
	vol_music = clampf(float(c.get_value("audio", "musica", vol_music)), 0.0, 1.0)
	vol_sfx = clampf(float(c.get_value("audio", "effetti", vol_sfx)), 0.0, 1.0)
	shake = clampf(float(c.get_value("gioco", "scossoni", shake)), 0.0, 1.0)
	hints = bool(c.get_value("gioco", "suggerimenti", hints))
	difficulty = clampi(int(c.get_value("gioco", "difficolta", difficulty)), 0, 2)
	best_score = int(c.get_value("record", "punti", best_score))
	best_time = float(c.get_value("record", "tempo", best_time))
	best_relics = int(c.get_value("record", "reliquie", best_relics))

static func save() -> void:
	if dev:
		return
	var c := ConfigFile.new()
	c.set_value("video", "schermo_intero", fullscreen)
	c.set_value("video", "finestra", win_idx)
	c.set_value("video", "vsync", vsync)
	c.set_value("video", "limite_fps", fps_idx)
	c.set_value("video", "qualita", quality)
	c.set_value("video", "luminosita", bright)
	c.set_value("video", "contatore_fps", show_fps)
	c.set_value("video", "disegno_intensita", sketch_int)
	c.set_value("video", "disegno_contorni", sketch_ink)
	c.set_value("video", "disegno_tratteggio", sketch_hatch)
	c.set_value("video", "disegno_tremolio", sketch_wob)
	c.set_value("audio", "musica", vol_music)
	c.set_value("audio", "effetti", vol_sfx)
	c.set_value("gioco", "scossoni", shake)
	c.set_value("gioco", "suggerimenti", hints)
	c.set_value("gioco", "difficolta", difficulty)
	c.set_value("record", "punti", best_score)
	c.set_value("record", "tempo", best_time)
	c.set_value("record", "reliquie", best_relics)
	c.save(PATH)

static func reset_defaults() -> void:
	fullscreen = false
	win_idx = 1
	vsync = true
	fps_idx = 0
	quality = 2
	bright = 1.0
	vol_music = 0.8
	vol_sfx = 0.9
	shake = 1.0
	show_fps = false
	sketch_int = 1.0
	sketch_ink = 1.0
	sketch_hatch = 1.0
	sketch_wob = 1.0
	hints = true
	difficulty = 1

# ---------- accesso dal menu: una chiave per voce, con applicazione e salvataggio ----------
static var G: Game = null

static func get_v(k: String) -> Variant:
	match k:
		"fullscreen":
			return fullscreen
		"win":
			return win_idx
		"vsync":
			return vsync
		"fps":
			return fps_idx
		"quality":
			return quality
		"bright":
			return bright
		"music":
			return vol_music
		"sfx":
			return vol_sfx
		"shake":
			return shake
		"sketch_int":
			return sketch_int
		"sketch_ink":
			return sketch_ink
		"sketch_hatch":
			return sketch_hatch
		"sketch_wob":
			return sketch_wob
		"showfps":
			return show_fps
		"hints":
			return hints
		"diff":
			return difficulty
	return null

static func set_v(k: String, v: Variant) -> void:
	match k:
		"fullscreen":
			set_fullscreen(bool(v), false)
		"win":
			win_idx = int(v)
			place_window()
		"vsync":
			vsync = bool(v)
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
		"fps":
			fps_idx = int(v)
			Engine.max_fps = FPS_CAPS[fps_idx]
		"quality":
			quality = int(v)
		"bright":
			bright = float(v)
		"music":
			vol_music = float(v)
		"sfx":
			vol_sfx = float(v)
		"shake":
			shake = float(v)
		"sketch_int":
			sketch_int = clampf(float(v), 0.0, 1.0)
		"sketch_ink":
			sketch_ink = clampf(float(v), 0.0, 2.0)
		"sketch_hatch":
			sketch_hatch = clampf(float(v), 0.0, 2.0)
		"sketch_wob":
			sketch_wob = clampf(float(v), 0.0, 2.0)
		"showfps":
			show_fps = bool(v)
		"hints":
			hints = bool(v)
		"diff":
			difficulty = int(v)
	if G != null:
		apply_game(G)
	save()

static func reset_sketch() -> void:
	sketch_int = 1.0
	sketch_ink = 1.0
	sketch_hatch = 1.0
	sketch_wob = 1.0
	if G != null:
		apply_game(G)
	save()

static func reset_all() -> void:
	reset_defaults()
	apply_window()
	if G != null:
		apply_game(G)
	save()

# ---------- applicazione ----------
static func apply_window() -> void:
	if dev:
		return
	set_fullscreen(fullscreen, false)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = FPS_CAPS[fps_idx]

static func set_fullscreen(on: bool, store: bool = true) -> void:
	fullscreen = on
	if on:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		place_window()
	if store:
		save()

# dimensione scelta per la finestra (ridotta se lo schermo e' piu' piccolo), centrata sullo schermo corrente
static func place_window() -> void:
	if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
		return
	var scr := DisplayServer.window_get_current_screen()
	var ss := DisplayServer.screen_get_size(scr)
	var sp := DisplayServer.screen_get_position(scr)
	var want: Vector2i = WIN_SIZES[win_idx]
	var sz := Vector2i(mini(want.x, ss.x - 40), mini(want.y, ss.y - 80))
	DisplayServer.window_set_size(sz)
	DisplayServer.window_set_position(sp + (ss - sz) / 2)

static func apply_audio() -> void:
	Sfx.set_volumes(vol_music, vol_sfx)

# qualita' grafica: 0 bassa (niente antialiasing, bagliore e ombre), 1 media (2x), 2 alta (4x)
static func apply_game(g: Game) -> void:
	g.get_viewport().msaa_2d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][quality]
	if g.env != null:
		g.env.glow_enabled = quality > 0
	if g.props != null:
		g.props.set_shadows(quality > 0 and not g.args.has("noshadow"))
	if g.post_mat != null:
		g.post_mat.set_shader_parameter("bright", bright)
		g.post_mat.set_shader_parameter("sketch", 0.0 if g.args.has("nosketch") else float(g.args.get("sk_int", sketch_int)))
		g.post_mat.set_shader_parameter("sketch_ink", float(g.args.get("sk_ink", sketch_ink)))
		g.post_mat.set_shader_parameter("sketch_hatch", float(g.args.get("sk_hatch", sketch_hatch)))
		g.post_mat.set_shader_parameter("sketch_wobble", float(g.args.get("sk_wob", sketch_wob)))
	if g.perfmon != null:
		g.perfmon.set_shown(show_fps and not g.args.has("nofps"))
	apply_audio()
