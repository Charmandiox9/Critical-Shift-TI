shader_type spatial;
// Pisos de la oficina. kind usa los mismos números que suelos.tres.
uniform int kind = 0;
uniform vec3 tint : source_color = vec3(0.7);
varying vec3 place;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Las casillas están centradas en números enteros. 32 píxeles por casilla.
	vec2 p = floor((place.xz + 0.5) * 32.0) / 32.0;
	float shade = 1.0;
	if (kind == 1 || kind == 7) {
		// Tablones a lo largo de X, con juntas alternadas.
		float plank = floor(p.y * 4.0);
		float shift = p.x / 2.0 + hash(vec2(plank, 4.0));
		shade = 0.93 + 0.12 * hash(vec2(plank, floor(shift)));
		if (fract(p.y * 4.0) < 0.126) shade *= 0.84;
		if (fract(shift) < 0.016) shade *= 0.8;
		if (hash(floor(vec2(p.x * 5.0, p.y * 32.0))) > 0.94) shade *= 0.95;
	} else if (kind == 3) {
		// Piso técnico: placas con rejilla.
		vec2 f = fract(p);
		shade = 1.0;
		if (f.x < 0.04 || f.y < 0.04) shade = 0.72;
		else if (f.x > 0.3 && f.x < 0.7 && f.y > 0.3 && f.y < 0.7 && mod(floor(f.y * 32.0), 4.0) < 1.5) shade = 0.8;
	} else {
		vec2 f = fract(p);
		shade = 0.97 + 0.05 * hash(floor(p));
		if (f.x < 0.032 || f.y < 0.032) shade = 0.86;
		if (kind == 0 || kind == 5) shade *= 0.97 + 0.06 * hash(p * 32.0);
	}
	ALBEDO = tint * shade;
	ROUGHNESS = (kind == 2 || kind == 4) ? 0.55 : 0.9;
}
