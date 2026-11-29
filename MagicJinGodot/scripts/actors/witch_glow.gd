class_name WitchGlow
extends Node2D
# Parti emissive della necromante (additive, non illuminate): occhio nell'orbita, anima nel petto, orbe del bastone,
# bagliore della bocca, aura spettrale e luce di bordo che stacca la sagoma dagli sfondi scuri.

var view: WitchView

func _draw() -> void:
	var v := view
	if v == null or v.w == null:
		return
	var w := v.w
	var tex := U.glow_tex()
	var o := w.position
	var t := v.tt
	var col := v.spell_col
	WitchHead.setup(v)
	# immagini residue del Passo d'ombra: sagome viola che svaniscono
	for tr in v.trail:
		var k := 1.0 - float(tr[2]) / 0.3
		var p: Vector2 = (tr[0] as Vector2) - o
		var tf: float = float(tr[1])
		var tc := Color(0.55, 0.35, 1.0, 0.36 * k * k)
		WitchArt.fan(self, PackedVector2Array([p + Vector2(-13.0 * tf, 0.0), p + Vector2(-8.0 * tf, -62.0), p + Vector2(2.0 * tf, -90.0), p + Vector2(11.0 * tf, -58.0), p + Vector2(15.0 * tf, 0.0)]), tc)
		draw_circle(p + Vector2(3.0 * tf, -97.0), 11.0, Color(tc.r * 1.3, tc.g * 1.3, tc.b * 1.3, tc.a))
	# aura spettrale dietro il corpo
	var a_c := v.Lc(v.chest + Vector2(-2, 6))
	var pulse := 0.85 + 0.15 * sin(t * 2.3)
	var ar := 92.0 * pulse
	draw_texture_rect(tex, Rect2(a_c.x - ar, a_c.y - ar, ar * 2.0, ar * 2.0), false, Color(0.40, 0.22, 0.85, 0.20))
	# occhio nell'orbita vuota: tremola come una fiamma
	var ecol := col.lerp(Color.WHITE, 0.12)
	if w.charging:
		ecol = col.lerp(Color.WHITE, 0.3)
	var ep := WitchHead.eye_pos()
	var fl := 0.82 + 0.12 * sin(t * 13.0) + 0.06 * sin(t * 31.0)
	var dim := 1.0 - smoothstep(0.97, 1.0, fposmod(t * 0.31, 1.0)) * 0.85
	var r := 4.8 * fl * dim
	draw_texture_rect(tex, Rect2(ep.x - r * 2.6, ep.y - r * 2.6, r * 5.2, r * 5.2), false, Color(ecol.r, ecol.g, ecol.b, 0.22))
	draw_texture_rect(tex, Rect2(ep.x - r, ep.y - r, r * 2.0, r * 2.0), false, Color(ecol.r * 1.3, ecol.g * 1.3, ecol.b * 1.3, 0.85))
	var rc := r * 0.3
	draw_texture_rect(tex, Rect2(ep.x - rc, ep.y - rc, rc * 2.0, rc * 2.0), false, Color(1.8, 1.6, 1.7, 1.0))
	# anima che brucia nel petto, dietro le costole (prende il colore dell'ultimo incantesimo)
	var c := v.Lc(v.chest)
	var h := v.Lc(v.hip)
	var up := (c - h).normalized()
	var side := Vector2(up.y, -up.x) * v.fv
	var mid := c.lerp(h, 0.45) + side * 1.2
	var core := col.lerp(Color(0.6, 0.35, 1.0), 0.5)
	var cp := 0.8 + 0.2 * sin(t * 3.4) + 0.15 * (w.cast_t / 0.22 if w.cast_t > 0.0 else 0.0)
	var cr := 17.0 * cp
	draw_texture_rect(tex, Rect2(mid.x - cr, mid.y - cr, cr * 2.0, cr * 2.0), false, Color(core.r, core.g, core.b, 0.34))
	var cs := 7.0 * cp
	draw_texture_rect(tex, Rect2(mid.x - cs, mid.y - cs, cs * 2.0, cs * 2.0), false, Color(core.r * 1.7, core.g * 1.7, core.b * 1.7, 0.85))
	# bocca: la luce dell'incantesimo filtra tra i denti quando urla
	if v.jaw_open > 1.8:
		var mp := WitchHead.mouth_pos() + Vector2(0.0, v.jaw_open * 0.5)
		var mr := 3.0 + v.jaw_open * 1.7
		draw_texture_rect(tex, Rect2(mp.x - mr, mp.y - mr, mr * 2.0, mr * 2.0), false, Color(col.r * 1.4, col.g * 1.4, col.b * 1.4, 0.18 + 0.07 * v.jaw_open))
	# orbe sopra il teschio del bastone
	var tip := v.orb_pos()
	var charge := w.charge if w.charging else 0.0
	var flick := 0.9 + 0.1 * sin(t * 17.0) + 0.06 * sin(t * 41.0)
	var rr := (16.0 + charge * 26.0 + (6.0 if w.cast_t > 0.0 else 0.0)) * flick
	draw_texture_rect(tex, Rect2(tip.x - rr * 2.4, tip.y - rr * 2.4, rr * 4.8, rr * 4.8), false, Color(col.r, col.g, col.b, 0.38 + charge * 0.25))
	draw_texture_rect(tex, Rect2(tip.x - rr, tip.y - rr, rr * 2.0, rr * 2.0), false, Color(col.r * 1.8, col.g * 1.8, col.b * 1.8, 0.95))
	var orr := rr * 0.42
	draw_texture_rect(tex, Rect2(tip.x - orr, tip.y - orr, orr * 2.0, orr * 2.0), false, Color(2.6, 2.4, 2.5, 1.0))
	# occhio del teschio del bastone
	var sb := v.Lc(v.staff_butt)
	var st := v.Lc(v.staff_tip)
	var sd := (st - sb).normalized()
	var sn := sd.orthogonal()
	if sn.x * v.fv < 0.0:
		sn = -sn
	var se := st + sd * 4.2 + sn * 3.0
	draw_texture_rect(tex, Rect2(se.x - 4.0, se.y - 4.0, 8.0, 8.0), false, Color(col.r * 1.6, col.g * 1.6, col.b * 1.6, 0.8))
	# fascio di energia sulla mano libera mentre si carica
	if w.charging:
		var hb := v.Lc(v.hand_b)
		var hr := 10.0 + charge * 14.0
		draw_texture_rect(tex, Rect2(hb.x - hr, hb.y - hr, hr * 2.0, hr * 2.0), false, Color(col.r * 1.6, col.g * 1.6, col.b * 1.6, 0.6))
	# teschietto alla cintura
	var gp := h + side * 2.5 + Vector2(0.0, 4.0)
	draw_texture_rect(tex, Rect2(gp.x - 6, gp.y - 6, 12, 12), false, Color(0.7, 0.4, 1.4, 0.35 + 0.15 * sin(t * 3.0)))
	# luce di bordo viola: separa la sagoma dagli sfondi scuri
	var rim := Color(0.62, 0.42, 1.2, 0.5)
	var hem := PackedVector2Array()
	for i in v.skirt.size():
		hem.append(v.skirt[i].pts[2] - o)
	draw_polyline(hem, rim, 1.6)
	var tail := PackedVector2Array()
	for i in v.cloak.size():
		tail.append(v.cloak[i].pts[v.cloak[i].n - 1] - o)
	draw_polyline(tail, Color(0.7, 0.5, 1.3, 0.4), 1.4)
	var hood_edge := PackedVector2Array([WitchHead.P(0.0, -23.0), WitchHead.P(6.0, -20.2), WitchHead.P(11.5, -14.0), WitchHead.P(14.0, -6.0), WitchHead.P(13.6, 2.0), WitchHead.P(12.2, 8.0)])
	draw_polyline(hood_edge, Color(0.62, 0.42, 1.2, 0.5), 1.3)
	# dono "Sudario": un velo d'ombra gira attorno al corpo finche' e' pronto a parare un colpo
	if w.shroud_on:
		var sr := 76.0 + 4.0 * sin(t * 3.0)
		var cc := Vector2(0.0, -56.0)
		draw_texture_rect(tex, Rect2(cc.x - sr * 1.35, cc.y - sr * 1.35, sr * 2.7, sr * 2.7), false, Color(0.5, 0.3, 1.0, 0.14))
		draw_arc(cc, sr, t * 0.8, t * 0.8 + 4.2, 28, Color(0.75, 0.55, 1.5, 0.55), 2.0)
		draw_arc(cc, sr * 0.9, -t * 1.1, -t * 1.1 + 3.0, 24, Color(0.75, 0.55, 1.5, 0.35), 1.6)
