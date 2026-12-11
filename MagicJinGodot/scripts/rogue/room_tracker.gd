class_name RoomTracker
extends RefCounted
# Le stanze del dungeon mentre si gioca: esplorazione, cartigli delle sale speciali, sale che si sigillano
# finche' non sono ripulite (con ondate nuove) e ricompense.

const BANNERS := {
	"shop": ["La Bancarella del Becchino", "Le ossa comprano tutto."],
	"grimoire": ["Il Grimorio", "Una magia aspetta chi sa leggerla."],
	"fountain": ["La Fonte Nera", "Acqua che non dimentica."],
	"challenge": ["La Sfida", "Tre ondate. Un reliquiario."],
	"treasure": ["La Stanza del Tesoro", ""],
	"altar": ["L'Altare", "Qui i morti ascoltano."],
	"secret": ["La Camera Murata", "Nessuno doveva trovarla."],
}

var g: Game
var by_cell := {}
var cur := Vector2i(-99, -99)
var visited := {}
var fight := {}            # sala sigillata in corso: {room, wave, waves, foes, t, wait}

func _init(game: Game) -> void:
	g = game

func reset() -> void:
	by_cell.clear()
	for r in g.level.data.rooms:
		by_cell[r["cell"]] = r
	cur = Vector2i(-99, -99)
	visited.clear()
	fight = {}

static func cell_at(d: LevelData, p: Vector2) -> Vector2i:
	var tx := floori(p.x / Cfg.TILE) - d.origin.x
	var ty := floori(p.y / Cfg.TILE) - d.origin.y
	return Vector2i(clampi(floori(float(tx) / RoomCarver.CW), 0, d.cols - 1), clampi(floori(float(ty) / RoomCarver.CH), 0, d.rows - 1))

func tick(dt: float) -> void:
	var p := g.player
	if by_cell.is_empty() or p.dead:
		return
	var c := cell_at(g.level.data, p.mid())
	if c != cur and by_cell.has(c):
		cur = c
		_enter(by_cell[c])
	if not fight.is_empty():
		_tick_fight(dt)
	elif by_cell.has(cur):
		var room: Dictionary = by_cell[cur]
		if room["sealed"] and not room["cleared"] and _inside(room):
			_start(room)

func _enter(room: Dictionary) -> void:
	room["seen"] = true
	var c: Vector2i = room["cell"]
	if visited.has(c):
		return
	visited[c] = true
	var type: String = room["type"]
	if BANNERS.has(type):
		g.banner(BANNERS[type][0], 2.4, BANNERS[type][1])

# la strega e' ben dentro la stanza (lontana da porte e pozzi)
func _inside(room: Dictionary) -> bool:
	var o := RoomCarver.room_origin(g.level.data, room["cell"])
	var b := g.player.b
	return b.x > (o.x + 2) * 64.0 and b.x < (o.x + 22) * 64.0 and b.y - b.h > (o.y + 1) * 64.0 and b.y <= (o.y + 11) * 64.0 + 0.5

func _room_rect(room: Dictionary) -> Rect2:
	var o := RoomCarver.room_origin(g.level.data, room["cell"])
	return Rect2(o.x * 64.0, o.y * 64.0, RoomCarver.CW * 64.0, 11.0 * 64.0 + 8.0)

func _start(room: Dictionary) -> void:
	var rect := _room_rect(room)
	var foes: Array = []
	for e in g.enemies:
		if not e.dead and rect.has_point(e.mid()):
			foes.append(e)
			if e.state == "dormant" and e is Skeleton:
				(e as Skeleton).trigger_rise()
	var challenge: bool = room["type"] == "challenge"
	fight = {"room": room, "wave": 0, "waves": 3 if challenge else 1, "foes": foes, "t": 0.0, "wait": 0.7}
	for i in room["gates"]:
		g.gates[i].close()
	g.banner("La stanza si sigilla!" if not challenge else "La Sfida", 1.8)
	Sfx.play("roar", 0.5, 1.2)
	Sfx.set_mode(1)

