shader_type canvas_item;
// Terreno: bordo calcolato da una distanza con segno esatta sulle tile (3x3), rilievo procedurale e normali per le luci 2D.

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

float cell_solid(ivec2 q) {
	int gw = int(grid.x);
	int gh = int(grid.y);
	if (q.x < 0 || q.x >= gw) {
		return 1.0;
	}
	if (q.y < 0) {
		return 0.0;
	}
	if (q.y >= gh) {
		q.y = gh - 1;
	}
	return texelFetch(occ, q, 0).r;
}

// x: distanza con segno in tile (negativa dentro la roccia), yz: direzione verso l'esterno
vec3 sdf(vec2 p) {
	ivec2 c = ivec2(floor(p));
	bool inside = cell_solid(c) > 0.5;
	float best = 1000.0;
	vec2 dir = vec2(0.0, -1.0);
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			ivec2 q = c + ivec2(i, j);
			bool s = cell_solid(q) > 0.5;
			if (s == inside) {
				continue;
			}
			vec2 lo = vec2(q);
			vec2 cp = clamp(p, lo, lo + 1.0);
			vec2 v = p - cp;
			float d = length(v);
			if (d < best) {
				best = d;
				vec2 u = d > 0.00001 ? v / d : vec2(0.0, -1.0);
				dir = inside ? -u : u;
			}
		}
	}
	if (best > 100.0) {
		return vec3(inside ? -1.5 : 1.5, 0.0, 0.0);
	}
	return vec3(inside ? -best : best, dir);
}

int mat_at(vec2 p) {
	float g = texelFetch(occ, clamp(ivec2(floor(p)), ivec2(0), ivec2(grid) - 1), 0).g;
	return int(floor(g * 255.0 / 80.0 + 0.5));
}

// ---- materiali: altezza del rilievo (0..1) ----
float h_earth(vec2 wp) {
	return vnoise(wp * 0.07) * 0.5 + vnoise(wp * 0.21 + 3.0) * 0.35 + vnoise(wp * 0.6) * 0.15;
}

float h_brick(vec2 wp) {
	vec2 sz = vec2(64.0, 32.0);
	vec2 b = wp / sz;
	float row = floor(b.y);
	b.x += mod(row, 2.0) * 0.5;
	vec2 f = fract(b);
	vec2 e = min(f, 1.0 - f) * sz;
	float de = min(e.x, e.y);
	float id = hash21(vec2(floor(b.x), row));
	float bev = smoothstep(0.0, 5.0, de);
	return bev * (0.75 + 0.25 * id) + vnoise(wp * 0.35) * 0.12;
}

// ossario: cumuli di ossa e teschi
float bone_d(vec2 wp, out float skull, out vec2 sid) {
	vec2 cs = vec2(46.0, 40.0);
	vec2 q = wp / cs;
	float row = floor(q.y);
	q.x += mod(row, 2.0) * 0.5;
	vec2 id = floor(q);
	vec2 f = (fract(q) - 0.5) * cs;
	vec2 r = hash22(id);
	skull = step(0.52, r.x);
	sid = id;
	vec2 j = (r - 0.5) * vec2(10.0, 8.0);
	vec2 p = f - j;
	float d;
	if (skull > 0.5) {
		float cran = length(p - vec2(0.0, -3.0)) - 14.0;
		float jaw = sd_box(p - vec2(0.0, 10.0), vec2(8.0, 5.0)) - 2.0;
		d = min(cran, jaw);
	} else {
		float ang = (r.y - 0.5) * 2.6;
		vec2 dir = vec2(cos(ang), sin(ang)) * 17.0;
		float b1 = sd_capsule(p, -dir, dir, 3.6);
		float k1 = length(p - dir) - 6.0;
		float k2 = length(p + dir) - 6.0;
		d = min(b1, min(k1, k2));
		float ang2 = ang + 1.0 + r.x;
		vec2 dir2 = vec2(cos(ang2), sin(ang2)) * 15.0;
		d = min(d, sd_capsule(p, -dir2, dir2, 3.0));
	}
	return d;
}

