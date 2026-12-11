class_name DungeonExtras
extends RefCounted
# Trappole, pavimenti incrinati (si sfondano con lo Schianto) ed epitaffi dei livelli generati.

const LORE := [
	"IL BECCHINO\nScavò la sua fossa\nper primo, e poi tutte le altre.",
	"AI PELLEGRINI\nOgni discesa è diversa.\nL'uscita è sempre una sola.",
	"SORELLA MARTA\nPregò in fondo alle catacombe.\nQualcosa rispose.",
	"LIBRO DEI NOMI\nChi muore qui non resta qui.\nTorna in superficie. Di notte.",
	"IL MERCANTE\nAccetto ossa.\nNon chiedo di chi.",
	"NOTA DI UNA STREGA\nGli altari ricordano\nchi li ha accesi per primo.",
	"LAPIDE CONSUMATA\nSotto certi pavimenti\nsi sente un vuoto.",
	"IL CARTOGRAFO\nHo mappato ogni sala.\nPoi le sale si sono mosse.",
	"VOCE DEL POZZO\nIl Re non dorme.\nAspetta chi gli somiglia.",
	"ULTIMA PAGINA\nLa cenere resta.\nTutto il resto si perde.",
]

static func traps(d: LevelData, layout: DungeonLayout, info: Dictionary, rng: RandomNumberGenerator) -> void:
	var chance := float(info["traps"])
	if chance <= 0.0:
		return
	for c in layout.rooms:
		var room: Dictionary = layout.rooms[c]
		if room["type"] != "combat" or room["outdoor"] or int(room["depth"]) < 2 or rng.randf() > chance:
			continue
		var o := RoomCarver.room_origin(d, c)
		var ceil_hb := d.h - (o.y + 1)
		match rng.randi() % 3:
			0:                                       # getti di fiamma dal pavimento
				var placed := 0
				for k in 12:
					var x := o.x + rng.randi_range(4, 19)
					if placed >= 2 or (x >= o.x + 9 and x <= o.x + 14):
						continue
					if LevelCheck.standing(d, x, o.y + 11):
						d.vents.append([x, d.h - (o.y + 11), rng.randf() * 3.0])
						placed += 1
			1:                                       # lama oscillante
				for x in [o.x + 6, o.x + 17]:
					if LevelCheck._free(d, x, o.y + 1, o.y + 9) and d.get_t(x, o.y + 5) == LevelData.T_AIR:
						d.pendulums.append([x, ceil_hb, 500.0, rng.randf() * 3.0])
						break
			2:                                       # punte che cadono
				for k in 3:
					var x := o.x + rng.randi_range(3, 20)
					if x < o.x + 9 or x > o.x + 14:
						d.falling.append([x, ceil_hb])

# sacche nascoste sotto un pavimento incrinato, con un forziere
static func cracked_floors(d: LevelData, layout: DungeonLayout, rng: RandomNumberGenerator) -> void:
	var rooms: Array = []
	for c in layout.rooms:
		var room: Dictionary = layout.rooms[c]
		if room["type"] == "combat" and not room["links"].has("d"):
			rooms.append(room)
	var want := 1 if rng.randf() < 0.75 else 0
	for k in 20:
		if want <= 0 or rooms.is_empty():
			return
		var room: Dictionary = rooms[rng.randi() % rooms.size()]
		var o := RoomCarver.room_origin(d, room["cell"])
		var x := o.x + (rng.randi_range(3, 6) if rng.randf() < 0.5 else rng.randi_range(15, 17))
		var ok := true
		for xx in range(x - 1, x + 4):
			if not LevelCheck.standing(d, xx, o.y + 11):
				ok = false
		if not ok or o.y + 14 >= d.h:
			continue
		for xx in range(x, x + 3):
			d._put(xx, o.y + 12, LevelData.T_AIR)
			d._put(xx, o.y + 13, LevelData.T_AIR)
		d.secret_walls.append([x, x + 2, d.h - (o.y + 12), d.h - (o.y + 11), 1])
		d.objects.append(["chest", Vector2((x + 1) * Cfg.TILE + 32.0, (o.y + 14) * Cfg.TILE), {"what": "", "hidden": true}])
		rooms.erase(room)
		want -= 1

static func lore(d: LevelData, layout: DungeonLayout, spots: Array, rng: RandomNumberGenerator) -> void:
	var others: Array = []
	for c in layout.rooms:
		var room: Dictionary = layout.rooms[c]
		if room["type"] == "combat":
			var o := RoomCarver.room_origin(d, c)
			var x := o.x + 5
			if LevelCheck.standing(d, x, o.y + 11):
				others.append([x, d.h - (o.y + 11)])
	if not others.is_empty():
		spots.append(others[rng.randi() % others.size()])
	var used := {}
	for s in spots:
		var i := rng.randi() % LORE.size()
		while used.has(i):
			i = (i + 1) % LORE.size()
		used[i] = true
		d.epitaphs.append([s[0], s[1], LORE[i]])
