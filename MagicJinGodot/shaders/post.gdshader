shader_type canvas_item;
// Post-produzione: aberrazione cromatica ai bordi, viraggio, vignettatura, grana pellicola, tonemapping filmico.
// Stile disegnato a mano (sketch): contorni a inchiostro che ondeggiano un poco, tratteggio nelle ombre, carta.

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
uniform float sketch : hint_range(0.0, 1.0) = 1.0; // stile disegnato a mano: 0 = spento, 1 = pieno
uniform vec2 view_px = vec2(1920.0, 1080.0);       // campo visivo in unita' di gioco (View.size)
uniform vec2 view_world = vec2(1920.0, 1080.0);    // porzione di mondo inquadrata: campo visivo diviso lo zoom
uniform float sketch_ink : hint_range(0.0, 2.0) = 1.0;    // contorni: quanto sono scuri (impostazioni, Stile disegnato)
uniform float sketch_hatch : hint_range(0.0, 2.0) = 1.0;  // tratteggio nelle ombre: quanto e' visibile
uniform float sketch_wobble : hint_range(0.0, 2.0) = 1.0; // tremolio dei contorni: 0 = fermi
uniform vec2 cam_world = vec2(960.0, 540.0);       // centro della vista nel mondo (camera piu' scossone)

const vec3 INK = vec3(0.02, 0.014, 0.012);         // inchiostro (lineare): nero caldo, non nero puro
const vec3 LUMA = vec3(0.299, 0.587, 0.114);

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