float h_bone(vec2 wp) {
	float sk;
	vec2 sid;
	float d = bone_d(wp, sk, sid);
	float body = 1.0 - smoothstep(-6.0, 1.0, d);
	return body * 0.9 + vnoise(wp * 0.3) * 0.1;
}

float h_royal(vec2 wp) {
	vec2 sz = vec2(128.0, 128.0);
	vec2 b = wp / sz;
	vec2 f = fract(b);
	vec2 e = min(f, 1.0 - f) * sz;
	float de = min(e.x, e.y);
	float vein = abs(vnoise(wp * 0.012 + floor(b) * 3.7) - 0.5);
	return smoothstep(0.0, 4.0, de) * 0.8 - (1.0 - smoothstep(0.0, 0.02, vein)) * 0.15 + vnoise(wp * 0.5) * 0.05;
}

float height_of(int m, vec2 wp) {
	if (m == 1) {
		return h_brick(wp);
	}
	if (m == 2) {
		return h_bone(wp);
	}
	if (m == 3) {
		return h_royal(wp);
	}
	return h_earth(wp);
}

vec3 albedo_of(int m, vec2 wp, float dpx, vec2 n, float deep) {
	float big = fbm(wp * 0.011);
	float mid = fbm(wp * 0.035 + 7.0);
	float fine = vnoise(wp * 0.27);
	vec3 col;
	if (m == 1) {
		vec2 sz = vec2(64.0, 32.0);
		vec2 b = wp / sz;
		float row = floor(b.y);
		b.x += mod(row, 2.0) * 0.5;
		vec2 id = vec2(floor(b.x), row);
		vec2 f = fract(b);
		vec2 e = min(f, 1.0 - f) * sz;
		float de = min(e.x, e.y);
		float r1 = hash21(id);
		float r2 = hash21(id + 17.3);
		col = mix(vec3(0.24, 0.22, 0.27), vec3(0.42, 0.39, 0.44), r1);
		col = mix(col, vec3(0.20, 0.26, 0.24), step(0.88, r2) * 0.8);
		col *= 0.8 + 0.4 * fine;
		col *= 0.8 + 0.3 * mid;
		float mortar = 1.0 - smoothstep(1.0, 3.2, de);
		col = mix(col, vec3(0.06, 0.055, 0.07), mortar * 0.85);
		col *= 1.0 - 0.45 * smoothstep(0.55, 1.0, vnoise(wp * vec2(0.06, 0.012) + 9.0));
	} else if (m == 2) {
		float sk;
		vec2 sid;
		float d = bone_d(wp, sk, sid);
		vec3 bone = vec3(0.62, 0.58, 0.48) * (0.7 + 0.5 * fine);
		vec3 back = vec3(0.10, 0.085, 0.09) * (0.8 + 0.4 * mid);
		float body = 1.0 - smoothstep(-1.0, 1.0, d);
		col = mix(back, bone, body);
		if (sk > 0.5) {
			vec2 f = (fract(vec2(wp.x / 46.0 + mod(floor(wp.y / 40.0), 2.0) * 0.5, wp.y / 40.0)) - 0.5) * vec2(46.0, 40.0);
			vec2 r = hash22(sid);
			vec2 p = f - (r - 0.5) * vec2(10.0, 8.0);
			float eye = min(length(p - vec2(-6.0, -2.0)), length(p - vec2(6.0, -2.0)));
			float nose = sd_box(p - vec2(0.0, 5.0), vec2(1.5, 3.0));
			float hole = max(1.0 - smoothstep(3.5, 5.5, eye), 1.0 - smoothstep(0.0, 2.0, nose));
			col = mix(col, vec3(0.012, 0.01, 0.014), hole * body);
			float teeth = step(0.5, fract(p.x / 4.0)) * step(8.0, p.y) * step(p.y, 14.0);
			col = mix(col, col * 0.55, teeth * body);
		}
	} else if (m == 3) {
		vec2 sz = vec2(128.0, 128.0);
		vec2 b = wp / sz;
		vec2 f = fract(b);
		vec2 e = min(f, 1.0 - f) * sz;
		float de = min(e.x, e.y);
		float vein = abs(vnoise(wp * 0.012 + floor(b) * 3.7) - 0.5);
		col = mix(vec3(0.035, 0.032, 0.05), vec3(0.09, 0.08, 0.12), mid);
		col += vec3(0.12, 0.2, 0.17) * (1.0 - smoothstep(0.0, 0.03, vein)) * 0.5;
		col = mix(col, vec3(0.01), (1.0 - smoothstep(1.0, 3.0, de)) * 0.9);
	} else {
		float strata = sin(wp.y * 0.045 + big * 5.0);
		vec3 rock = mix(vec3(0.17, 0.155, 0.19), vec3(0.34, 0.31, 0.36), mid);
		rock *= 0.82 + 0.18 * strata;
		rock *= 0.8 + 0.4 * fine;
		float soil = smoothstep(60.0 + big * 30.0, 6.0, dpx);
		col = mix(rock, vec3(0.26, 0.19, 0.14) * (0.7 + 0.6 * mid), soil * 0.85);
		float up = smoothstep(0.3, 0.85, -n.y);
		float cap = up * smoothstep(22.0 + mid * 16.0, 4.0, dpx);
		vec3 moss = mix(vec3(0.07, 0.12, 0.09), vec3(0.17, 0.22, 0.13), vnoise(wp * vec2(0.5, 0.2)));
		col = mix(col, moss, cap);
	}
	// profondità: sempre più buio verso l'interno della roccia
	float dark = mix(1.0, 0.18, smoothstep(0.4, 5.0, deep));
	return col * dark;
}

