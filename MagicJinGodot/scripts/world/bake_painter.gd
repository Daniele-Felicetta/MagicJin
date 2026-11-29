class_name BakePainter
extends Node2D
# Disegna una volta sola un elemento di scena fermo dentro un SubViewport (UPDATE_ONCE): il risultato diventa una texture,
# cosi' gli elementi con migliaia di comandi di disegno (le pareti di teschi) costano un solo comando per immagine.

var prop: Prop

func _draw() -> void:
	if prop != null:
		prop.paint(self)