// rumore di valore liscio (0..1): base del tremolio, della pressione della penna e della carta
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash12(i);
	float b = hash12(i + vec2(1.0, 0.0));
	float c = hash12(i + vec2(0.0, 1.0));
	float d = hash12(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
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

// luminanza come appare sullo schermo (stesso percorso del colore: esposizione e tonemapping), senza pioggia e grana
float lum_at(vec2 p) {
	vec3 c = texture(screen_tex, p).rgb * exposure * bright + lift;
	c = mix(c, aces(c), tonemap);
	return dot(c, LUMA);
}

// forza del contorno: Sobel sulla radice della luminanza, cosi' anche nel buio si vedono i bordi
float edge_at(vec2 p, vec2 d) {
	float tl = sqrt(max(lum_at(p + vec2(-d.x, -d.y)), 0.0));
	float tm = sqrt(max(lum_at(p + vec2(0.0, -d.y)), 0.0));
	float tr = sqrt(max(lum_at(p + vec2(d.x, -d.y)), 0.0));
	float ml = sqrt(max(lum_at(p + vec2(-d.x, 0.0)), 0.0));
	float mr = sqrt(max(lum_at(p + vec2(d.x, 0.0)), 0.0));
	float bl = sqrt(max(lum_at(p + vec2(-d.x, d.y)), 0.0));
	float bm = sqrt(max(lum_at(p + vec2(0.0, d.y)), 0.0));
	float br = sqrt(max(lum_at(p + vec2(d.x, d.y)), 0.0));
	float gx = (tr + 2.0 * mr + br) - (tl + 2.0 * ml + bl);
	float gy = (bl + 2.0 * bm + br) - (tl + 2.0 * tm + tr);
	return length(vec2(gx, gy));
}

// una famiglia di righe parallele: s = posizione in passi, w = meta' dello spessore (0..0.5), aa = sfumatura al bordo
float stroke(float s, float w, float aa) {
	if (w <= 0.0) {
		return 0.0;
	}
	float t = abs(fract(s) - 0.5);                    // 0 al centro della riga, 0.5 nello spazio fra due righe
	return 1.0 - smoothstep(w - aa, w + aa, t);
}

// Il disegno a mano: contorni, tratteggio nelle ombre e carta. Lavora sul colore gia' tonemappato.
vec3 draw_sketch(vec3 col, vec2 uv, vec2 px, vec2 frag, float t) {
	float kpx = (1.0 / px.y) / view_px.y;             // pixel dello schermo per unita' di gioco (1 a 1080 di altezza)
	vec2 wp = cam_world + (uv - 0.5) * view_world;    // posizione nel mondo: il tratto resta attaccato alle cose
	// la mano non e' mai ferma: il contorno ondeggia di pochi pixel, a scatti (come un'animazione "a due disegni")
	float ti = floor(t * 12.0);
	vec2 wc = frag / (kpx * 60.0) + vec2(ti * 0.73, ti * 0.41);
	vec2 wob = (vec2(vnoise(wc), vnoise(wc + vec2(17.3, 9.1))) - 0.5) * 2.4 * kpx * sketch_wobble;
	float edge = edge_at(uv + wob * px, px * kpx * 1.6);
	float press = 0.6 + 0.4 * vnoise(wp * 0.11 + 3.1); // pressione della penna: linee piu' o meno scure
	float l0 = dot(col, LUMA);
	float dk = 1.0 - smoothstep(0.03, 0.45, l0);      // 0 = luce, 1 = buio
	// tratteggio a 45 gradi, con le righe che si piegano un poco e lo spessore che varia; solo nelle ombre, a macchie
	float warp = 0.8 * vnoise(wp * 0.022);
	float s1 = (wp.x + wp.y) * 0.70710678 / 9.0 + warp;
	float s2 = (wp.x - wp.y) * 0.70710678 / 9.0 + warp;
	float shade = smoothstep(0.4, 0.9, dk) * smoothstep(0.28, 0.6, vnoise(wp * 0.03 + 5.0));
	float w1 = mix(0.0, 0.34, smoothstep(0.3, 0.9, dk)) * (0.7 + 0.3 * vnoise(wp * 0.2));
	float h1 = stroke(s1, w1, fwidth(s1)) * shade;
	float h2 = stroke(s2, mix(0.0, 0.2, smoothstep(0.8, 1.0, dk)), fwidth(s2)) * shade;
	col = mix(col, INK * 1.5, clamp(max(h1, h2) * 0.62 * sketch_hatch, 0.0, 1.0));
	// contorni: solo dove la luce non e' troppo forte, cosi' le fiamme e le lanterne restano luminose
	float ink = smoothstep(0.12, 0.36, edge) * press * (1.0 - smoothstep(0.42, 0.8, l0)) * sketch_ink;
	col = mix(col, INK, clamp(ink, 0.0, 1.0) * 0.97);
	// carta e matita: grana morbida, un tono caldo e qualche striatura orizzontale
	float streak = vnoise(wp * vec2(0.22, 1.4) + 9.0);
	float paper = 0.955 + 0.04 * vnoise(wp * 0.45) + 0.015 * vnoise(wp * 2.6);
	return col * paper * (1.0 + (streak - 0.5) * 0.12) * vec3(1.02, 1.0, 0.95);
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
		float lum0 = dot(col, LUMA);
		float vis = 0.55 + 1.5 * smoothstep(0.0, 0.5, lum0);            // la pioggia si vede dove c'e' luce (cielo, nebbia, fiamme)
		float rl = rain_layer(uv, aspect, 70.0, 9.0, 0.75, 0.30, 0.34 * rain, 1.0, 0.7) * 0.32
			+ rain_layer(uv, aspect, 42.0, 6.0, 1.05, 0.34, 0.28 * rain, 2.0, 1.0) * 0.5
			+ rain_layer(uv, aspect, 24.0, 4.0, 1.5, 0.36, 0.22 * rain, 3.0, 1.5) * 0.8;
		col += rl * vis * vec3(0.62, 0.76, 1.0) * 0.9;
		col *= 1.0 - rain * 0.07;
	}
	col = mix(col, aces(col), tonemap);
	float lum = dot(col, LUMA);
	col = mix(vec3(lum), col, saturation * (1.0 - lowhp * 0.45));
	col *= mix(shadow_tint.rgb, high_tint.rgb, smoothstep(0.0, 0.7, lum));
	if (sketch > 0.001) {
		col = mix(col, draw_sketch(col, uv, SCREEN_PIXEL_SIZE, FRAGCOORD.xy, TIME), sketch);
	}
	float vig = smoothstep(0.95, 0.12, length(c) * (1.0 + pulse * 0.25 + lowhp * 0.12));
	col *= mix(1.0, vig, vignette);
	col = mix(col, col * vec3(1.35, 0.5, 0.55), lowhp * (0.25 + 0.2 * pulse) * (1.0 - vig));
	float n = hash12(FRAGCOORD.xy + vec2(floor(TIME * 24.0) * 37.0, floor(TIME * 24.0) * 11.0));
	col += (n - 0.5) * grain * (1.1 - lum);
	col = mix(col, col * vec3(1.5, 0.35, 0.35), damage * 0.55);
	col = mix(col, flash.rgb, flash.a);
	COLOR = vec4(max(col, vec3(0.0)), 1.0);
}
