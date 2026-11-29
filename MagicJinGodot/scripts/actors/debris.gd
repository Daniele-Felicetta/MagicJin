class_name Debris
extends Node2D
# Ossa e frammenti che rimbalzano sul terreno quando uno scheletro si distrugge.

var level: Level
var n := 0
const CAP := 128
var pos := PackedVector2Array()
var vel := PackedVector2Array()
var rot := PackedFloat32Array()
var vrot := PackedFloat32Array()
var size := PackedFloat32Array()
var kind := PackedByteArray()      # 0 osso lungo, 1 costola, 2 cranio, 3 frammento, 4 bacino
var life := PackedFloat32Array()
var rest := PackedByteArray()

func _ready() -> void:
	z_index = Cfg.Z_ENEMY + 1
	pos.resize(CAP)
	vel.resize(CAP)
	rot.resize(CAP)
	vrot.resize(CAP)
	size.resize(CAP)
	kind.resize(CAP)
	life.resize(CAP)
	rest.resize(CAP)

func add(p: Vector2, v: Vector2, k: int, sz: float) -> void:
	var i := n
	if n >= CAP:
		i = randi() % CAP
	else:
		n += 1
	pos[i] = p
	vel[i] = v
	rot[i] = randf() * TAU
	vrot[i] = randf_range(-14.0, 14.0)
	size[i] = sz
	kind[i] = k
	life[i] = randf_range(6.5, 11.0)
	rest[i] = 0

func skeleton_burst(m: Vector2, push: float, big: bool) -> void:
	var sc := 1.9 if big else 1.0
	var cnt := 40 if big else 1
	for rep in cnt:
		var jit := Vector2(randf_range(-30, 30), randf_range(-60, 40)) * (sc if big else 0.0)
		add(m + jit + Vector2(0, -34 * sc), Vector2(randf_range(-260, 260) + push, randf_range(-640, -280)), 2, 11.0 * sc)
		for k in 2:
			add(m + jit + Vector2(randf_range(-8, 8), 14 * sc), Vector2(randf_range(-300, 300) + push, randf_range(-520, -120)), 0, randf_range(22, 28) * sc)
			add(m + jit + Vector2(randf_range(-8, 8), 30 * sc), Vector2(randf_range(-300, 300) + push, randf_range(-480, -100)), 0, randf_range(20, 26) * sc)
		for k in 3:
			add(m + jit + Vector2(randf_range(-10, 10), -20 * sc), Vector2(randf_range(-300, 300) + push, randf_range(-560, -140)), 1, randf_range(12, 17) * sc)
		add(m + jit + Vector2(0, 8 * sc), Vector2(randf_range(-200, 200) + push, randf_range(-380, -80)), 4, 9.0 * sc)
		for k in 4:
			add(m + jit + Vector2(randf_range(-12, 12), randf_range(-30, 30) * sc), Vector2(randf_range(-340, 340) + push, randf_range(-600, -80)), 3, randf_range(4, 8) * sc)

func tick(dt: float) -> void:
	var i := 0
	while i < n:
		life[i] -= dt
		if life[i] <= 0.0:
			var l := n - 1
			if i != l:
				pos[i] = pos[l]; vel[i] = vel[l]; rot[i] = rot[l]; vrot[i] = vrot[l]
				size[i] = size[l]; kind[i] = kind[l]; life[i] = life[l]; rest[i] = rest[l]
			n -= 1
			continue
		if rest[i] == 0:
			var v := vel[i]
			v.y += 2600.0 * dt
			var p := pos[i]
			var np := p + v * dt
			var r := size[i] * 0.3
			if level.solid_px(np.x, p.y):
				v.x *= -0.4
				np.x = p.x
			if v.y > 0.0 and level.ground_at(floori(p.x / 64.0), floori((np.y + r) / 64.0)):
				v.y *= -0.38
				v.x *= 0.72
				np.y = p.y
				vrot[i] *= 0.55
				if absf(v.y) < 90.0:
					v.y = 0.0
					if absf(v.x) < 30.0:
						rest[i] = 1
			elif v.y < 0.0 and level.solid_px(np.x, np.y - r):
				v.y *= -0.3
				np.y = p.y
			vel[i] = v
			pos[i] = np
			rot[i] += vrot[i] * dt
		i += 1
	if n > 0 or drawn_n > 0:
		Redraw.req_always(self)
	drawn_n = n

var drawn_n := 0

func _draw() -> void:
	var vw := Redraw.view
	for i in n:
		if not vw.has_point(pos[i]):
			continue          # fuori schermo: inutile costruire il disegno (con tanti frammenti costava fino a 2 ms per immagine)
		var a := minf(1.0, life[i] / 1.5)
		draw_set_transform(pos[i], rot[i], Vector2.ONE * maxf(a, 0.02))
		var s := size[i]
		match kind[i]:
			0:
				# osso semplificato (una linea e due nodi): a questa grandezza non si distingue da BoneArt.bone, ma costa la meta'
				draw_line(Vector2(-s * 0.5, 0.0), Vector2(s * 0.5, 0.0), BoneArt.BONE, 4.0)
				draw_circle(Vector2(-s * 0.5, 0.0), 3.0, BoneArt.BONE)
				draw_circle(Vector2(s * 0.5, 0.0), 2.9, BoneArt.BONE)
			1:
				draw_arc(Vector2.ZERO, s * 0.6, -0.2, 2.4, 8, BoneArt.BONE, 2.6)
			2:
				BoneArt.skull(self, Vector2.ZERO, 1.0, 0.3, 0.0)
			4:
				BoneArt.pelvis(self, Vector2.ZERO, 1.0)
			_:
				draw_circle(Vector2.ZERO, s * 0.5, BoneArt.BONE)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
