class_name Shot
extends RefCounted
# Salva screenshot dal viewport. Con HDR 2D il buffer è lineare: lo converto in sRGB per vederlo correttamente.

static var _lut: PackedByteArray = PackedByteArray()

static func _make_lut() -> void:
	_lut.resize(256)
	for i in 256:
		var l := float(i) / 255.0
		var s := l * 12.92 if l <= 0.0031308 else 1.055 * pow(l, 1.0 / 2.4) - 0.055
		_lut[i] = clampi(int(round(s * 255.0)), 0, 255)

static func grab(vp: Viewport) -> Image:
	var img: Image = vp.get_texture().get_image()
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	if _lut.is_empty():
		_make_lut()
	var d: PackedByteArray = img.get_data()
	var n := d.size()
	var i := 0
	while i < n:
		d[i] = _lut[d[i]]
		d[i + 1] = _lut[d[i + 1]]
		d[i + 2] = _lut[d[i + 2]]
		i += 4
	img.set_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, d)
	return img

static func save(vp: Viewport, name: String) -> int:
	var dir := ProjectSettings.globalize_path("res://shots")
	DirAccess.make_dir_recursive_absolute(dir)
	return grab(vp).save_png(dir + "/" + name + ".png")
