class_name MenuPages
extends RefCounted
# Le pagine dei menu: titolo, pausa, impostazioni, comandi e conferma. Ogni voce e' collegata a Game o a Settings.

static func build(g: Game, s: Screens) -> Dictionary:
	var d := {}
	d["title"] = _title(g, s)
	d["pause"] = _pause(g, s)
	d["pause_run"] = _pause_run(g, s)
	d["santuario"] = SantuarioPage.build(s)
	d["settings"] = _settings(s)
	d["controls"] = _controls(s)
	d["stile"] = _stile(s)
	d["confirm"] = Menu.new()
	return d

static func _title(g: Game, s: Screens) -> Menu:
	var m := Menu.new()
	m.row_h = 56.0
	m.add_act("La discesa", func(): g.start_rogue(),
		"Quattro piani di labirinti sempre diversi e quattro boss. Quando cadi resta solo la cenere.")
	m.add_act("Santuario", func(): s.open("santuario"),
		"Offri la cenere raccolta in cambio di potenziamenti che restano per sempre.")
	m.add_act("Avventura", func(): g.begin_play(),
		"La storia di sempre: un unico lungo livello, dal cimitero al Re delle Ossa.")
	m.add_act("Impostazioni", func(): s.open("settings"))
	m.add_act("Comandi", func(): s.open("controls"))
	m.add_act("Esci", func(): g.get_tree().quit())
	return m

# pausa durante la discesa: niente "ricomincia", si abbandona (la cenere raccolta si salva comunque)
static func _pause_run(g: Game, s: Screens) -> Menu:
	var m := Menu.new()
	m.row_h = 66.0
	m.add_act("Riprendi", func(): g.resume())
	m.add_act("Impostazioni", func(): s.open("settings"))
	m.add_act("Comandi", func(): s.open("controls"))
	m.add_act("Abbandona la discesa", func(): s.confirm("Abbandonare? La cenere raccolta va comunque al Santuario.", func(): g.director.abandon()))
	m.add_act("Menu principale", func(): s.confirm("La discesa finirà qui; la cenere raccolta si salva.", func(): g.leave_run()))
	m.add_act("Esci dal gioco", func(): s.confirm("La discesa finirà qui; la cenere raccolta si salva.", func(): g.quit_game()))
	m.back_cb = func(): g.resume()
	return m

static func _pause(g: Game, s: Screens) -> Menu:
	var m := Menu.new()
	m.row_h = 66.0
	m.add_act("Riprendi", func(): g.resume())
	m.add_act("Impostazioni", func(): s.open("settings"))
	m.add_act("Comandi", func(): s.open("controls"))
	m.add_act("Ricomincia", func(): s.confirm("Ricominciare dall'inizio?", func(): g.restart()))
	m.add_act("Menu principale", func(): s.confirm("Tornare al menu principale?", func(): g.to_title()))
	m.add_act("Esci dal gioco", func(): s.confirm("Uscire dal gioco?", func(): g.get_tree().quit()))
	m.back_cb = func(): g.resume()
	return m

static func _settings(s: Screens) -> Menu:
	var m := Menu.new()
	m.title = "Impostazioni"
	m.wide = true
	m.width = 1000.0
	m.row_h = 48.0
	m.add_tog("Schermo intero", func(): return Settings.get_v("fullscreen"), func(v): Settings.set_v("fullscreen", v),
		"Anche con F11. Sugli schermi larghi (21:9) si vede più mondo ai lati.")
	m.add_opt("Dimensione finestra", ["1280 × 720", "1600 × 900", "1920 × 1080", "2560 × 1440"], func(): return Settings.get_v("win"), func(v): Settings.set_v("win", v),
		"Vale quando il gioco non è a schermo intero.")
	m.add_tog("Sincronia verticale", func(): return Settings.get_v("vsync"), func(v): Settings.set_v("vsync", v),
		"Evita lo strappo dell'immagine. Spenta, il gioco può andare oltre la frequenza dello schermo.")
	m.add_opt("Limite di fps", ["Nessuno", "60", "100", "120", "144", "165", "240"], func(): return Settings.get_v("fps"), func(v): Settings.set_v("fps", v),
		"Con la sincronia attiva il limite è comunque la frequenza dello schermo.")
	m.add_opt("Qualità grafica", Settings.QUALITY_NAMES, func(): return Settings.get_v("quality"), func(v): Settings.set_v("quality", v),
		"Bassa: niente antialiasing, bagliore e ombre. Per i computer meno potenti.")
	m.add_act("Stile disegnato", func(): s.open("stile"),
		"Contorni a inchiostro, tratteggio e carta. Qui si regolano intensità e singoli elementi.")
	m.add_sld("Luminosità", 0.7, 1.5, 0.05, func(): return Settings.get_v("bright"), func(v): Settings.set_v("bright", v),
		"Il gioco è buio di proposito: alzala se non vedi abbastanza.")
	m.add_sld("Volume musica", 0.0, 1.0, 0.05, func(): return Settings.get_v("music"), func(v): Settings.set_v("music", v))
	m.add_sld("Volume effetti", 0.0, 1.0, 0.05, func(): return Settings.get_v("sfx"), func(v): Settings.set_v("sfx", v))
	m.add_sld("Scossoni dello schermo", 0.0, 1.0, 0.1, func(): return Settings.get_v("shake"), func(v): Settings.set_v("shake", v),
		"Zero li toglie del tutto.")
	m.add_tog("Contatore di fps", func(): return Settings.get_v("showfps"), func(v): Settings.set_v("showfps", v), "Anche con F3.")
	m.add_tog("Suggerimenti sullo schermo", func(): return Settings.get_v("hints"), func(v): Settings.set_v("hints", v))
	m.add_opt("Difficoltà", Settings.DIFF_NAMES, func(): return Settings.get_v("diff"), func(v): Settings.set_v("diff", v),
		"Cambia vita dei nemici, pazienza dei fucilieri e anima che si ricarica. I nemici già in scena restano come sono.")
	m.add_gap()
	m.add_act("Ripristina le impostazioni", func(): Settings.reset_all())
	m.add_act("Indietro", func(): s.back())
	m.back_cb = func(): s.back()
	return m

