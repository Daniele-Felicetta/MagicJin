shader_type canvas_item;
// Taglia tutto ciò che sta sotto una certa altezza del mondo (scheletri che emergono dal terreno).

uniform float clip_y = 1000000.0;
varying vec2 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	if (wp.y > clip_y) {
		discard;
	}
}
