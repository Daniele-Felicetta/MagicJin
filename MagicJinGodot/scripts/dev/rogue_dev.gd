class_name RogueDev
extends RefCounted
# Solo per le prove della discesa: --give=boia,fulmine,triplo,raven  --ossa=200  --cards=boss|relic|arcano|path
# --near=chest|shop|grimoire|fountain  --finish=morte|vittoria|abbandono
# (chiamato da Director.start_run; con questi argomenti Settings.dev e' vero)

static func apply(g: Game) -> void:
	for id in String(g.args.get("give", "")).split(",", false):
		if Items.LIST.has(id):
			Items.give(g, id)
		elif Arcana.ORDER.has(id):
			Arcana.learn(g, id)
		elif Powers.ORDER.has(id):
			Powers.learn(g, id)
		elif Boons.NAME.has(id):
			Boons.apply(g, id)
	if g.args.has("ossa"):
		g.run.ossa = int(g.args["ossa"])
	if g.args.has("near"):
		_near(g, String(g.args["near"]))
	match String(g.args.get("cards", "")):
		"boss":
			Choices.boss_reward(g, func(): pass)
		"relic":
			Choices.relic_choice(g, 3, "Il reliquiario")
		"arcano":
			Choices.arcano_choice(g)
		"path":
			Choices.path_choice(g, func(_c: String): pass)
	if g.args.has("finish"):
		_fake_run(g, String(g.args["finish"]) == "vittoria")
		g.director._finish(String(g.args["finish"]))

# numeri verosimili per provare il riepilogo
static func _fake_run(g: Game, won: bool) -> void:
	var r := g.run
	r.time = 1583.0 if won else 431.0
	r.kills = 214 if won else 87
	r.elites = 11 if won else 3
	r.bosses = 4 if won else 1
	r.rooms_cleared = 7 if won else 2
	r.ossa_total = 1240 if won else 310
	r.cenere = 420 if won else 64
	r.floor_i = Floors.COUNT - 1 if won else 1
	r.level_i = Floors.LEVELS_PER_FLOOR if won else 0
	g.score = 6200 if won else 2100

# la strega accanto al primo oggetto di quel tipo (per vedere il cartellino)
static func _near(g: Game, what: String) -> void:
	for it in g.interactables:
		var s: String = (it.get_script() as Script).get_global_name()
		if s.to_lower().begins_with(what):
			g.player.spawn(it.position + Vector2(-60.0, -2.0))
			g.update_camera(0.0, true)
			return