void fragment() {
	vec2 p = wpos / tile;
	vec3 s = sdf(p);
	vec2 jp = p + (vec2(vnoise(wpos * 0.02), vnoise(wpos * 0.02 + 9.0)) - 0.5) * 1.1;
	int m = mat_at(jp);
	float dpx = -s.x * tile;
	// bordo irregolare (poco per i mattoni, molto per la terra)
	float amp = (m == 0) ? 9.0 : 3.5;
	float disp = (fbm(wpos * 0.04) - 0.5) * amp;
	float up = smoothstep(0.35, 0.9, -s.z);
	if (m == 0) {
		float blades = pow(abs(sin(wpos.x * 0.9 + vnoise(wpos * vec2(0.08, 0.0)) * 6.0)), 8.0);
		disp += up * (2.0 + blades * 6.0 * vnoise(vec2(wpos.x * 0.07, 3.0)));
	}
	float edge_d = dpx + disp;
	float alpha = smoothstep(-0.8, 0.8, edge_d);
	if (alpha < 0.004) {
		discard;
	}
	float deep = texture(occ_lin, p / grid).a * 255.0 / 20.0;
	vec3 al = albedo_of(m, wpos, edge_d, s.yz, deep);
	float h0 = height_of(m, wpos);
	float e = 1.6;
	vec2 gh = vec2(height_of(m, wpos + vec2(e, 0.0)) - h0, height_of(m, wpos + vec2(0.0, e)) - h0) / e;
	float k = (m == 1 || m == 3) ? 9.0 : 6.0;
	float bev = 1.0 - smoothstep(0.0, 11.0, edge_d);
	vec2 nrm = s.yz * bev * 0.9 - gh * k;
	NORMAL = normalize(vec3(nrm, 1.0));
	// bordo illuminato leggermente più chiaro (rimbalzo di luce sul lato esposto)
	al *= 1.0 + 0.25 * bev;
	COLOR = vec4(al * bright, alpha);
}
