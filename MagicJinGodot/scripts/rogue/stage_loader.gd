class_name StageLoader
extends RefCounted
# Cambia il livello mentre si gioca: via nemici, oggetti ed effetti; nuovo terreno, nuova scenografia, nuovo popolamento.

static func apply(g: Game, d: LevelData) -> void:
	WorldBuilder.clear(g)
	g.fx.clear()
	g.epitaphs.clear()
	g.lore_ep = null
	g.level.set_data(d)
	# la scenografia (prop, luci, fiamme) si rifa' da capo, allo stesso posto nell'albero
	var idx := g.props.get_index()
	g.world.remove_child(g.props)
	g.props.queue_free()
	g.props = PropLayer.new()
	g.world.add_child(g.props)
	g.world.move_child(g.props, idx)
	g.props.build(g)
	g.props.set_shadows(Settings.quality > 0 and not g.args.has("noshadow"))
	g.fog.setup(g.level.terrain_view.occ_tex, Vector2(d.w, d.h))
	WorldBuilder.populate(g)
	g.floor_ref = d.start_px.y
	g.zone_idx = -1
	g.boss_state = 0
