class_name PropZones
extends RefCounted
# Piazzamento zone A (cimitero) e B (catacombe).

const BACK := Cfg.Z_BACKPROP
const MID := Cfg.Z_PROP

static func zone_a(b: PropBuild) -> void:
	for g in [[4, 0], [7, 1], [10, 2], [13, 0], [16, 1], [19, 2], [28, 1], [35, 2], [37, 0], [39, 1], [51, 0], [53, 2], [55, 1]]:
		b.ground("grave", g[0], MID, {"v": g[1]})
	b.ground("grave", 24, MID, {"v": 0}, 30)
	b.ground("grave", 45, MID, {"v": 1})
	for t in [[5.0, 360], [15.5, 410], [27.0, 330], [36.0, 390], [41.0, 300], [50.5, 420], [58.0, 340]]:
		b.ground("tree", t[0], BACK, {"h": float(t[1])})
	for f in [[8.0, 5], [20.5, 4], [52.0, 5]]:
		b.ground("fence", f[0], BACK, {"n": f[1]})
	for tx in [9.5, 29.3, 49.5]:
		b.lamp(tx)
	for tx in [8.0, 19.9, 37.8]:
		b.candles(tx)
	b.wisp(14.0, 1900.0)
	b.wisp(33.0, 1960.0)
	b.wisp(47.0, 1700.0)
	b.add("arch", 3898.0, b.floor_y(60), BACK, {"w": 300.0, "h": 300.0})
	b.pit(31.5, 2250.0, 200.0, Color(0.9, 0.25, 0.3), false)
	b.brazier(59.0, 0, PropBuild.FIRE, 1.5, 760.0)
	b.brazier(62.0, 0, PropBuild.FIRE, 1.5, 760.0)

static func zone_b(b: PropBuild) -> void:
	var rr := PropArt.rng_for(77)
	for tx in [66, 74, 80, 93, 106, 117, 124]:
		var h := b.floor_y(tx) - b.ceil_y(tx)
		b.ground("pillar", tx, BACK, {"h": h, "w": 70.0})
		var side := 1.0 if tx % 2 == 0 else -1.0
		b.add("cobweb", (tx + 0.5) * 64.0 + side * 38.0, b.ceil_y(tx), BACK, {"size": 110.0 + rr.randf() * 50.0, "flip": side})
	for tx in [67.5, 71.5, 81.5, 90.5, 108.5, 113.5, 121.5]:
		b.ground("niche", tx, BACK, {"w": 96.0, "h": 170.0})
	for t in [[68.0, 1850.0], [72.0, 1850.0], [77.5, 1850.0], [83.0, 1850.0], [88.0, 1790.0], [92.5, 1850.0],
			[99.5, 1850.0], [104.5, 1850.0], [110.0, 1850.0], [115.0, 1850.0], [120.0, 1850.0], [125.5, 1850.0]]:
		b.torch(t[0], t[1])
	b.pit(77.0, 2400.0, 190.0)
	b.pit(99.5, 2400.0, 480.0)
	b.lantern(77.0, 300.0)
	b.lantern(99.5, 330.0)
	for tx in [70.5, 82.5, 95.0, 114.0, 122.0]:
		b.hang("banner", tx, {"h": 300.0})
	for tx in [67.0, 73.0, 91.0, 108.8, 118.0, 124.5]:
		b.ground("bones", tx, MID)
	b.ground("coffin", 75.0, MID, {"w": 130.0, "h": 56.0, "tilt": 0.06})
	b.ground("coffin", 122.2, MID, {"w": 130.0, "h": 56.0, "tilt": -0.05})
	b.ground("urn", 65.6, MID)
	b.ground("urn", 94.4, MID)
	b.crystal(105.5, PropBuild.VIOLET)
	b.crystal(119.5, PropBuild.VIOLET)
	b.candles(87.0)
	b.candles(113.0)