func _tick_fight(dt: float) -> void:
	fight["t"] = float(fight["t"]) + dt
	var room: Dictionary = fight["room"]
	var rect := _room_rect(room).grow(220.0)
	var alive: Array = []
	for e in fight["foes"]:
		if is_instance_valid(e) and not e.dead and rect.has_point(e.mid()):
			alive.append(e)
	fight["foes"] = alive
	if not alive.is_empty() and float(fight["t"]) < 90.0:
		return
	fight["wait"] = float(fight["wait"]) - dt
	if float(fight["wait"]) > 0.0:
		return
	if int(fight["wave"]) < int(fight["waves"]) and float(fight["t"]) < 90.0:
		fight["wave"] = int(fight["wave"]) + 1
		fight["wait"] = 0.9
		_spawn_wave(room, int(fight["wave"]), int(fight["waves"]))
		return
	_clear(room)

# nuovi nemici che sorgono dal pavimento, lontano dalla strega
func _spawn_wave(room: Dictionary, wave: int, waves: int) -> void:
	var d := g.level.data
	var o := RoomCarver.room_origin(d, room["cell"])
	var spots: Array = []
	for x in range(o.x + 3, o.x + 21):
		for s in [o.y + 11, o.y + 9, o.y + 7]:
			if LevelCheck.standing(d, x, s) and absf((x + 0.5) * 64.0 - g.player.b.x) > 200.0:
				spots.append(Vector2((x + 0.5) * 64.0, s * 64.0))
				break
	spots.shuffle()
	var r := g.run
	var info := Floors.info(r.floor_i)
	var pool: Array = []
	for k in info["ground"] + info["ranged"]:
		if k != "colossus":
			pool.append(k)
	var challenge: bool = room["type"] == "challenge"
	var n := (2 + wave / 2 + r.floor_i / 2) if challenge else (2 + (r.floor_i + 1) / 2)
	if r.curse == "orda":
		n += 1
	for i in mini(n, spots.size()):
		var e := g.spawn_enemy_at(pool[randi() % pool.size()], spots[i], false)
		e.rise = 0.9
		e.rise_max = 0.9
		e.loot_hp *= 0.5
		if challenge and wave == waves and i == 0:
			Elite.make(g, e, DungeonPopulate.AFFIXES[randi() % DungeonPopulate.AFFIXES.size()])
		(fight["foes"] as Array).append(e)
		Fx.I.pulse(spots[i], 220.0, 0.6, Color(0.24, 0.86, 0.5), 1.0)
	Sfx.play("summon")
	if challenge:
		g.hud_note("Ondata %d di %d" % [wave, waves], 1.8)

func _clear(room: Dictionary) -> void:
	for e in fight["foes"]:
		if is_instance_valid(e) and not e.dead:
			e.hurt(999, {"spirit": true})
	fight = {}
	room["cleared"] = true
	for i in room["gates"]:
		g.gates[i].open()
	g.run.rooms_cleared += 1
	g.run.add_cenere(2)
	Sfx.set_mode(0)
	Sfx.play("check", 0.9, 1.1)
	g.banner("Sala ripulita", 2.0)
	var pos := _reward_spot(room)
	RunObjects.spawn(g, "chest", pos, {"fancy": room["type"] == "challenge"})
	Fx.I.pulse(pos + Vector2(0.0, -40.0), 360.0, 0.7, Color(1.0, 0.8, 0.4), 1.6, true)

func _reward_spot(room: Dictionary) -> Vector2:
	var w: Vector2 = room["reward"]
	if w != Vector2.ZERO:
		return w
	var d := g.level.data
	var o := RoomCarver.room_origin(d, room["cell"])
	for k in 10:
		for side in [-1, 1]:
			var x: int = o.x + 11 + side * (k + 2)
			if LevelCheck.standing(d, x, o.y + 11) and d.get_t(x, o.y + 11) == LevelData.T_SOLID:
				return Vector2((x + 0.5) * 64.0, (o.y + 11) * 64.0)
	return Vector2((o.x + 12) * 64.0, (o.y + 11) * 64.0)
