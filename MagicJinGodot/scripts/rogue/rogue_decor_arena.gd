class_name RogueDecorArena
extends RefCounted
# Scenografia delle quattro arene dei boss.

const T := 64.0
const BACK := Cfg.Z_BACKPROP
const MID := Cfg.Z_PROP

static func build(b: PropBuild) -> void:
	var d := b.d
	var boss: String = d.arena.get("boss", "king")
	var fy: float = d.arena.get("floor", 17.0 * T)
	var cy: float = d.arena.get("ceil", 4.0 * T)
	if boss == "digger":
		_cemetery(b, fy)
		return
	_entrance(b, fy)
	for tx in [12.0, 24.0, 36.0, 46.5]:
		b.add("pillar", tx * T, fy, BACK, {"h": fy - cy, "w": 80.0})
	for tx in [18.0, 30.0, 42.0]:
		b.add("banner", tx * T, cy, BACK, {"h": 340.0})
	var rng := PropArt.rng_for(211)
	for tx in [11.0, 25.0, 39.0, 48.0]:
		b.add("cobweb", tx * T, cy, BACK, {"size": 120.0 + rng.randf() * 60.0, "flip": -1.0 if tx > 40.0 else 1.0})
	match boss:
		"lady":
			for tx in [20.0, 40.0]:
				_chandelier(b, tx, cy)
			for tx in [15.0, 21.5, 33.5, 40.5]:
				b.add("niche", tx * T, fy, BACK, {"w": 96.0, "h": 180.0})
			for tx in [13.5, 22.5, 36.5, 45.5]:
				RogueDecor.candles(b, tx * T, fy)
			RogueDecor.crystal(b, 29.5 * T, fy, PropBuild.VIOLET)
			for tx in [14.0, 28.0, 32.0, 44.0]:
				RogueDecor.torch(b, tx * T, fy - 300.0, 2, PropBuild.VIOLET)
		"wyrm":
			for tx in [18.0, 40.0]:
				b.add("skullwall", tx * T, fy, BACK, {"w": 6.0 * T, "h": 430.0})
			for s in [[14.0, 340.0], [30.0, 400.0], [44.0, 320.0]]:
				b.add("ribs", s[0] * T, fy, BACK, {"w": s[1], "h": 560.0})
			for tx in [22.0, 36.0]:
				RogueDecor.lantern(b, tx * T, cy, 280.0, 1, PropBuild.GREEN)
			for tx in [13.0, 20.5, 27.0, 34.5, 41.0, 46.0]:
				b.add("bones", tx * T, fy, MID)
			for tx in [12.5, 28.0, 34.0, 45.0]:
				RogueDecor.torch(b, tx * T, fy - 300.0, 1, PropBuild.GREEN)
		_:
			b.add("throne", 46.2 * T, fy, BACK, {"e": PropBuild.em(PropBuild.VIOLET, 0.9, 760.0, [], 1.0, 0, false, -300.0)})
			_chandelier(b, 29.5, cy)
			RogueDecor.brazier(b, 12.0 * T, fy, 1, PropBuild.GREEN)
			RogueDecor.brazier(b, 22.0 * T, fy, 2, PropBuild.VIOLET)
			RogueDecor.brazier(b, 34.0 * T, fy, 1, PropBuild.GREEN)
			RogueDecor.brazier(b, 44.0 * T, fy, 2, PropBuild.VIOLET)
			for tx in [16.0, 27.0, 33.0, 42.0]:
				RogueDecor.torch(b, tx * T, fy - 320.0, 1, PropBuild.GREEN)
			for tx in [19.0, 31.5, 39.0]:
				b.add("bones", tx * T, fy, MID)

static func _entrance(b: PropBuild, fy: float) -> void:
	RogueDecor.torch(b, 3.5 * T, fy - 230.0)
	RogueDecor.torch(b, 8.0 * T, fy - 230.0)
	RogueDecor.candles(b, 5.5 * T, fy)
	b.add("urn", 8.6 * T, fy, MID)

static func _chandelier(b: PropBuild, tx: float, cy: float) -> void:
	var fl: Array = []
	for k in 5:
		fl.append(Vector2(-100.0 + k * 50.0, 222.0))
	b.add("chandelier", tx * T, cy, BACK, {"r": 100.0, "e": PropBuild.em(PropBuild.VIOLET, 1.2, 920.0, fl, 0.5, 2, true, 214.0)})

static func _cemetery(b: PropBuild, fy: float) -> void:
	var rng := PropArt.rng_for(59)
	for tx in [2.8, 11.8, 15.0, 17.5, 22.0, 26.5, 31.0, 35.5, 40.0, 42.5, 46.0]:
		b.add("grave", tx * T, fy, MID, {"v": rng.randi() % 3})
	for t in [[5.5, 380.0], [14.0, 430.0], [28.0, 360.0], [39.0, 440.0], [47.0, 400.0]]:
		b.add("tree", t[0] * T, fy, BACK, {"h": t[1]})
	for f in [[19.5, 4], [33.0, 5], [45.0, 3]]:
		b.add("fence", f[0] * T, fy, BACK, {"n": f[1]})
	for tx in [7.5, 24.0, 44.0]:
		b.add("lamp", tx * T, fy, MID, {"e": PropBuild.em(PropBuild.WARM, 1.25, 640.0, [Vector2(44, -178)], 0.55, 0, true, -198.0)})
	for tx in [12.5, 29.5, 37.0]:
		RogueDecor.candles(b, tx * T, fy)
	b.wisp(20.0, fy - 220.0)
	b.wisp(38.0, fy - 160.0)
	RogueDecor.brazier(b, 8.2 * T, fy, 1, PropBuild.GREEN)
	RogueDecor.brazier(b, 11.6 * T, fy, 1, PropBuild.GREEN)
