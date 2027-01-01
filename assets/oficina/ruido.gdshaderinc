// Ruido por código para las superficies 3D. Todo devuelve valores de 0 a 1, con promedio cercano a 0.5.
float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

// Tres capas: manchas grandes con detalle encima.
float layers(vec2 p) {
	return noise(p) * 0.55 + noise(p * 2.13 + 17.0) * 0.29 + noise(p * 4.31 + 43.0) * 0.16;
}

// 1 mientras un detalle que se repite freq veces por metro se alcanza a ver, 0 cuando es más fino
// que un píxel de pantalla. w es lo que mide ese píxel en metros: así lo lejano no titila.
float visible_at(float w, float freq) {
	return 1.0 - smoothstep(0.25, 0.8, w * freq);
}

// Madera con la veta a lo largo de X: anillos anchos, hebras finas y poros oscuros.
float wood(vec2 p, float w) {
	float bend = noise(p * vec2(1.3, 3.0)) * 2.2 + noise(p * vec2(4.0, 7.0)) * 0.5;
	float rings = noise(vec2(p.x * 1.2, p.y * 13.0 + bend));
	float shade = 1.0 + (rings - 0.5) * 0.36 * visible_at(w, 9.0);
	float fine = visible_at(w, 75.0);
	if (fine > 0.0) shade += (noise(vec2(p.x * 7.0, p.y * 75.0 + bend * 3.0)) - 0.5) * 0.2 * fine;
	float pores = visible_at(w, 190.0);
	if (pores > 0.0) shade -= smoothstep(0.62, 0.92, noise(vec2(p.x * 13.0, p.y * 190.0 + bend * 6.0))) * 0.2 * pores;
	return shade;
}

// Junta entre dos piezas: d es la distancia a su centro. Lejos se aclara en vez de cortarse.
float groove(float d, float half_width, float w) {
	float soft = max(w, 0.0015);
	return (1.0 - smoothstep(half_width - soft * 0.5, half_width + soft, d)) * min(1.0, half_width * 2.5 / soft);
}
