shader_type spatial;
// Pisos de la oficina. kind usa los mismos números que suelos.tres; 8 es el cielo raso.
#include "res://assets/oficina/ruido.gdshaderinc"
uniform int kind = 0;
uniform vec3 tint : source_color = vec3(0.7);
uniform float relief = 1.0;
// Lo que ve la cámara espejo de espejo.gd: la sala dada vuelta bajo el piso.
uniform bool mirrored = false;
uniform sampler2D mirror : hint_default_black, repeat_disable, filter_linear;
varying vec3 place;
varying vec3 facing;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	facing = mat3(MODEL_MATRIX) * NORMAL;
}

// Distancia a la junta más cercana de una cuadrícula de lado 1.
float border(vec2 p) {
	vec2 f = abs(fract(p) - 0.5);
	return 0.5 - max(f.x, f.y);
}

// Claridad de un punto. También sirve de altura: las juntas y la veta quedan hundidas.
float tone(vec2 p, float w) {
	float shade;
	if (kind == 1 || kind == 7) {
		// Tablones a lo largo de X, con juntas alternadas y veta propia en cada uno.
		float plank = floor(p.y * 4.0);
		float shift = p.x / 2.0 + hash(vec2(plank, 4.0));
		float board = hash(vec2(plank, floor(shift)));
		shade = (0.93 + 0.13 * board) * wood(p + vec2(board * 31.0, board * 7.0), w);
		float side = 0.5 - abs(fract(p.y * 4.0) - 0.5);
		float end = 0.5 - abs(fract(shift) - 0.5);
		shade *= 1.0 - 0.45 * max(groove(side / 4.0, 0.0025, w), groove(end * 2.0, 0.002, w));
	} else if (kind == 3) {
		// Piso técnico: placas de metal con el centro perforado.
		shade = 1.0 + (layers(p * 60.0) - 0.5) * 0.08 * visible_at(w, 130.0);
		vec2 f = abs(fract(p) - 0.5);
		float zone = 1.0 - smoothstep(0.3, 0.302 + w, max(f.x, f.y));
		float hole = 1.0 - smoothstep(0.26, 0.34, length(fract(p * 20.0) - 0.5));
		shade *= 1.0 - zone * mix(0.17, hole * 0.6, visible_at(w, 20.0));
		shade *= 1.0 - 0.45 * groove(border(p), 0.006, w);
	} else if (kind == 8) {
		// Cielo raso: placas acústicas con agujeritos y su perfil de metal.
		vec2 q = p * 2.0;
		shade = 1.0 + (layers(p * 30.0) - 0.5) * 0.06 * visible_at(w, 70.0);
		shade -= smoothstep(0.72, 0.85, noise(p * 85.0)) * 0.2 * visible_at(w, 85.0);
		shade *= 1.0 - 0.16 * groove(border(q) / 2.0, 0.007, w);
	} else {
		float tile = hash(floor(p));
		shade = 0.975 + 0.04 * tile + (layers(p * 2.3 + tile * 40.0) - 0.5) * 0.07;
		if (kind == 2 || kind == 6) {
			// Porcelanato: vetas delgadas que cruzan la baldosa.
			vec2 q = p * 1.7 + tile * 23.0;
			float vein = abs(layers(q + layers(q * 1.7) * 1.4) - 0.5);
			shade -= (1.0 - smoothstep(0.0, 0.05, vein)) * 0.09;
		} else if (kind != 4) {
			// Vinilo: motas finas.
			shade += (noise(p * 48.0) - 0.5) * 0.1 * visible_at(w, 48.0) + (noise(p * 120.0) - 0.5) * 0.08 * visible_at(w, 120.0);
		}
		shade *= 1.0 - 0.3 * groove(border(p), 0.004, w);
	}
	return shade;
}

