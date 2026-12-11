class_name RunObjects
extends RefCounted
# Oggetti interattivi dei livelli della discesa (forzieri, bancarelle, grimori, fontane).

static func populate(g: Game) -> void:
	for o in g.level.data.objects:
		spawn(g, String(o[0]), o[1], o[2])

static func spawn(g: Game, type: String, pos: Vector2, params: Dictionary) -> Interact:
	var n: Interact
	match type:
		"chest":
			n = Chest.new()
		"stand":
			n = ShopStand.new()
		"grimoire":
			n = Grimoire.new()
		"fountain":
			n = Fountain.new()
	if n == null:
		return null
	g.world.add_child(n)
	n.setup(g, pos, params)
	g.interactables.append(n)
	return n

static func clear(g: Game) -> void:
	for n in g.interactables:
		if is_instance_valid(n):
			n.queue_free()
	g.interactables.clear()
	g.focus_interact = null
