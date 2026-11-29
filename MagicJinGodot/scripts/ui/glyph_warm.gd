class_name GlyphWarm
extends Control
# Un carattere si rasterizza la prima volta che compare, e per i titoli grandi con contorno sono parecchi millisecondi
# a lettera (su uno schermo 4K un banner nuovo come "Il Re si infuria!" bloccava il gioco per oltre 100 ms).
# Qui i caratteri dei banner si "scaldano" in anticipo, poco alla volta, disegnandoli fuori dallo schermo: ad ogni
# immagine se ne rasterizza uno (o qualcuno in piu' se costano poco). Si riparte quando la finestra cambia scala.

const CHARS := "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 àèéìòùÀÈ!.,:;'-/%·"
const SIZE := 92            # corpo e contorno del banner (vedi Hud._banner)
const OUTLINE := 10
const BUDGET_US := 3000

var queue: PackedInt32Array = PackedInt32Array()
var batch: Array = []        # caratteri da disegnare in questa immagine

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	restart()

func restart() -> void:
	queue.clear()
	for i in CHARS.length():
		queue.append(i)
	set_process(true)

func _process(_dt: float) -> void:
	if queue.is_empty():
		set_process(false)
		return
	batch.clear()
	queue_redraw()

func _draw() -> void:
	if queue.is_empty():
		return
	var f := UiFont.title()
	var t0 := Time.get_ticks_usec()
	while not queue.is_empty():
		var i := queue[queue.size() - 1]
		queue.resize(queue.size() - 1)
		var s := CHARS.substr(i, 1)
		var p := Vector2(-9000.0, -9000.0)          # fuori dallo schermo: i comandi si creano (e il carattere si rasterizza) ma non si vedono
		draw_string_outline(f, p, s, 0, -1.0, SIZE, OUTLINE, Color(0, 0, 0, 0.01))
		draw_string(f, p, s, 0, -1.0, SIZE, Color(1, 1, 1, 0.01))
		if Time.get_ticks_usec() - t0 > BUDGET_US:
			break
