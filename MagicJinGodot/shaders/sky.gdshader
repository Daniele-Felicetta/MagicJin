shader_type canvas_item;
render_mode unshaded;
// Cielo notturno: gradiente, stelle, luna, nuvole illuminate dalla luna, creste lontane e skyline gotico in rovina.

#include "res://shaders/terrain_common.gdshaderinc"

uniform vec2 cam = vec2(1000.0, 1500.0);
uniform vec2 view = vec2(1920.0, 1080.0);
uniform float time_s = 0.0;
uniform float flash = 0.0;
uniform float gloom = 0.0;                 // 0 = aperto, 1 = quasi tutto coperto (usato nelle zone interne)
uniform vec3 zenith = vec3(0.004, 0.006, 0.02);
uniform vec3 horizon = vec3(0.045, 0.04, 0.085);
uniform vec3 moon_col = vec3(0.8, 0.92, 0.95);

float hy() {
	return 640.0 - (cam.y - 1500.0) * 0.05;
}

float ridge(float x, float seed) {
	return vnoise(vec2(x * 0.0021, seed)) * 0.62 + vnoise(vec2(x * 0.0083, seed + 9.0)) * 0.28 + vnoise(vec2(x * 0.031, seed + 4.0)) * 0.1;
}

// skyline gotico: torri e archi spezzati. Ritorna maschera (x) e luce delle finestre (y)
vec2 skyline(vec2 sp, float par, float base, float scale) {
	float x = sp.x + cam.x * par;
	float mask = 0.0;
	float win = 0.0;
	float cw = 540.0 * scale;
	float ci = floor(x / cw);
	for (int k = -1; k <= 1; k++) {
		float id = ci + float(k);
		float r0 = hash21(vec2(id, 3.7));
		float r1 = hash21(vec2(id, 8.1));
		float r2 = hash21(vec2(id, 1.3));
		if (r0 < 0.35) {
			continue;
		}
		float cx = (id + 0.2 + r1 * 0.6) * cw;
		float w = (30.0 + r2 * 40.0) * scale;
		float hh = (170.0 + hash21(vec2(id, 5.5)) * 260.0) * scale;
		float top = base - hh;
		vec2 q = vec2(x - cx, sp.y);
		// corpo della torre
		float body = step(abs(q.x), w * 0.5) * step(top, q.y);
		// tetto a punta (o cima spezzata)
		float roof_h = w * (r0 > 0.75 ? 2.2 : 0.5);
		float rf = clamp((top - q.y) / roof_h, 0.0, 1.0);
		float roof = step(0.0, top - q.y) * step(abs(q.x), w * 0.5 * (1.0 - rf)) * step(rf, 0.999);
		// contrafforti laterali
		float but = step(abs(q.x - w * 0.9), w * 0.18) * step(top + hh * 0.35, q.y) + step(abs(q.x + w * 0.9), w * 0.18) * step(top + hh * 0.5, q.y);
		float arch = 0.0;
		if (r2 > 0.55) {
			// arco gotico spezzato accanto alla torre
			vec2 a = vec2(q.x - w * 2.4, q.y - (base - hh * 0.55));
			float outer = step(abs(a.x), w * 0.95) * step(-hh * 0.15, a.y);
			float hole = step(length(vec2(a.x, a.y + hh * 0.1)), w * 0.55) + step(abs(a.x), w * 0.55) * step(a.y, hh * 0.1) * step(a.y, 0.0) * 0.0;
			arch = outer * (1.0 - clamp(hole, 0.0, 1.0));
		}
		mask = max(mask, max(max(body, roof), max(but, arch)));
		// finestre
		vec2 wq = vec2(q.x / (w * 0.5), (q.y - top) / hh);
		float wl = step(abs(wq.x), 0.18) * step(0.12, wq.y) * step(wq.y, 0.3) + step(abs(wq.x), 0.18) * step(0.5, wq.y) * step(wq.y, 0.62);
		win = max(win, wl * body * step(0.45, hash21(vec2(id, 6.6))));
	}
	return vec2(mask, win);
}