static func _stile(s: Screens) -> Menu:
	var m := Menu.new()
	m.title = "Stile disegnato"
	m.wide = true
	m.width = 1000.0
	m.row_h = 48.0
	m.add_sld("Intensità", 0.0, 1.0, 0.05, func(): return Settings.get_v("sketch_int"), func(v): Settings.set_v("sketch_int", v),
		"Quanto si vede il disegno: a zero lo stile è spento e torna la grafica liscia di prima.")
	m.add_sld("Contorni", 0.0, 2.0, 0.1, func(): return Settings.get_v("sketch_ink"), func(v): Settings.set_v("sketch_ink", v),
		"Quanto sono scuri e spessi i contorni a inchiostro.")
	m.add_sld("Tratteggio", 0.0, 2.0, 0.1, func(): return Settings.get_v("sketch_hatch"), func(v): Settings.set_v("sketch_hatch", v),
		"Quanto sono fitte e scure le righe nelle ombre.")
	m.add_sld("Tremolio dei contorni", 0.0, 2.0, 0.1, func(): return Settings.get_v("sketch_wob"), func(v): Settings.set_v("sketch_wob", v),
		"Quanto ondeggiano i contorni. A zero sono fermi, come tracciati con il righello.")
	m.add_gap()
	m.add_act("Valori predefiniti", func(): Settings.reset_sketch())
	m.add_act("Indietro", func(): s.back())
	m.back_cb = func(): s.back()
	return m

static func _controls(s: Screens) -> Menu:
	var m := Menu.new()
	m.title = "Comandi"
	m.row_h = 62.0
	m.lines = [
		["h", "Movimento"],
		["k", "A  D  /  frecce", "muoviti"],
		["k", "SPAZIO  /  W", "salta   ·   di nuovo in aria: doppio salto"],
		["k", "MAIUSC", "Passo d'ombra: scatto, nessun colpo ti può toccare"],
		["k", "contro un muro, in aria + SPAZIO", "salto a muro"],
		["k", "S + SPAZIO", "scendi dalle piattaforme sottili"],
		["h", "Incantesimi   (il mouse mira, con la tastiera la mira è automatica)"],
		["k", "J  /  Z  /  clic sinistro", "Fiamma: veloce, esplode, incendia i barili"],
		["k", "K  /  X  /  clic destro", "Energia viola: tieni premuto per caricarla"],
		["k", "L  /  C  /  clic centrale", "Anime erranti: teschi che cercano i nemici"],
		["k", "E  /  R  /  grilletto sinistro", "Risveglio: i resti di uno scheletro combattono per te"],
		["h", "La discesa"],
		["k", "Q  /  tasto laterale del mouse", "Arcano: la magia potente imparata dai grimori"],
		["k", "E  /  F", "apri forzieri, compra alle bancarelle, bevi alle fonti"],
		["k", "poteri dei boss", "GIÙ + MAIUSC in aria: schianto   ·   tieni SPAZIO: planata"],
		["h", "Altro"],
		["k", "P  /  ESC", "pausa e menu"],
		["k", "M    ·    F11    ·    F3", "audio    ·    schermo intero    ·    contatore fps"],
		["k", "gamepad", "A salto, X fiamma, B energia, Y anime, LB arcano, LT risveglio, RB scatto"],
	]
	m.add_act("Indietro", func(): s.back())
	m.back_cb = func(): s.back()
	return m
