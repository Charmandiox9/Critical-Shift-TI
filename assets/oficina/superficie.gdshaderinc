// Muebles, muros y personas. El color viene en los vértices y su alfa dice de qué es, en octavos:
// 0 mate, 1 / 2 / 3 madera con la veta en X / Y / Z, 4 tela, 5 metal o plástico, 6 mueble pintado, 7 piel, 8 hoja.
// UV es el lugar dentro de la cara en metros y UV2 la mitad de su tamaño: con eso se redondean los cantos.
#include "res://assets/oficina/ruido.gdshaderinc"
// Hilos por metro. Las personas miden 1 y el mundo las agranda.
#ifdef PERSONA
const float THREADS = 190.0;
#else
const float THREADS = 110.0;
#endif
uniform float relief = 1.0;
varying vec3 place;
varying vec3 facing;

void vertex() {
	COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92, lessThan(COLOR.rgb, vec3(0.04045)));
#if defined(PERSONA) || defined(OBJETO)
	// Lo que camina usa su propio espacio, para que el dibujo no resbale por el cuerpo.
	place = VERTEX;
	facing = NORMAL;
#else
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	facing = mat3(MODEL_MATRIX) * NORMAL;
#endif
}

// Claridad de un punto. También sirve de altura: lo oscuro queda hundido.
// along: 0 la veta va por X, 1 por Y, 2 es la testa del tablón.
float tone(vec2 p, int kind, int along, float w) {
#ifdef PERSONA
	// La ropa: 1 mezclilla, 5 tejido a rayas, 6 cuadros. La persona mide 1 de alto.
	if (kind == 1) {
		float twill = sin((p.x + p.y * 1.4) * 1100.0) * 0.5;
		return 0.98 + (layers(p * 9.0) - 0.5) * 0.3 + twill * 0.16 * visible_at(w, 240.0) + (noise(p * vec2(160.0, 20.0)) - 0.5) * 0.14 * visible_at(w, 160.0);
	}
	if (kind == 5 || kind == 6) {
		float stripe = smoothstep(-0.15, 0.15, sin(p.y * 150.0));
		float shade = kind == 5 ? mix(0.74, 1.08, stripe) : 0.84 + 0.13 * stripe + 0.13 * smoothstep(-0.15, 0.15, sin(p.x * 150.0));
		vec2 u = p * THREADS;
		float knit = abs(fract(u.y + abs(fract(u.x) - 0.5)) - 0.5) * 2.0;
		return shade + (knit - 0.5) * 0.16 * visible_at(w, THREADS) + (layers(p * 7.0) - 0.5) * 0.1;
	}
#endif
	if (kind >= 1 && kind <= 3) {
		if (along == 2) return 0.84 + 0.1 * layers(p * 9.0) + 0.08 * noise(p * 90.0) * visible_at(w, 90.0);
		return wood(along == 0 ? p : p.yx, w);
	}
	if (kind == 4) {
		// Tejido: los hilos pasan por encima y por debajo, uno sí y uno no.
		vec2 u = p * THREADS;
		vec2 f = sin(fract(u) * 3.14159);
		float thread = mod(floor(u.x) + floor(u.y), 2.0) < 1.0 ? f.x : f.y;
		return 1.0 + (layers(p * 5.0) - 0.5) * 0.14 + (thread - 0.64) * 0.22 * visible_at(w, THREADS);
	}
	if (kind == 5) return 1.0 + (layers(p * 1.5) - 0.5) * 0.08 + (noise(p * vec2(14.0, 240.0)) - 0.5) * 0.07 * visible_at(w, 240.0);
	if (kind == 6) return 1.0 + (layers(p * 1.4) - 0.5) * 0.1 + (noise(p * 130.0) - 0.5) * 0.06 * visible_at(w, 130.0);
	if (kind == 7) return 1.0 + (layers(p * 6.0) - 0.5) * 0.1 + (noise(p * 170.0) - 0.5) * 0.05 * visible_at(w, 170.0);
	if (kind == 8) return 1.0 + (layers(p * 12.0) - 0.5) * 0.3;
	// Muro y papel: pintura a rodillo, con grano fino.
	return 1.0 + (layers(p * 1.3) - 0.5) * 0.09 + (layers(p * 42.0) - 0.5) * 0.12 * visible_at(w, 110.0);
}

