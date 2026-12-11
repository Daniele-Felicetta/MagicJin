class_name Run
extends RefCounted
# Lo stato di una discesa: piano e livello, valute, reliquie, arcano, poteri, contatori e i modificatori che ne derivano.

const BASE_MANA := 100.0

var rng := RandomNumberGenerator.new()
var seed_v := 0
var floor_i := 0
var level_i := 0             # 0 e 1 = livelli del dungeon, 2 = arena del boss
var curse := ""              # strada scelta per il livello: "", "orda", "notte", "campioni"
var ossa := 0                # valuta della discesa (bancarelle)
var cenere := 0              # valuta permanente raccolta in questa discesa
var cenere_resto := 0.0
var items: Array = []        # reliquie
var arcano := ""             # magia attiva
var arcano_lvl := 0
var powers: Array = []       # poteri di movimento
var rerolls := 0
var phoenix := false         # rinascita del Santuario ancora disponibile
var phoenix_relic := false   # rinascita della reliquia ancora disponibile
var kills := 0
var elites := 0
var bosses := 0
var rooms_cleared := 0
var time := 0.0
var ossa_total := 0
var banked := false          # la cenere e' gia' stata portata al Santuario
var tooth := 0               # uccisioni contate dal Dente del lupo
var result := ""             # "morte", "vittoria", "abbandono"

func _init(s: int = -1) -> void:
	if s < 0:
		randomize()
		s = randi() % 1000000
	seed_v = s
	rng.seed = s

func is_boss() -> bool:
	return level_i >= Floors.LEVELS_PER_FLOOR

# numero progressivo dello stadio (0..11): primati e difficolta'
func depth() -> int:
	return floor_i * (Floors.LEVELS_PER_FLOOR + 1) + level_i

func label() -> String:
	var f := "Piano %s" % Floors.ROMAN[floor_i]
	if is_boss():
		return "%s · %s" % [f, Floors.info(floor_i)["boss_name"]]
	return "%s · Livello %d" % [f, level_i + 1]

# passa allo stadio successivo; false = la discesa e' finita
func advance() -> bool:
	curse = ""
	if is_boss():
		if floor_i >= Floors.COUNT - 1:
			return false
		floor_i += 1
		level_i = 0
	else:
		level_i += 1
	return true

# seme del livello corrente (stesso seme di discesa = stessi livelli)
func stage_seed() -> int:
	return hash("%d:%d:%d" % [seed_v, floor_i, level_i])

# ---------- inventario ----------
func has(id: String) -> bool:
	return items.has(id)

func has_power(id: String) -> bool:
	return powers.has(id)

func add_ossa(n: int) -> void:
	var v := roundi(float(n) * ossa_mul())
	ossa += v
	ossa_total += v

func add_cenere(n: int) -> void:
	cenere_resto += float(n) * cenere_mul()             # i decimi dei bonus non vanno persi
	var v := int(cenere_resto + 0.0001)
	cenere += v
	cenere_resto -= float(v)

func spend(price: int) -> bool:
	if ossa < price:
		return false
	ossa -= price
	return true

# ---------- modificatori ----------
func damage_mul() -> float:
	var m := 1.0
	if has("boia"):
		m += 0.25
	if has("corona"):
		m += 0.5
	if has("maschera"):
		m += 0.6
	return m

func crit_chance() -> float:
	return 0.2 if has("occhio") else 0.0

func hp_bonus() -> int:
	var n := Meta.level("vigore")
	if has("cuore"):
		n += 2
	if has("corona"):
		n += 1
	if has("maschera"):
		n -= 2
	if has("patto"):
		n -= 1
	return n

func max_mana() -> float:
	return BASE_MANA + Meta.level("pozzo") * 10.0 + (30.0 if has("ampolla") else 0.0)

func regen_mul() -> float:
	var m := 1.0
	if has("calamaio"):
		m += 0.4
	if has("patto"):
		m += 1.0
	return m

func speed_mul() -> float:
	return 1.15 if has("stivali") else 1.0

func ossa_mul() -> float:
	var m := 1.0
	if has("teschio"):
		m += 0.5
	if has("avidita"):
		m *= 2.0
	if curse == "orda":
		m *= 1.5
	return m

func price_mul() -> float:
	var m := 1.0 - 0.15 * Meta.level("mercante")
	return m * (0.7 if has("obolo") else 1.0)

func cenere_mul() -> float:
	var m := 1.0 + 0.15 * Meta.level("fame")
	return m * (1.25 if curse == "notte" else 1.0)

func enemy_hp_mul() -> float:
	return float(Floors.info(floor_i)["hp"]) * (1.3 if has("avidita") else 1.0)

# i nemici si fanno piu' coriacei scendendo; i boss hanno gia' la vita del loro piano
func toughen(e: Enemy) -> void:
	var m := 1.0
	if e is BossBase:
		if has("avidita"):
			m = 1.3
	else:
		m = enemy_hp_mul()
	if m != 1.0:
		e.max_hp = roundi(e.max_hp * m)
		e.hp = e.max_hp
