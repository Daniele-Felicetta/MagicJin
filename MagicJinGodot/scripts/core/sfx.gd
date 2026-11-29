class_name Sfx
extends RefCounted
# Audio: effetti con pool di player, musica a loop. I suoni stanno in res://audio/<nome>.wav

static var cache := {}
static var players: Array = []
static var next := 0
static var muted := false
static var music: AudioStreamPlayer = null
static var music2: AudioStreamPlayer = null
static var mode := 0
static var rain_p: AudioStreamPlayer = null
static var rain_v := -1.0

static func init(root: Node) -> void:
	if players.size() > 0:
		return
	# spazio sonoro: riverbero di cripta e limitatore sul bus principale
	var rv := AudioEffectReverb.new()
	rv.room_size = 0.72
	rv.damping = 0.55
	rv.wet = 0.17
	rv.dry = 1.0
	AudioServer.add_bus_effect(0, rv)
	var lim := AudioEffectHardLimiter.new()
	lim.ceiling_db = -1.0
	AudioServer.add_bus_effect(0, lim)
	# due bus (musica, effetti) che confluiscono nel principale: i volumi si regolano dalle impostazioni
	for nm in ["Musica", "Effetti"]:
		AudioServer.add_bus()
		var bi := AudioServer.bus_count - 1
		AudioServer.set_bus_name(bi, nm)
		AudioServer.set_bus_send(bi, "Master")
	for i in 20:
		var p := AudioStreamPlayer.new()
		p.bus = "Effetti"
		root.add_child(p)
		players.append(p)
	music = AudioStreamPlayer.new()
	music2 = AudioStreamPlayer.new()
	music.bus = "Musica"
	music2.bus = "Musica"
	root.add_child(music)
	root.add_child(music2)
	rain_p = AudioStreamPlayer.new()
	rain_p.bus = "Effetti"
	root.add_child(rain_p)

# pioggia: un loop che parte e si ferma da solo, con il volume che segue l'intensita' (0..1)
static func set_rain(k: float) -> void:
	if rain_p == null:
		return
	var kk := 0.0 if muted else k
	if absf(kk - rain_v) < 0.01:
		return
	rain_v = kk
	if kk <= 0.02:
		if rain_p.playing:
			rain_p.stop()
		return
	if not rain_p.playing:
		var s := get_stream("rain")
		if s == null:
			return
		_loopify(s)
		rain_p.stream = s
		rain_p.play()
	rain_p.volume_db = linear_to_db(clampf(kk * 0.5, 0.001, 1.0))

# volumi lineari 0..1 per musica ed effetti
static func set_volumes(m: float, s: float) -> void:
	for pair in [["Musica", m], ["Effetti", s]]:
		var bi := AudioServer.get_bus_index(pair[0])
		if bi < 0:
			continue
		var v: float = pair[1]
		AudioServer.set_bus_mute(bi, v <= 0.001)
		AudioServer.set_bus_volume_db(bi, linear_to_db(maxf(v, 0.001)))

static func get_stream(name: String) -> AudioStream:
	if cache.has(name):
		return cache[name]
	var path := "res://audio/%s.wav" % name
	var s: AudioStream = null
	if ResourceLoader.exists(path):
		s = load(path)
	cache[name] = s
	return s

static func play(name: String, vol: float = 1.0, pitch: float = 1.0, jitter: float = 0.06) -> void:
	if muted or players.is_empty():
		return
	var s := get_stream(name)
	if s == null:
		return
	var p: AudioStreamPlayer = players[next]
	next = (next + 1) % players.size()
	p.stream = s
	p.volume_db = linear_to_db(clampf(vol, 0.0001, 4.0))
	p.pitch_scale = pitch * (1.0 + randf_range(-jitter, jitter))
	p.play()

static func _loopify(s: AudioStream) -> void:
	if s is AudioStreamWAV:
		var w := s as AudioStreamWAV
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = w.data.size() / 2

static func start_music() -> void:
	var a := get_stream("music_dark")
	var b := get_stream("music_boss")
	if a != null:
		_loopify(a)
	if b != null:
		_loopify(b)
	if music != null and music.playing:
		return
	if a != null and music != null:
		music.stream = a
		music.volume_db = -8.0
		music.play()
	if b != null and music2 != null:
		music2.stream = b
		music2.volume_db = -80.0
		music2.play()

static func set_mode(m: int) -> void:
	mode = m

static func update_music(dt: float) -> void:
	if music == null:
		return
	var t1 := -80.0 if muted else (-8.0 if mode == 0 else -80.0)
	var t2 := -80.0 if muted else (-6.0 if mode == 1 else -80.0)
	# il volume si scrive solo quando cambia: ogni scrittura prende il blocco del thread audio (120 volte al secondo era inutile)
	var v1 := move_toward(music.volume_db, t1, 40.0 * dt)
	if v1 != music.volume_db:
		music.volume_db = v1
	var v2 := move_toward(music2.volume_db, t2, 40.0 * dt)
	if v2 != music2.volume_db:
		music2.volume_db = v2

static func toggle_mute() -> void:
	muted = not muted
