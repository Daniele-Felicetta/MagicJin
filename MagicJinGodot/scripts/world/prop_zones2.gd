class_name PropZones2
extends RefCounted
# Piazzamento zone C (ossario) e D (sala del re).

const BACK := Cfg.Z_BACKPROP
const MID := Cfg.Z_PROP

static func zone_c(b: PropBuild) -> void:
	for s in [[138.0, 5.0, 380.0], [152.5, 7.0, 420.0], [171.0, 6.0, 400.0]]:
		b.ground("skullwall", s[0], BACK, {"w": s[1] * 64.0, "h": s[2]})
	for r in [[133.5, 380.0, 620.0], [161.5, 380.0, 560.0], [175.0, 300.0, 600.0]]:
		b.ground("ribs", r[0], BACK, {"w": r[1], "h": r[2]})
	for t in [[131.5, 1740.0], [136.0, 1740.0], [139.0, 1740.0], [152.0, 1740.0], [155.5, 1740.0],
			[160.5, 1650.0], [166.0, 1740.0], [170.5, 1740.0], [174.0, 1740.0]]:
		b.torch(t[0], t[1], 0, Color(0.95, 0.78, 0.5), 1.3, 660.0)
	b.pit(144.5, 2400.0, 600.0, Color(0.4, 1.0, 0.7))
	b.lantern(143.0, 250.0)
	b.lantern(148.0, 290.0)
	for tx in [132.0, 137.5, 151.5, 154.5, 165.5, 172.5, 175.0]:
		b.ground("bones", tx, MID)
	for tx in [135.5, 153.2, 160.5, 174.2]:
		b.candles(tx)
	b.crystal(163.0, PropBuild.GREEN)
	b.ground("urn", 130.5, MID)
	b.ground("urn", 156.0, MID)
	var rr := PropArt.rng_for(91)
	for tx in [134, 142, 156, 166]:
		b.add("cobweb", (tx + 0.5) * 64.0, b.ceil_y(tx), BACK, {"size": 120.0 + rr.randf() * 60.0, "flip": 1.0 if tx % 4 == 2 else -1.0})

static func zone_d(b: PropBuild) -> void:
	b.ground("throne", 206.0, BACK, {"e": PropBuild.em(PropBuild.VIOLET, 0.8, 760.0, [], 1.0, 0, false, -300.0)})
	for tx in [182, 190, 198, 213]:
		var h := b.floor_y(tx) - b.ceil_y(tx)
		b.ground("pillar", tx, BACK, {"h": h, "w": 90.0})
	for tx in [186.5, 194.5, 202.0, 210.5]:
		b.hang("banner", tx, {"h": 380.0})
	b.brazier(181.2, 1, PropBuild.GREEN, 1.35, 820.0)
	b.brazier(191.5, 2, PropBuild.VIOLET, 1.35, 820.0)
	b.brazier(201.0, 1, PropBuild.GREEN, 1.35, 820.0)
	b.brazier(212.5, 2, PropBuild.VIOLET, 1.35, 820.0)
	b.chandelier(197.0, 100.0)
	for tx in [184.0, 189.0, 194.0, 200.0, 204.5, 209.5]:
		b.torch(tx, 1520.0, 1, PropBuild.GREEN, 1.15, 700.0)
	var rr := PropArt.rng_for(113)
	for tx in [180, 186, 192, 200, 208, 213]:
		b.add("cobweb", (tx + 0.5) * 64.0, b.ceil_y(tx), BACK, {"size": 120.0 + rr.randf() * 60.0, "flip": 1.0 if tx % 4 == 0 else -1.0})
	for tx in [183.0, 195.0, 199.5, 208.0]:
		b.ground("bones", tx, MID)
	b.ground("coffin", 188.5, MID, {"w": 140.0, "h": 60.0, "tilt": 0.04})
