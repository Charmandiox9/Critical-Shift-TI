shader_type spatial;
render_mode unshaded, shadows_disabled;
// Líneas de código que suben por un monitor. Brillan por encima de 1 para que el resplandor las tome.
uniform float seed = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.3, 289.1)) + seed) * 43758.5453);
}

void fragment() {
	vec2 grid = UV * vec2(64.0, 20.0);
	vec2 cell = floor(grid);
	vec2 f = fract(grid);
	float row = cell.y + floor(TIME * 1.5);
	float indent = 3.0 + floor(hash(vec2(row, 1.0)) * 4.0) * 3.0;
	float length_px = 8.0 + floor(hash(vec2(row, 2.0)) * 36.0);
	// Cada letra es un trazo con su hueco; lejos se funde en una línea pareja.
	float w = fwidth(grid.x);
	float letter = mix(step(0.14, f.x) * step(f.x, 0.86) * (0.65 + 0.35 * step(0.5, hash(vec2(cell.x, row * 3.0)))), 0.62, smoothstep(0.3, 0.9, w));
	float body = smoothstep(0.2, 0.3, f.y) * (1.0 - smoothstep(0.7, 0.8, f.y));
	float ink = cell.x >= indent && cell.x < indent + length_px && hash(vec2(cell.x, row)) > 0.16 && hash(vec2(row, 5.0)) > 0.18 ? letter * body : 0.0;
	vec3 tone = hash(vec2(row, 3.0)) > 0.75 ? vec3(1.0, 0.62, 0.24) : vec3(0.22, 0.95, 0.78);
	vec3 back = mix(vec3(0.02, 0.07, 0.13), vec3(0.035, 0.12, 0.2), UV.y);
	// Barra de título y margen con los números de línea.
	if (UV.y < 0.06) back = vec3(0.07, 0.2, 0.3);
	if (UV.x < 0.03) back *= 1.5;
	ALBEDO = back + (UV.y < 0.07 ? vec3(0.0) : tone * ink * 2.2);
}
