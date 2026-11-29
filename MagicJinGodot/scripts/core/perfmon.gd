class_name PerfMon
extends CanvasLayer
# Contatore degli fps (tasto F3) e registro delle prestazioni in user://fps_log.txt.
# Il registro dice quanti fps ci sono davvero, dove rallenta e con quale finestra e scheda video.
# Ogni immagine e' divisa in: "script" (logica e disegno in GDScript), "render" (RenderingServer: preparazione, attesa GPU e vsync)
# e "resto" (fisica e attese del motore). Se "render" e' grande il collo di bottiglia e' la scheda video o il vsync, non il codice.

const LOG_PATH := "user://fps_log.txt"
const LOG_DEV := "user://fps_log_dev.txt"   # le prove (argomenti di sviluppo, --headless) scrivono qui, per non sporcare il registro delle partite vere
const LOG_MAX := 400000

var path := LOG_PATH
var g: Game
var lab: Label
var vp: RID
var log_f: FileAccess = null
var echo := false
var shown := true
var last_us := 0
var acc := 0.0
var frames := 0
var worst := 0.0
var slow25 := 0
var slow50 := 0
var total := 0.0
var fps_now := 0.0
var hitches := 0
var hitch_s := 0.08
var t_proc0 := 0
var t_pre := 0
var t_post := 0
var a_script := 0
var a_render := 0
var a_rest := 0
var gap_a := 0          # fine disegno -> inizio fisica (o inizio script se non c'e' fisica)
var gap_b := 0          # fine fisica -> inizio script
var phys_in_frame := 0

func setup(game: Game) -> void:
	g = game
	layer = 200
	process_priority = -1000
	echo = g.args.has("perf")
	Prof.on = g.args.has("prof")
	hitch_s = float(g.args.get("hitch", "80")) / 1000.0        # --hitch=ms: soglia degli "scatti" scritti nel registro
	shown = Settings.show_fps and not g.args.has("nofps")
	if Settings.dev or DisplayServer.get_name() == "headless":
		path = LOG_DEV
	lab = Label.new()
	lab.size = Vector2(1000, 80)
	place()
	lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lab.add_theme_font_size_override("font_size", 21)
	lab.add_theme_color_override("font_color", Color(0.72, 1.0, 0.62))
	lab.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	lab.add_theme_constant_override("outline_size", 6)
	lab.visible = shown
	lab.text = "FPS ..."
	add_child(lab)
	vp = get_viewport().get_viewport_rid()
	RenderingServer.frame_pre_draw.connect(_on_pre_draw)
	RenderingServer.frame_post_draw.connect(_on_post_draw)
	_open_log()
	_write(_sysinfo())

func set_shown(v: bool) -> void:
	shown = v
	if lab != null:
		lab.visible = v

func place() -> void:
	lab.position = Vector2((View.size.x - lab.size.x) * 0.5, 8.0)      # in alto al centro: non copre cuori, anima e punteggio

func _on_pre_draw() -> void:
	t_pre = Time.get_ticks_usec()
	if t_proc0 > 0:
		a_script += t_pre - t_proc0

func _on_post_draw() -> void:
	t_post = Time.get_ticks_usec()
	if t_pre > 0:
		a_render += t_post - t_pre

func _open_log() -> void:
	if FileAccess.file_exists(path):
		var sz := 0
		var r := FileAccess.open(path, FileAccess.READ)
		if r != null:
			sz = r.get_length()
			r.close()
		if sz < LOG_MAX:
			log_f = FileAccess.open(path, FileAccess.READ_WRITE)
			if log_f != null:
				log_f.seek_end()
	if log_f == null:
		log_f = FileAccess.open(path, FileAccess.WRITE)

func _write(s: String) -> void:
	if log_f != null:
		log_f.store_line(s)
		log_f.flush()
	if echo:
		print(s)

