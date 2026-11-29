shader_type canvas_item;
// Muro di fondo degli interni (catacombe, ossario, sala del re): scuro, incassato, con pilastri e nicchie.

#include "res://shaders/terrain_common.gdshaderinc"

uniform sampler2D occ : filter_nearest, repeat_disable;
uniform sampler2D occ_lin : filter_linear, repeat_disable;
uniform vec2 grid = vec2(216.0, 40.0);
uniform float tile = 64.0;
uniform float bright = 1.0;

varying vec2 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

float wall_h(vec2 wp, int m) {
	vec2 sz = (m == 3) ? vec2(128.0, 128.0) : vec2(96.0, 48.0);
	vec2 b = wp / sz;
	float row = floor(b.y);
	if (m != 3) {
		b.x += mod(row, 2.0) * 0.5;
	}
	vec2 f = fract(b);
	vec2 e = min(f, 1.0 - f) * sz;
	float de = min(e.x, e.y);
	float id = hash21(vec2(floor(b.x), row));
	return smoothstep(0.0, 6.0, de) * (0.7 + 0.3 * id) + vnoise(wp * 0.25) * 0.15;
}

void fragment() {
	vec2 p = wpos / tile;
	float inner = texture(occ_lin, p / grid).b;
	float edge_n = (fbm(wpos * 0.012) - 0.5) * 0.35;
	float a = smoothstep(0.42, 0.58, inner + edge_n);
	if (a < 0.004) {
		discard;
	}
	int m = int(floor(texelFetch(occ, clamp(ivec2(floor(p)), ivec2(0), ivec2(grid) - 1), 0).g * 255.0 / 80.0 + 0.5));
	vec2 sz = (m == 3) ? vec2(128.0, 128.0) : vec2(96.0, 48.0);
	vec2 b = wpos / sz;
	float row = floor(b.y);
	if (m != 3) {
		b.x += mod(row, 2.0) * 0.5;
	}
	vec2 f = fract(b);
	vec2 e = min(f, 1.0 - f) * sz;
	float de = min(e.x, e.y);
	vec2 id = vec2(floor(b.x), row);
	float r1 = hash21(id);
	float fine = vnoise(wpos * 0.21);
	float mid = fbm(wpos * 0.03 + 4.0);
	vec3 col;
	if (m == 1) {
		col = mix(vec3(0.14, 0.13, 0.17), vec3(0.24, 0.22, 0.27), r1);
	} else if (m == 2) {
		col = mix(vec3(0.13, 0.115, 0.12), vec3(0.23, 0.21, 0.19), r1);
	} else if (m == 3) {
		col = mix(vec3(0.045, 0.04, 0.065), vec3(0.11, 0.095, 0.15), r1);
	} else {
		col = mix(vec3(0.12, 0.11, 0.14), vec3(0.2, 0.18, 0.22), r1);
	}
	col *= 0.75 + 0.5 * fine;
	col *= 0.7 + 0.5 * mid;
	col = mix(col, vec3(0.02, 0.018, 0.025), (1.0 - smoothstep(1.0, 3.5, de)) * 0.9);
	// pilastri verticali ogni 10 tile
	float px = mod(wpos.x, tile * 10.0) / tile;
	float pil = smoothstep(0.0, 0.18, px) * (1.0 - smoothstep(1.55, 1.75, px));
	float pil_in = smoothstep(0.12, 0.3, px) * (1.0 - smoothstep(1.4, 1.62, px));
	col = mix(col, col * vec3(1.35, 1.3, 1.4) + 0.015, pil_in * 0.7);
	// macchie di umidità che colano dall'alto
	float drip = smoothstep(0.62, 0.95, vnoise(vec2(wpos.x * 0.045, wpos.y * 0.006) + 3.1));
	col *= 1.0 - 0.45 * drip;
	// buio più fitto verso il basso e ai lati dell'interno
	col *= mix(0.55, 1.0, smoothstep(0.0, 0.9, inner));
	float h0 = wall_h(wpos, m);
	float ee = 1.8;
	vec2 gh = vec2(wall_h(wpos + vec2(ee, 0.0), m) - h0, wall_h(wpos + vec2(0.0, ee), m) - h0) / ee;
	NORMAL = normalize(vec3(-gh * 5.0 - vec2(pil - pil_in, 0.0) * 0.6, 1.0));
	COLOR = vec4(col * bright, a);
}
