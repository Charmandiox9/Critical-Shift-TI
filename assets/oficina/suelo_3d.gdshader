shader_type spatial;
// Pisos de la oficina. kind usa los mismos números que suelos.tres.
#include "res://assets/oficina/ruido.gdshaderinc"
uniform int kind = 0;
uniform vec3 tint : source_color = vec3(0.7);
uniform float relief = 1.0;
// 1 piso encerado, 0 mate como el cielo raso.
uniform float polish = 1.0;
varying vec3 place;
varying vec3 facing;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	facing = mat3(MODEL_MATRIX) * NORMAL;
}

// Claridad de un píxel del dibujo. También sirve de altura: las juntas y la veta quedan hundidas.
float tone(vec2 p, float near) {
	float shade;
	if (kind == 1 || kind == 7) {
		// Tablones a lo largo de X, con juntas alternadas y veta propia en cada uno.
		float plank = floor(p.y * 4.0);
		float shift = p.x / 2.0 + hash(vec2(plank, 4.0));
		float board = hash(vec2(plank, floor(shift)));
		shade = 0.93 + 0.12 * board;
		shade += (grain(p + vec2(board * 31.0, 0.0)) - 0.5) * 0.46 * mix(0.4, 1.0, near);
		if (fract(p.y * 4.0) < 0.126) shade *= 0.84;
		if (fract(shift) < 0.016) shade *= 0.8;
	} else if (kind == 3) {
		// Piso técnico: placas con rejilla.
		vec2 f = fract(p);
		shade = 1.0 + (hash(p * 32.0) - 0.5) * 0.05 * near;
		if (f.x < 0.04 || f.y < 0.04) shade = 0.72;
		else if (f.x > 0.3 && f.x < 0.7 && f.y > 0.3 && f.y < 0.7 && mod(floor(f.y * 32.0), 4.0) < 1.5) shade = 0.8;
	} else {
		vec2 f = fract(p);
		float tile = hash(floor(p));
		shade = 0.97 + 0.05 * tile;
		// Manchas dentro de cada baldosa, distintas en cada una.
		shade += (layers(p * 3.0 + tile * 40.0) - 0.5) * 0.22;
		if (kind == 0 || kind == 5) shade += (hash(p * 32.0) - 0.5) * 0.06 * near;
		if (f.x < 0.032 || f.y < 0.032) shade = 0.86;
	}
	return shade;
}

void fragment() {
	// Las casillas están centradas en números enteros. 32 píxeles por casilla.
	float near = closeness(place.xz);
	// Un paso mínimo hacia dentro evita que una junta caiga justo en el límite y titile.
	vec2 p = (floor((place.xz + 0.5) * 32.0) + 0.01) / 32.0;
	float shade = tone(p, near);
	vec3 out_dir = normalize(facing);
	if (near > 0.0 && abs(out_dir.y) > 0.5) {
		// Pendiente entre este píxel y sus vecinos: la luz marca los bordes de juntas y vetas.
		vec2 slope = vec2(tone(p + vec2(1.0 / 32.0, 0.0), near), tone(p + vec2(0.0, 1.0 / 32.0), near)) - shade;
		out_dir = normalize(out_dir - vec3(slope.x, 0.0, slope.y) * 1.8 * relief * near);
	}
	NORMAL = normalize(mat3(VIEW_MATRIX) * out_dir);
	// Desgaste amplio, que cruza las casillas y rompe la repetición.
	float wear = layers(p * 0.6) - 0.5;
	// Mapa de aspereza: baldosa pulida, madera barnizada y placas satinadas. Lo hundido no brilla.
	float finish = kind == 1 || kind == 7 ? 0.46 : (kind == 3 ? 0.6 : 0.5);
	float scuff = layers(p * 2.4 + 53.0) - 0.5;
	float rough = finish - wear * 0.5 + scuff * 0.35 + clamp(0.97 - shade, 0.0, 0.3) * 2.2;
	rough = mix(0.95, mix(max(rough, 0.5), rough, near), polish);
	ALBEDO = tint * shade * (1.0 + wear * 0.3);
	ROUGHNESS = clamp(rough, 0.22, 1.0);
}
