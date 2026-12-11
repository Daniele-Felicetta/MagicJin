class_name DungeonGen
extends RefCounted
# Generatore dei livelli della discesa: pianta, scavo, popolamento; ritenta con un altro seme finche'
# tutto e' raggiungibile.

static var last_tries := 0

static func generate(run: Run) -> LevelData:
	var d: LevelData
	for attempt in 40:
		var rng := RandomNumberGenerator.new()
		rng.seed = hash("%d/%d" % [run.stage_seed(), attempt])
		d = build(run.floor_i, run.level_i, run.curse, rng)
		last_tries = attempt + 1
		if LevelCheck.check(d):
			return d
	push_warning("[discesa] livello senza percorso completo dopo %d tentativi: %s" % [last_tries, LevelCheck.why])
	return d

# stanze speciali del livello: le prime sono garantite
static func wanted(floor_i: int, level_i: int, rng: RandomNumberGenerator) -> Array:
	var w: Array = ["altar", "treasure"]
	if floor_i == 0 and level_i == 0:
		w.push_front("grimoire")
	if level_i == 1:
		w.append("shop")
	if floor_i > 0 and rng.randf() < 0.55:
		w.append("grimoire")
	if rng.randf() < 0.7:
		w.append("challenge")
	if rng.randf() < (0.55 if level_i == 0 else 0.35):
		w.append("fountain")
	if rng.randf() < 0.7:
		w.append("secret")
	return w

static func build(floor_i: int, level_i: int, curse: String, rng: RandomNumberGenerator) -> LevelData:
	var info := Floors.info(floor_i)
	var grids: Array = info["grids"]
	var gr: Array = grids[clampi(level_i, 0, grids.size() - 1)]
	var cols := int(gr[0])
	var rows := int(gr[1])
	var outdoor: bool = info["outdoor"]
	var layout := DungeonLayout.new(cols, rows, outdoor, rng)
	layout.make(wanted(floor_i, level_i, rng))
	var size := RoomCarver.level_size(cols, rows, outdoor)
	var d := LevelData.new(size.x, size.y)
	d.t.fill(LevelData.T_SOLID)
	d.theme = floor_i
	d.cols = cols
	d.rows = rows
	d.origin = Vector2i(RoomCarver.BX, RoomCarver.TOP_OUT if outdoor else RoomCarver.TOP_IN)
	d.zones = [[0, info["name"], info["mat"], info["sub"]]]
	d.portal_open = true
	for c in layout.rooms:
		RoomCarver.base(d, layout.rooms[c])
	var marks := {}
	for c in layout.rooms:
		var room: Dictionary = layout.rooms[c]
		var pk := RoomLib2.pick(room, rng)
		room["mirror"] = pk[1]
		marks[c] = RoomCarver.template(d, room, pk[0], pk[1])
	for c in layout.rooms:
		if (layout.rooms[c]["links"] as Dictionary).has("u"):
			RoomCarver.ladder(d, layout.rooms[c])
	RoomCarver.finish(d, int(info["mat"]), outdoor)
	for c in layout.rooms:
		RoomCarver.secrets(d, marks[c])
		d.rooms.append(layout.rooms[c])
	DungeonPopulate.fill(d, layout, marks, info, curse, rng)
	return d
