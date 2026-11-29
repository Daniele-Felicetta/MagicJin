shader_type canvas_item;
// Post-produzione: aberrazione cromatica ai bordi, viraggio, vignettatura, grana pellicola, tonemapping filmico.

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform float vignette : hint_range(0.0, 1.5) = 0.8;
uniform float grain : hint_range(0.0, 0.3) = 0.022;
uniform float aberration : hint_range(0.0, 0.02) = 0.0013;
uniform float saturation : hint_range(0.0, 1.5) = 0.78;
uniform float exposure : hint_range(0.2, 3.0) = 1.15;
uniform vec4 shadow_tint : source_color = vec4(0.86, 1.0, 1.06, 1.0);
uniform vec4 high_tint : source_color = vec4(1.06, 1.0, 0.93, 1.0);
uniform float tonemap : hint_range(0.0, 1.0) = 1.0;
uniform vec3 lift = vec3(0.005, 0.006, 0.011);   // sollevamento dei neri: il buio resta blu notte, non nero assoluto
uniform float damage : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash : source_color = vec4(1.0, 1.0, 1.0, 0.0);
uniform float pulse : hint_range(0.0, 1.0) = 0.0;
uniform float lowhp : hint_range(0.0, 1.0) = 0.0;
uniform float aspect = 1.7778;      // larghezza / altezza del campo visivo: la vignettatura resta ovale ma non si stira sugli schermi larghi
uniform float bright = 1.0;         // luminosita' scelta dal giocatore (impostazioni)
uniform float rain : hint_range(0.0, 1.0) = 0.0;   // pioggia del cimitero: gocce che cadono, in tre strati di profondita'
uniform float rain_slant = 0.2;                    // inclinazione delle gocce (tangente dell'angolo): il vento le spinge verso destra

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

// Uno strato di pioggia. Lo schermo e' diviso in colonne (larghe 1/dens dell'altezza) e in righe; ogni cella ospita al massimo
// UNA goccia, con posizione, lunghezza e luminosita' a caso, che non esce mai dalla propria cella: niente linee continue.
// Il tempo SOTTRAE dalla riga: la goccia scende (y cresce verso il basso). La testa e' in basso, la coda sfuma verso l'alto.
// wpx = semi-larghezza della goccia in pixel di uno schermo alto 1080 (cresce con l'altezza reale: la forma non cambia).
float rain_layer(vec2 uv, float asp, float dens, float rows, float speed, float len, float prob, float seed, float wpx) {
	vec2 p = vec2(uv.x * asp, uv.y);
	p.x -= p.y * rain_slant;                          // lungo la caduta questa coordinata resta uguale: gocce inclinate
	float cx = floor(p.x * dens);
	float rc = hash12(vec2(cx, seed));                // carattere della colonna: velocita' e fase
	float yy = (p.y - TIME * speed * (0.85 + 0.3 * rc)) * rows + rc * 11.0;
	float row = floor(yy);
	float f = fract(yy);                              // 0 = bordo alto della cella, 1 = bordo basso
	float on = step(1.0 - prob, hash12(vec2(cx * 1.31 + seed, row)));
	float h2 = hash12(vec2(row * 0.73 + seed * 3.0, cx));
	float h3 = hash12(vec2(cx + 17.0, row * 1.9 + seed));
	float l = len * (0.6 + 0.8 * h2);                 // lunghezza, in frazione di cella
	float top = 0.04 + max(0.92 - l, 0.0) * fract(h2 * 7.31);
	float along = clamp((f - top) / l, 0.0, 1.0);     // 0 = coda, 1 = testa
	float inside = step(top, f) * step(f, top + l);
	float xo = 0.3 + 0.4 * fract(h2 * 3.7);           // posizione nella colonna
	float fx = abs(fract(p.x * dens) - xo);
	float wd = (wpx / 1080.0) * dens * (0.8 + 0.4 * h3);
	return on * inside * smoothstep(wd, 0.0, fx) * pow(along, 1.6) * (0.5 + 0.5 * h3);
}

vec3 aces(vec3 x) {
	return clamp((x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14), 0.0, 1.0);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 c = uv - 0.5;
	c.x *= 1.15 * (0.55 + 0.45 * aspect / 1.7778);
	float r2 = dot(c, c);
	float ab = aberration * (0.05 + r2 * 3.6) + damage * 0.008;
	vec2 dir = normalize(c + vec2(1e-5));
	vec3 col;
	col.r = texture(screen_tex, uv + dir * ab).r;
	col.g = texture(screen_tex, uv).g;
	col.b = texture(screen_tex, uv - dir * ab).b;
	col = col * exposure * bright + lift;
	if (rain > 0.001) {
		float lum0 = dot(col, vec3(0.299, 0.587, 0.114));
		float vis = 0.55 + 1.5 * smoothstep(0.0, 0.5, lum0);            // la pioggia si vede dove c'e' luce (cielo, nebbia, fiamme)
		float rl = rain_layer(uv, aspect, 70.0, 9.0, 0.75, 0.30, 0.34 * rain, 1.0, 0.7) * 0.32
			+ rain_layer(uv, aspect, 42.0, 6.0, 1.05, 0.34, 0.28 * rain, 2.0, 1.0) * 0.5
			+ rain_layer(uv, aspect, 24.0, 4.0, 1.5, 0.36, 0.22 * rain, 3.0, 1.5) * 0.8;
		col += rl * vis * vec3(0.62, 0.76, 1.0) * 0.9;
		col *= 1.0 - rain * 0.07;
	}
	col = mix(col, aces(col), tonemap);
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(vec3(lum), col, saturation * (1.0 - lowhp * 0.45));
	col *= mix(shadow_tint.rgb, high_tint.rgb, smoothstep(0.0, 0.7, lum));
	float vig = smoothstep(0.95, 0.12, length(c) * (1.0 + pulse * 0.25 + lowhp * 0.12));
	col *= mix(1.0, vig, vignette);
	col = mix(col, col * vec3(1.35, 0.5, 0.55), lowhp * (0.25 + 0.2 * pulse) * (1.0 - vig));
	float n = hash12(FRAGCOORD.xy + vec2(floor(TIME * 24.0) * 37.0, floor(TIME * 24.0) * 11.0));
	col += (n - 0.5) * grain * (1.1 - lum);
	col = mix(col, col * vec3(1.5, 0.35, 0.35), damage * 0.55);
	col = mix(col, flash.rgb, flash.a);
	COLOR = vec4(max(col, vec3(0.0)), 1.0);
}
