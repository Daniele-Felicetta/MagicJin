class_name Redraw
extends RefCounted
# I disegni personalizzati (_draw in GDScript) sono la parte piu' costosa del gioco. Godot esegue i disegni "in sospeso"
# alla fine di OGNI passo di fisica (120 al secondo): chiamare queue_redraw() dentro i passi faceva rifare tutto fino a
# 8 volte per immagine, e anche per gli scheletri lontani. Qui si segna soltanto "da ridisegnare"; Game._process
# ridisegna UNA volta per immagine e salta gli oggetti locali che stanno fuori dallo schermo.
#
# Sugli schermi veloci (100 Hz e oltre) ci sono meno di 10 ms per immagine: le cose che cambiano piano (la posa degli
# scheletri, le fiamme, l'interfaccia) si ridisegnano una volta ogni due immagini ("stride" = 2), alternando i nodi per
# non concentrare il lavoro in un'immagine sola. Con meno di ~80 immagini al secondo si ridisegna sempre tutto.

static var _local: Dictionary = {}    # oggetti posizionati nel mondo: si ridisegnano solo se vicini alla camera
static var _always: Dictionary = {}   # strati che disegnano in coordinate del mondo (particelle, detriti) o sempre visibili
static var _lazy: Dictionary = {}     # come _local, ma a meta' frequenza quando l'immagine dura poco (restano in attesa del proprio turno)
static var drawn := 0                 # quanti ridisegni nell'ultima immagine (per le statistiche)
static var skipped := 0               # quanti saltati perche' fuori schermo
static var stride := 1                # 1 = ogni immagine, 2 = una ogni due
static var dt_avg := 0.0167
static var _last_us := 0
static var view := Rect2(-1.0e6, -1.0e6, 2.0e6, 2.0e6)   # campo visivo (con margine) in coordinate del mondo, aggiornato a ogni immagine: chi disegna molti pezzi salta quelli fuori schermo

static func req(n: CanvasItem) -> void:
	_local[n] = true

static func req_always(n: CanvasItem) -> void:
	_always[n] = true

# come req, ma puo' aspettare il suo turno (pose di scheletri e simili)
static func req_lazy(n: CanvasItem, same_turn_as: Object = null) -> void:
	_lazy[n] = int((same_turn_as if same_turn_as != null else n).get_instance_id())   # chi ha lo stesso "turno" si ridisegna insieme

# per i nodi che si ridisegnano da soli a ogni immagine (fiamme, interfaccia): chiamare al posto di queue_redraw()
static func lazy(n: CanvasItem) -> void:
	if stride <= 1 or (Engine.get_frames_drawn() + int(n.get_instance_id())) % stride == 0:
		n.queue_redraw()

# tempo medio per immagine (reale, non rallentato dagli effetti di "slow motion") -> ogni quante immagini ridisegnare
# le cose lente, con un po' di isteresi. Da chiamare una volta per immagine.
static func update_stride() -> void:
	var now := Time.get_ticks_usec()
	if _last_us > 0:
		dt_avg = lerpf(dt_avg, minf(float(now - _last_us) / 1000000.0, 0.05), 0.05)
	_last_us = now
	if stride == 1 and dt_avg < 0.0115:
		stride = 2
	elif stride == 2 and dt_avg > 0.0135:
		stride = 1

# view: rettangolo visibile (con margine) in coordinate del mondo
static func flush(vw: Rect2) -> void:
	view = vw
	drawn = 0
	skipped = 0
	for n in _always:
		if is_instance_valid(n) and n.is_inside_tree():
			n.queue_redraw()
			drawn += 1
	_always.clear()
	for n in _local:
		if not is_instance_valid(n) or not n.is_inside_tree():
			continue
		if view.has_point(n.global_position):
			n.queue_redraw()
			drawn += 1
		else:
			skipped += 1
	_local.clear()
	var frame := Engine.get_frames_drawn()
	var done: Array = []
	for n in _lazy:
		if not is_instance_valid(n) or not n.is_inside_tree():
			done.append(n)
			continue
		if not view.has_point(n.global_position):
			skipped += 1
			continue
		if stride <= 1 or (frame + int(_lazy[n])) % stride == 0:
			n.queue_redraw()
			drawn += 1
			done.append(n)
	for n in done:
		_lazy.erase(n)
