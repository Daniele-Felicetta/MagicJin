shader_type canvas_item;
// Nebbia bassa che scorre: rumore in coordinate mondo, densità massima appena sopra il suolo (letto dalla mappa a tile).
// È un elemento illuminato: si accende vicino a torce e lanterne e resta scuro lontano dalle luci.

uniform sampler2D occ : filter_nearest, repeat_disable;
uniform vec2 grid = vec2(216.0, 40.0);
uniform float tile = 64.0;
uniform vec2 origin = vec2(0.0);
uniform vec2 view = vec2(1920.0, 1080.0);
uniform float time_s = 0.0;
uniform float floor_y = 2048.0;    // quota del suolo su cui sta la strega: sotto, la nebbia sfuma (buche più scure)
uniform float density : hint_range(0.0, 1.0) = 0.5;
uniform float height = 240.0;
uniform vec3 tint = vec3(0.7, 0.78, 1.0);
uniform float haze : hint_range(0.0, 0.5) = 0.05;

float h21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	float s = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		s += vn(p) * a;
		p = p * 2.03 + vec2(17.1, 9.2);
		a *= 0.5;
	}
	return s;
}

bool solid(ivec2 q) {
	if (q.x < 0 || q.x >= int(grid.x)) {
		return true;
	}
	if (q.y < 0) {
		return false;
	}
	if (q.y >= int(grid.y)) {
		return true;
	}
	return texelFetch(occ, q, 0).r > 0.5;
}

// distanza in px dal suolo sotto il punto (molto grande se non c'è terreno vicino)
float above_ground(vec2 wp) {
	ivec2 c = ivec2(floor(wp / tile));
	for (int k = 1; k <= 7; k++) {
		if (solid(c + ivec2(0, k))) {
			return float(c.y + k) * tile - wp.y;
		}
	}
	return 9999.0;
}

void fragment() {
	vec2 wp = origin + UV * view;
	if (solid(ivec2(floor(wp / tile)))) {
		discard;
	}
	float dg = (above_ground(wp + vec2(-96.0, 0.0)) + above_ground(wp + vec2(-48.0, 0.0)) * 2.0 + above_ground(wp) * 3.0
		+ above_ground(wp + vec2(48.0, 0.0)) * 2.0 + above_ground(wp + vec2(96.0, 0.0))) / 9.0;
	float vert = (1.0 - smoothstep(0.0, height, dg)) * (1.0 - smoothstep(0.0, 40.0, wp.y - floor_y));
	vec2 q = wp * 0.0022;
	float n1 = fbm(q + vec2(time_s * 0.025, 0.0));
	float n2 = fbm(q * 2.3 + vec2(-time_s * 0.04, time_s * 0.012) + n1);
	float f = clamp((n1 * 0.6 + n2 * 0.6 - 0.42) * 2.2, 0.0, 1.0);
	float a = f * vert * density + haze * (0.4 + n1);
	COLOR = vec4(tint, clamp(a, 0.0, 0.7));
}