// Terrazo: piedritas de varios tonos dentro del cemento.
vec3 stones(vec2 p, float w) {
	float shown = visible_at(w, 26.0);
	if (shown <= 0.0) return vec3(1.0);
	vec2 q = p * 26.0;
	vec2 cell = floor(q);
	float best = 9.0;
	float second = 9.0;
	float who = 0.0;
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec2 c = cell + vec2(float(x), float(y));
			float d = length(c + 0.15 + 0.7 * vec2(hash(c), hash(c + 91.0)) - q);
			if (d < best) {
				second = best;
				best = d;
				who = hash(c + 37.0);
			} else second = min(second, d);
		}
	}
	float inside = smoothstep(0.1, 0.2 + w * 26.0, second - best) * step(0.35, who);
	vec3 stone = who > 0.82 ? vec3(0.72, 0.74, 0.8) : (who > 0.66 ? vec3(0.9, 0.78, 0.68) : (who > 0.5 ? vec3(1.06, 1.05, 1.02) : vec3(0.88, 0.89, 0.88)));
	return mix(vec3(1.0), stone, inside * shown * 0.8);
}

void fragment() {
	// Las casillas están centradas en números enteros.
	vec2 p = place.xz + 0.5;
	vec2 px = fwidth(p);
	float w = max(px.x, px.y);
	float shade = tone(p, w);
	vec3 out_dir = normalize(facing);
	vec2 slope = vec2(0.0);
	if (w < 0.03 && abs(out_dir.y) > 0.5) {
		// Pendiente hacia los puntos vecinos: la luz marca los bordes de juntas y vetas.
		float gap = max(w, 0.0015);
		slope = (vec2(tone(p + vec2(gap, 0.0), w), tone(p + vec2(0.0, gap), w)) - shade) / gap * 0.003 * relief;
		out_dir = normalize(out_dir - vec3(slope.x, 0.0, slope.y) * sign(out_dir.y));
	}
	NORMAL = normalize(mat3(VIEW_MATRIX) * out_dir);
	// Desgaste amplio, que cruza las casillas y rompe la repetición.
	float wear = layers(p * 0.6) - 0.5;
	float scuff = layers(p * 2.4 + 53.0) - 0.5;
	ALBEDO = tint * shade * (1.0 + wear * 0.14);
	if (kind == 4) ALBEDO *= stones(p, w);
	// Mapa de aspereza: piedra pulida, madera barnizada y placas satinadas. Lo hundido no brilla.
	float finish = kind == 1 || kind == 7 ? 0.4 : (kind == 3 ? 0.52 : (kind == 0 || kind == 5 ? 0.44 : 0.32));
	float rough = clamp(finish - wear * 0.35 + scuff * 0.3 + clamp(0.95 - shade, 0.0, 0.3) * 1.6, 0.2, 1.0);
	ROUGHNESS = kind == 8 ? 0.95 : mix(max(rough, 0.5), rough, visible_at(w, 12.0));
	SPECULAR = 0.25;
	if (mirrored && facing.y > 0.5) {
		// Reflejo plano: más nítido donde está pulido y más fuerte al mirar de lado (Fresnel).
		vec2 uv = vec2(SCREEN_UV.x, 1.0 - SCREEN_UV.y) + slope * 0.03;
		float spread = 0.002 + rough * rough * 0.03;
		vec3 seen = vec3(0.0);
		for (int i = 0; i < 14; i++) {
			float turn = float(i) * 2.39996;
			seen += min(texture(mirror, uv + vec2(cos(turn), sin(turn) * 1.8) * sqrt((float(i) + 0.5) / 14.0) * spread).rgb, vec3(1.1));
		}
		seen /= 14.0;
		float grazing = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 3.0);
		float amount = mix(0.07, 0.7, grazing) * (1.0 - smoothstep(0.25, 0.8, rough));
		ALBEDO *= 1.0 - amount;
		EMISSION = seen * amount;
		// La lámpara ya sale en el espejo: su destello aparte sería un sol en el piso.
		SPECULAR = 0.0;
		// El espejo ya trae lo que se refleja: sin esto el cielo brillaría bajo techo.
		RADIANCE = vec4(0.0, 0.0, 0.0, 1.0);
	}
}