void fragment() {
	vec2 sp = UV * view;
	float h = hy();
	float vv = (sp.y - h) / view.y;
	// gradiente
	float t = clamp(1.0 - smoothstep(-0.55, 0.12, vv), 0.0, 1.0);
	vec3 col = mix(horizon, zenith, pow(t, 0.8));
	col += horizon * 0.6 * exp(-abs(vv) * 5.0) * vec3(0.9, 1.1, 0.95);
	// stelle
	vec2 st = (sp + cam * 0.012) / 5.0;
	vec2 sc = floor(st);
	float sh = hash21(sc);
	float star = step(0.987, sh) * (0.35 + 0.65 * sin(time_s * (1.5 + sh * 4.0) + sh * 60.0) * 0.5 + 0.325);
	vec2 sf = fract(st) - 0.5;
	star *= smoothstep(0.5, 0.0, length(sf) * 2.0 + 0.1);
	col += vec3(0.75, 0.8, 1.0) * star * smoothstep(0.05, -0.35, vv) * (1.0 - gloom);
	// luna
	vec2 mp = vec2(1380.0, 250.0) - (cam - vec2(1000.0, 1500.0)) * vec2(0.012, 0.006);
	float md = length(sp - mp);
	float R = 92.0;
	float disc = smoothstep(R, R - 1.5, md);
	float crater = fbm((sp - mp) * 0.045 + 2.0);
	float shade = smoothstep(-R, R * 0.9, (sp.x - mp.x) * 0.55 + (sp.y - mp.y) * 0.2);
	vec3 mc = moon_col * (0.55 + 0.55 * crater) * (1.0 - 0.55 * shade);
	col += moon_col * exp(-md / 210.0) * 0.18 + moon_col * exp(-md / 60.0) * 0.1;
	col = mix(col, mc * 1.7, disc);
	// nuvole
	vec2 cq = vec2((sp.x + cam.x * 0.03) * 0.0011 + time_s * 0.006, (sp.y + cam.y * 0.012) * 0.0036);
	float cn = fbm(cq + fbm(cq * 2.1 + 3.0) * 0.75);
	float cov = smoothstep(0.44, 0.8, cn) * smoothstep(0.1, -0.3, vv) * 0.95;
	cov = max(cov, gloom * 0.9);
	float lit = exp(-md / 420.0);
	vec3 ccol = mix(vec3(0.012, 0.012, 0.03), moon_col * 0.5, lit * (1.0 - cov * 0.55) * 0.75);
	ccol += horizon * 0.5 * smoothstep(-0.2, 0.2, vv);
	col = mix(col, ccol, cov * mix(1.0, 0.8, disc));
	// creste lontane
	float f0 = h + 40.0 - ridge(sp.x + cam.x * 0.045, 1.0) * 190.0;
	float m0 = smoothstep(f0 - 1.5, f0 + 1.5, sp.y);
	vec3 rc0 = mix(horizon * 0.9, zenith * 3.0, 0.35);
	col = mix(col, rc0, m0);
	// skyline gotico lontano
	vec2 sk0 = skyline(sp, 0.085, h + 60.0, 0.7);
	vec3 rc1 = mix(horizon * 0.55, vec3(0.008, 0.008, 0.02), 0.55);
	col = mix(col, rc1, sk0.x);
	col += vec3(0.55, 0.28, 1.0) * sk0.y * sk0.x * 0.5 * (0.6 + 0.4 * sin(time_s * 2.0 + sp.x * 0.01));
	// creste vicine
	float f1 = h + 120.0 - ridge(sp.x + cam.x * 0.14, 5.0) * 150.0;
	float m1 = smoothstep(f1 - 1.5, f1 + 1.5, sp.y);
	vec3 rc2 = mix(horizon * 0.35, vec3(0.006, 0.006, 0.014), 0.5);
	col = mix(col, rc2, m1);
	// skyline vicino
	vec2 sk1 = skyline(sp + vec2(333.0, 0.0), 0.2, h + 175.0, 1.15);
	col = mix(col, vec3(0.012, 0.014, 0.034), sk1.x);
	col += vec3(0.9, 0.4, 0.15) * sk1.y * sk1.x * 0.35 * (0.7 + 0.3 * sin(time_s * 7.0 + sp.x));
	// nebbia dell'orizzonte
	col += horizon * 0.8 * exp(-abs(sp.y - (h + 150.0)) * 0.012) * (0.4 + 0.6 * fbm(vec2((sp.x + cam.x * 0.2) * 0.003 + time_s * 0.02, 1.0)));
	col += vec3(0.5, 0.55, 0.7) * flash;
	COLOR = vec4(col, 1.0);
}
