class_name RoomLib2
extends RefCounted
# Modelli delle sale speciali e di quelle all'aperto (stessa legenda di RoomLib, piu':
#   p partenza   x portale   k altare   c forziere   s bancarella   h cuore in vendita   r arcano in vendita
#   q grimorio   f fontana   w premio della sfida   t lapide con epitaffio   W muro incrinato)

const EMPTY := "......................"

const START := [
	[EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY,
	 "..............====....",
	 EMPTY,
	 "....p.....t..........."],
]
const EXIT := [
	[EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY,
	 "....====......====....",
	 EMPTY,
	 "...e......x.......e..."],
	[EMPTY, EMPTY, EMPTY, EMPTY, EMPTY,
	 "....a............a....",
	 "..=====........=====..",
	 EMPTY, EMPTY,
	 "......e...x...e......."],
]
const SPECIAL := {
	"treasure": [
		[EMPTY, EMPTY, EMPTY, EMPTY,
		 "..........c...........",
		 ".........====.........",
		 EMPTY,
		 "....====......====....",
		 EMPTY,
		 "...e.....o.o......e..."],
		[EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY,
		 "..........c...........",
		 ".......========.......",
		 "....==..........==....",
		 "..o................o.."],
	],
	"altar": [
		[EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY,
		 ".....o....k.....o....."],
	],
	"grimoire": [
		[EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY,
		 "..........q...........",
		 "........======........",
		 "....====......====....",
		 EMPTY],
	],
	"shop": [
		[EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY,
		 "...s....s....r...h...."],
	],
	"fountain": [
		[EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY,
		 "....====......====....",
		 EMPTY,
		 "..........f..........."],
	],
	"challenge": [
		[EMPTY, EMPTY, EMPTY, EMPTY,
		 "....====......====....",
		 EMPTY, EMPTY,
		 "........======........",
		 EMPTY,
		 "..........w..........."],
	],
	"secret": [
		[EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY,
		 "...............#######",
		 "...............W......",
		 "...............W......",
		 "....e........b.W..c.o."],
		[EMPTY, EMPTY, EMPTY,
		 "......a...............",
		 ".....====.............",
		 EMPTY,
		 "...............#######",
		 "...............W......",
		 "........==.....W......",
		 "....e........b.W..c..."],
	],
}

const OUTDOOR := [
	[EMPTY, EMPTY, EMPTY, EMPTY, EMPTY,
	 "..................a...",
	 "................=====.",
	 ".....##...............",
	 "....####.......##.....",
	 "..e.#####..e...###..e."],
	[EMPTY, EMPTY, EMPTY, EMPTY,
	 "..........g...........",
	 EMPTY,
	 "....a............a....",
	 "...====........====...",
	 "........==..==........",
	 ".e....vvvv....vvv...e."],
	[EMPTY, EMPTY,
	 "..........g...........",
	 EMPTY,
	 "....a..........a......",
	 "...###........###.....",
	 EMPTY, EMPTY,
	 "..==.....====.....==..",
	 ".....e..........e....."],
	[EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY,
	 "........====..........",
	 EMPTY,
	 "...e.......e....o..e.."],
	[EMPTY, EMPTY, EMPTY,
	 "...........g..........",
	 EMPTY,
	 "..............a.......",
	 "............====......",
	 "......====............",
	 EMPTY,
	 "..e.......^^^.......e."],
]

# sceglie il modello adatto a una stanza; mirror = ribaltato in orizzontale
static func pick(room: Dictionary, rng: RandomNumberGenerator) -> Array:
	var type: String = room["type"]
	var list: Array
	match type:
		"start":
			list = START
		"exit":
			list = EXIT
		"combat":
			list = OUTDOOR if room["outdoor"] else RoomLib.COMBAT
		_:
			list = SPECIAL[type]
	var tpl: Array = list[rng.randi() % list.size()]
	var mirror := rng.randf() < 0.5
	if type == "secret":                         # la camera nascosta sta dal lato opposto alla porta
		var links: Dictionary = room["links"]
		if links.has("r"):
			mirror = true
		elif links.has("l"):
			mirror = false
	if type == "shop":
		mirror = false
	return [tpl, mirror]

# controllo dei modelli (solo prove): ogni modello 10 righe da 22
static func check_all() -> bool:
	var ok := true
	var all: Array = []
	all.append_array(RoomLib.COMBAT)
	all.append_array(START)
	all.append_array(EXIT)
	all.append_array(OUTDOOR)
	for k in SPECIAL:
		all.append_array(SPECIAL[k])
	for i in all.size():
		var t: Array = all[i]
		if t.size() != 10:
			print("[modelli] %d: %d righe" % [i, t.size()])
			ok = false
		for j in t.size():
			var s: String = t[j]
			if s.length() != 22:
				print("[modelli] %d riga %d: %d colonne «%s»" % [i, j, s.length(), s])
				ok = false
			if j >= 6 and s.length() == 22:
				for c in [0, 1, 2, 19, 20, 21]:
					if s[c] in ["#", "^", "v", "W"] and not (k_secret(t)):
						print("[modelli] %d riga %d: porta ostruita «%s»" % [i, j, s])
						ok = false
						break
			if s.length() == 22 and s.substr(9, 4).contains("#"):
				print("[modelli] %d riga %d: solido nel pozzo «%s»" % [i, j, s])
				ok = false
	return ok

static func k_secret(t: Array) -> bool:
	for s in t:
		if (s as String).contains("W"):
			return true
	return false
