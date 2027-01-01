shader_type spatial;
// Pisos de la oficina. kind usa los mismos números que suelos.tres.
#include "res://assets/oficina/ruido.gdshaderinc"
uniform int kind = 0;
uniform vec3 tint : source_color = vec3(0.7);
varying vec3 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Las casillas están centradas en números enteros. 32 píxeles por casilla.
	float near = closeness(place.xz);
	vec2 p = floor((place.xz + 0.5) * 32.0) / 32.0;
	float shade = 1.0;
	float rough = (kind == 2 || kind == 4) ? 0.55 : 0.9;
	// Desgaste amplio, que cruza las casillas y rompe la repetición.
	float wear = layers(p * 0.6) - 0.5;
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
	shade *= 1.0 + wear * 0.3;
	ALBEDO = tint * shade;
	ROUGHNESS = clamp(rough - wear * 0.35, 0.35, 1.0);
}