void fragment() {
	// Cada cara se dibuja de frente. El pequeño paso hacia dentro evita saltos justo en el borde.
	vec3 out_dir = normalize(facing);
	vec3 side = abs(out_dir);
	vec3 at = place - out_dir * 0.004;
	int axis = side.y > side.x && side.y > side.z ? 1 : (side.x > side.z ? 0 : 2);
	vec2 p = axis == 1 ? at.xz : (axis == 0 ? at.zy : at.xy);
	vec3 right = axis == 0 ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
	vec3 up = axis == 1 ? vec3(0.0, 0.0, 1.0) : vec3(0.0, 1.0, 0.0);
	float depth = axis == 1 ? at.y : (axis == 0 ? at.x : at.z);
	vec2 px = fwidth(p);
	float w = max(px.x, px.y);
	// Cada plano recibe otra parte del ruido: dos cajones juntos no salen iguales.
	// En un cuerpo redondo la profundidad cambia de a poco y se notaría el salto.
#ifndef PERSONA
	p += floor(depth * 8.0) * vec2(3.7, 1.9);
#endif
	int kind = int(round(COLOR.a * 8.0));
	int grain_axis = kind - 1;
	int along = grain_axis == axis ? 2 : ((axis == 0 && grain_axis == 2) || (axis != 0 && grain_axis == 0) ? 0 : 1);
	float shade = tone(p, kind, along, w);
	vec3 bent = out_dir;
	if (w < 0.02) {
		// Pendiente hacia los puntos vecinos, a la distancia de un píxel de pantalla.
		float gap = max(w, 0.0015);
		vec2 slope = (vec2(tone(p + vec2(gap, 0.0), kind, along, w), tone(p + vec2(0.0, gap), kind, along, w)) - shade) / gap;
		float deep = kind == 0 ? 0.006 : (kind == 7 ? 0.002 : 0.004);
		bent = normalize(out_dir - (right * slope.x + up * slope.y) * deep * relief);
	}
	// Cantos redondeados: cerca del borde la cara se curva hacia afuera y atrapa la luz.
	vec2 rest = UV2 - abs(UV);
	float round_by = min(0.014, min(UV2.x, UV2.y) * 0.45);
	vec2 edge = vec2(0.0);
	if (round_by > 0.0) edge = (1.0 - smoothstep(vec2(0.0), vec2(round_by), rest)) * sign(UV) * smoothstep(0.5, 2.0, round_by / max(w, 0.0001));
	vec3 curve = (TANGENT * edge.x + BINORMAL * edge.y) * 0.75;
	vec3 smooth_dir = normalize(NORMAL + curve);
#if defined(PERSONA) || defined(OBJETO)
	vec3 seen = normalize(mat3(VIEW_MATRIX) * (MODEL_NORMAL_MATRIX * bent));
#else
	vec3 seen = normalize(mat3(VIEW_MATRIX) * bent);
#endif
	NORMAL = normalize(seen + curve);
	ALBEDO = COLOR.rgb * shade * (1.0 + max(abs(edge.x), abs(edge.y)) * 0.06);
	// Mapa de aspereza: el acabado de cada material, con roces y zonas gastadas que brillan distinto.
	float smudge = layers(p * 3.1 + 71.0) - 0.5;
	float rough = 0.92;
	if (kind >= 1 && kind <= 3) rough = (along == 2 ? 0.85 : 0.48) + (1.0 - shade) * 0.9 + smudge * 0.35;
	else if (kind == 4) rough = 0.97;
#ifdef PERSONA
	if (kind == 1 || kind == 5 || kind == 6) rough = 0.95;
	else
#endif
	if (kind == 5) rough = 0.4 + smudge * 0.4;
	else if (kind == 6) rough = 0.5 + smudge * 0.4;
	else if (kind == 7) rough = 0.55 + smudge * 0.2;
	else if (kind == 8) rough = 0.5 + smudge * 0.3;
	else rough += smudge * 0.15;
#ifdef PERSONA
	// En las personas la veta es pelo: brilla suave.
	if (kind == 2) {
		rough += 0.22;
		SPECULAR = 0.15;
	}
#endif
	// Lejos el brillo fino se promedia para que no titile.
	ROUGHNESS = clamp(mix(max(rough, 0.6), rough, visible_at(w, 30.0)), 0.25, 1.0);
	// Luz de borde: lo que se ve de canto recoge la claridad del ambiente (Fresnel).
	float rim = pow(1.0 - clamp(dot(smooth_dir, VIEW), 0.0, 1.0), 3.5);
#ifdef PERSONA
	EMISSION = (ALBEDO * 0.6 + vec3(0.16, 0.2, 0.26)) * rim * 0.55;
	// La luz entra en la piel y sale rojiza por el lado en sombra.
#ifndef RETRATO
	SSS_STRENGTH = kind == 7 ? 0.55 : 0.0;
#endif
	BACKLIGHT = kind == 7 ? vec3(0.3, 0.09, 0.05) : vec3(0.0);
#else
	EMISSION = (ALBEDO * 0.6 + vec3(0.06, 0.07, 0.09)) * rim * 0.16;
	// Las hojas dejan pasar la luz.
	BACKLIGHT = kind == 8 ? ALBEDO * vec3(0.9, 1.0, 0.4) : vec3(0.0);
#endif
}
