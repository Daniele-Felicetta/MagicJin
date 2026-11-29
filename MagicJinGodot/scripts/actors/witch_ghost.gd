class_name WitchGhost
extends Node2D
# Secondo passaggio additivo della strega: le parti chiare (viso, mani, capelli) brillano come uno spettro.

var view: WitchView

func _draw() -> void:
	var _p := Prof.t0()
	_draw_impl()
	Prof.add("WitchGhost", _p)

func _draw_impl() -> void:
	if view == null or view.w == null:
		return
	WitchArt.draw_solid(view, self)
