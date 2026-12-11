class_name SkelGlow
extends Node2D
# Parti emissive dello scheletro: occhi, nucleo di anima nel torace, rune dello scudo.

var view: SkelView

func _draw() -> void:
	var v := view
	if v == null or v.e == null or v.e.dead or v.e.rise > 0.25:
		return
	var tex := U.glow_tex()
	var e := v.e
	var s := v.s
	var f := v.fv
	var sk := v.Lc(v.skull)
	var ps := e.pose_state()
	var col := Color(1.0, 0.2, 0.15) if (ps == "windup" or ps == "windup2") else v.eye_col
	var flick := 0.88 + 0.12 * sin(v.tt * 13.0 + e.t)
	for i in 2:
		var ep := sk + Vector2((5.0 + i * 1.0 - 2.0) * f * s * 1.0 + 2.0 * f * s * (1.0 - float(i)), -1.2 * s)
		if i == 1:
			ep = sk + Vector2(2.0 * f * s, -1.4 * s)
		var r := (4.6 if i == 0 else 3.2) * s * flick
		draw_texture_rect(tex, Rect2(ep.x - r, ep.y - r, r * 2.0, r * 2.0), false, Color(col.r * 1.5, col.g * 1.5, col.b * 1.5, 0.95 if i == 0 else 0.5))
		if i == 0:
			var rh := r * 2.8
			draw_texture_rect(tex, Rect2(ep.x - rh, ep.y - rh, rh * 2.0, rh * 2.0), false, Color(col.r, col.g, col.b, 0.16))
	# luce verdastra dentro la gabbia toracica del re
	if v.kind == "king":
		var c := v.Lc(v.chest + Vector2(4.0, -18.0))
		var r2 := 15.0 * s * (0.9 + 0.1 * sin(v.tt * 4.0))
		draw_texture_rect(tex, Rect2(c.x - r2, c.y - r2, r2 * 2.0, r2 * 2.0), false, Color(0.2, 1.0, 0.5, 0.32))
		var cs := 5.5 * s
		draw_texture_rect(tex, Rect2(c.x - cs, c.y - cs, cs * 2.0, cs * 2.0), false, Color(1.0, 2.0, 1.3, 0.8))
	if v.kind == "shield":
		var h := v.Lc(v.hand_f) + Vector2(7.0 * f * s, -2.0 * s)
		draw_texture_rect(tex, Rect2(h.x - 12, h.y - 12, 24, 24), false, Color(0.7, 0.3, 1.6, 0.7))
	elif v.kind == "rifle":
		SkelRifleArt.glow(v, self)
	elif v.kind == "bomber":
		BomberArt.glow(v, self)
	elif v.kind == "digger":
		DiggerArt.glow(v, self)
