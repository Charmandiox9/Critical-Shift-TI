// Ruido por código para las superficies 3D. Todo devuelve valores de 0 a 1, con promedio cercano a 0.5.
float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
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

// Veta a lo largo de X: ruido muy estirado que se curva un poco.
float grain(vec2 p) {
	float bend = noise(p * vec2(1.3, 3.0)) * 1.6;
	float lines = noise(vec2(p.x * 1.6, p.y * 15.0 + bend));
	return lines * 0.65 + noise(vec2(p.x * 5.0, p.y * 32.0)) * 0.35;
}

// 1 de cerca y 0 cuando un píxel del dibujo mide menos que uno de pantalla: lejos no parpadea.
float closeness(vec2 p) {
	vec2 w = fwidth(p);
	return 1.0 - smoothstep(0.35, 1.0, max(w.x, w.y) * 32.0);
}
