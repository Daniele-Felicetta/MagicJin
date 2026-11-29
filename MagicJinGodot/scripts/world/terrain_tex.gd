class_name TerrainTex
extends RefCounted
# Texture di occupazione per gli shader del terreno (1 texel = 1 tile).
# R = solido (255/0), G = materiale * 80, B = interno (muro di fondo), A = profondità nella roccia (tile * 20).

static func build(d: LevelData) -> ImageTexture:
	return ImageTexture.create_from_image(image(d))

# ricostruisce la texture esistente dopo che alcune tile sono cambiate (muri incrinati che saltano)
static func refresh(tex: ImageTexture, d: LevelData) -> void:
	tex.update(image(d))

static func image(d: LevelData) -> Image:
	var w := d.w
	var h := d.h
	var depth := PackedFloat32Array()
	depth.resize(w * h)
	var big := 1000.0
	for y in h:
		for x in w:
			depth[y * w + x] = big if d.t[y * w + x] == LevelData.T_SOLID else 0.0
	# due passate chamfer (distanza dal tile aperto più vicino)
	for y in h:
		for x in w:
			var i := y * w + x
			if depth[i] == 0.0:
				continue
			var v: float = depth[i]
			if x > 0:
				v = minf(v, depth[i - 1] + 1.0)
			if y > 0:
				v = minf(v, depth[i - w] + 1.0)
			if x > 0 and y > 0:
				v = minf(v, depth[i - w - 1] + 1.414)
			if x < w - 1 and y > 0:
				v = minf(v, depth[i - w + 1] + 1.414)
			depth[i] = v
	for y in range(h - 1, -1, -1):
		for x in range(w - 1, -1, -1):
			var i := y * w + x
			if depth[i] == 0.0:
				continue
			var v: float = depth[i]
			if x < w - 1:
				v = minf(v, depth[i + 1] + 1.0)
			if y < h - 1:
				v = minf(v, depth[i + w] + 1.0)
			if x < w - 1 and y < h - 1:
				v = minf(v, depth[i + w + 1] + 1.414)
			if x > 0 and y < h - 1:
				v = minf(v, depth[i + w - 1] + 1.414)
			depth[i] = v
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var i := y * w + x
			var solid := d.t[i] == LevelData.T_SOLID
			var r := 1.0 if solid else 0.0
			var g := float(d.mat[i]) * 80.0 / 255.0
			var b := float(d.inner[i])
			var a := clampf(depth[i] * 20.0 / 255.0, 0.0, 1.0)
			img.set_pixel(x, y, Color(r, g, b, a))
	return img