func _sysinfo() -> String:
	var ds := DisplayServer
	var out := PackedStringArray()
	out.append("")
	out.append("==== MagicJin: nuova partita  %s ====" % Time.get_datetime_string_from_system())
	out.append("scheda: %s  (%s)  api %s  driver %s" % [RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_vendor(),
		RenderingServer.get_video_adapter_api_version(), ",".join(OS.get_video_adapter_driver_info())])
	out.append("cpu: %s  thread %d   sistema: %s %s   build debug: %s" % [OS.get_processor_name(), OS.get_processor_count(), OS.get_name(), OS.get_version(), str(OS.is_debug_build())])
	for i in ds.get_screen_count():
		var sz := ds.screen_get_size(i)
		out.append("schermo %d: %dx%d  %.0f Hz  scala %.2f%s" % [i, sz.x, sz.y, ds.screen_get_refresh_rate(i), ds.screen_get_scale(i), "  (principale)" if i == ds.get_primary_screen() else ""])
	var w := get_window()
	out.append("finestra: %dx%d  modo %d  schermo %d   vsync %d   msaa_2d %d   hdr_2d %s   viewport virtuale %s" % [w.size.x, w.size.y, w.mode,
		ds.window_get_current_screen(), ds.window_get_vsync_mode(), get_viewport().msaa_2d, str(get_viewport().use_hdr_2d), str(w.content_scale_size)])
	return "\n".join(out)

func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode == KEY_F3:
		set_shown(not shown)
		Settings.show_fps = shown
		Settings.save()

func _process(_dt: float) -> void:
	var now := Time.get_ticks_usec()
	if t_post > 0:
		a_rest += now - t_post
		if phys_in_frame > 0:
			gap_b += now - g.t_phys_end
		else:
			gap_a += now - t_post
	phys_in_frame = 0
	t_proc0 = now
	# misura la GPU solo in qualche immagine di ogni secondo (i contatori di tempo costano un poco)
	RenderingServer.viewport_set_measure_render_time(vp, acc > 0.9)
	if last_us == 0:
		last_us = now
		return
	var dt := float(now - last_us) / 1000000.0
	last_us = now
	acc += dt
	total += dt
	frames += 1
	worst = maxf(worst, dt)
	if dt > 0.025:
		slow25 += 1
	if dt > 0.05:
		slow50 += 1
	if dt > hitch_s and hitches < 40:
		hitches += 1
		_write("   !! scatto di %.0f ms  a %.1f s  zona %d  x %d  stato %s" % [dt * 1000.0, total, g.zone_idx, int(g.player.global_position.x), g.state])
	if acc >= 1.0:
		_second()

func _second() -> void:
	fps_now = float(frames) / acc
	var gpu := RenderingServer.viewport_get_measured_render_time_gpu(vp)
	var cpu := RenderingServer.viewport_get_measured_render_time_cpu(vp)
	var n := float(maxi(frames, 1))
	var phys_frame := float(g.perf_phys) / n / 1000.0
	var scr := float(a_script) / n / 1000.0
	var ren := float(a_render) / n / 1000.0
	var rest := maxf(float(a_rest) / n / 1000.0 - phys_frame, 0.0)
	var w := get_window().size
	_write("%6.1f s  fps %5.1f  medio %5.1f ms  peggiore %5.1f ms  >25ms %d  >50ms %d | script %.1f  render %.1f  fisica %.1f  resto %.1f (A %.1f B %.1f) ms | GPU %.2f  CPUrender %.2f ms | ridisegni %d (saltati %d) draw %d  oggetti %d  nodi %d | %dx%d | zona %d  stato %s  x %d" % [
		total, fps_now, acc / n * 1000.0, worst * 1000.0, slow25, slow50, scr, ren, phys_frame, rest, float(gap_a) / n / 1000.0, float(gap_b) / n / 1000.0, gpu, cpu, Redraw.drawn, Redraw.skipped,
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), w.x, w.y, g.zone_idx, g.state, int(g.player.global_position.x)])
	if Prof.on:
		_write(Prof.take(frames))
	# "lavoro" = tempo di CPU davvero speso per immagine (senza le attese del vsync): finche' sta sotto il tempo per immagine il gioco non e' limitato dalle prestazioni
	lab.text = "FPS %d   (%.1f ms)   peggiore %.0f ms\nlavoro CPU %.1f ms   GPU %.1f ms   %dx%d   (F3 nasconde)" % [roundi(fps_now), acc / n * 1000.0, worst * 1000.0, scr + phys_frame + cpu, gpu, w.x, w.y]
	g.perf_phys = 0
	g.perf_ticks = 0
	acc = 0.0
	frames = 0
	worst = 0.0
	slow25 = 0
	slow50 = 0
	a_script = 0
	a_render = 0
	a_rest = 0
	gap_a = 0
	gap_b = 0
