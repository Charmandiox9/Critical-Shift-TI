shader_type spatial;
// Suelo de la ciudad: manzanas con vereda y pasto, calles con líneas y pasos de cebra.
#include "res://assets/oficina/ruido.gdshaderinc"
uniform float step_size = 46.0;
uniform float road = 12.0;
uniform vec3 haze : source_color = vec3(0.8, 0.88, 0.94);
varying vec3 place;

void vertex() {
	place = VERTEX;
}

void fragment() {
	// Distancia al centro de la manzana, por eje.
	vec2 p = place.xz;
	vec2 d = abs(mod(p + step_size * 0.5, step_size) - step_size * 0.5);
	float half_block = (step_size - road) * 0.5;
	float edge = max(d.x, d.y);
	float w = max(fwidth(p.x), fwidth(p.y));
	float grain = 1.0 + (layers(p * 0.6) - 0.5) * 0.14 + (noise(p * 9.0) - 0.5) * 0.1 * visible_at(w, 9.0);
	vec3 color = vec3(0.085, 0.092, 0.11) * grain;
	// Línea central segmentada de cada calle.
	vec2 mid = step_size * 0.5 - d;
	float line = 0.0;
	if (d.y < half_block) line = max(line, (1.0 - smoothstep(0.08, 0.08 + w, mid.x)) * step(0.5, fract(p.y / 4.0)));
	if (d.x < half_block) line = max(line, (1.0 - smoothstep(0.08, 0.08 + w, mid.y)) * step(0.5, fract(p.x / 4.0)));
	// Pasos peatonales en las esquinas.
	if (d.x > half_block + 0.6 && d.y < half_block - 0.6 && d.y > half_block - 3.2) line = max(line, step(0.5, fract(p.x / 1.1)));
	if (d.y > half_block + 0.6 && d.x < half_block - 0.6 && d.x > half_block - 3.2) line = max(line, step(0.5, fract(p.y / 1.1)));
	color = mix(color, vec3(0.72, 0.7, 0.62), line * 0.8);
	if (edge < half_block) {
		// Vereda de baldosas y, adentro, pasto.
		vec2 tile = abs(fract(p / 1.2) - 0.5);
		color = vec3(0.47, 0.45, 0.42) * grain * (1.0 - 0.2 * smoothstep(0.46, 0.49, max(tile.x, tile.y)) * visible_at(w, 1.0));
		float grass = 1.0 - smoothstep(half_block - 2.6, half_block - 2.55 + w, edge);
		color = mix(color, vec3(0.16, 0.3, 0.13) * (0.8 + 0.5 * layers(p * 0.9)), grass * 0.9);
		color *= mix(0.6, 1.0, 1.0 - smoothstep(half_block - 0.25, half_block - 0.2 + w, edge));
	}
	// Distancia a la cámara.
	float mist = 1.0 - exp(-max(length(VERTEX) - 45.0, 0.0) / 300.0);
	ALBEDO = color * (1.0 - mist);
	EMISSION = haze * mist * 0.92;
	ROUGHNESS = 0.95;
	SPECULAR = 0.1;
}
