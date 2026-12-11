class_name EnemyFactory
extends RefCounted
# Crea un nemico dal nome del tipo e lo aggiunge al mondo.

static func make(g: Game, kind: String, feet: Vector2, dormant: bool) -> Enemy:
	match kind:
		"boss":
			var bs := Boss.new()
			g.world.add_child(bs)
			bs.setup(g, feet)
			return bs
		"digger":
			var dg := Digger.new()
			g.world.add_child(dg)
			dg.setup(g, feet)
			return dg
		"lady":
			var ld := Lady.new()
			g.world.add_child(ld)
			ld.setup(g, feet)
			return ld
		"echo":
			var ec := LadyEcho.new()
			g.world.add_child(ec)
			ec.setup(g, feet)
			return ec
		"wyrm":
			var wy := Wyrm.new()
			g.world.add_child(wy)
			wy.setup(g, feet)
			return wy
		"ghost":
			var gh := Ghost.new()
			g.world.add_child(gh)
			gh.setup(g, feet)
			return gh
		"colossus":
			var co := Colossus.new()
			g.world.add_child(co)
			co.setup(g, feet)
			return co
		"bat":
			var bt := BatFoe.new()
			g.world.add_child(bt)
			bt.setup(g, feet)
			return bt
		"bomber":
			var bm := Bomber.new()
			g.world.add_child(bm)
			bm.setup(g, "bomber", feet, dormant)
			bm.bones = false
			return bm
		_:
			var sk := Skeleton.new()
			g.world.add_child(sk)
			var k := kind if kind in ["warrior", "archer", "shield", "rifle"] else "warrior"
			sk.setup(g, k, feet, dormant)
			return sk
