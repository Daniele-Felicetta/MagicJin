class_name Prof
extends RefCounted
# Solo per le misure (--perf): quanto tempo si spende nelle funzioni di disegno, per classe.
# Uso:  var p := Prof.t0()  ...  Prof.add("Nome", p)      Fuori da --perf costa quasi niente (due chiamate statiche).

static var on := false
static var us := {}
static var cnt := {}

static func t0() -> int:
	return Time.get_ticks_usec() if on else 0

static func add(key: String, t: int) -> void:
	if on:
		us[key] = int(us.get(key, 0)) + (Time.get_ticks_usec() - t)
		cnt[key] = int(cnt.get(key, 0)) + 1

# una riga per secondo: "Chiave ms/immagine (volte/immagine)", dalla piu' costosa
static func take(frames: int) -> String:
	var n := float(maxi(frames, 1))
	var keys := us.keys()
	keys.sort_custom(func(a, b): return int(us[a]) > int(us[b]))
	var parts := PackedStringArray()
	for k in keys:
		parts.append("%s %.2f ms (x%.1f)" % [k, float(us[k]) / 1000.0 / n, float(cnt[k]) / n])
	us.clear()
	cnt.clear()
	return "   disegno: " + " | ".join(parts)
