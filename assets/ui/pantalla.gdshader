shader_type spatial;
render_mode unshaded, shadows_disabled;
// Líneas de código que suben por un monitor, en píxeles gruesos.
uniform float seed = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.3, 289.1)) + seed) * 43758.5453);
}

void fragment() {
	vec2 cell = floor(UV * vec2(22.0, 14.0));
	float row = cell.y + floor(TIME * 1.5);
	float start = 1.0 + floor(hash(vec2(row, 1.0)) * 4.0);
	float length_px = 4.0 + floor(hash(vec2(row, 2.0)) * 13.0);
	bool ink = mod(cell.y, 2.0) < 1.0 && cell.x >= start && cell.x < start + length_px && hash(vec2(cell.x, row)) > 0.14;
	vec3 tone = hash(vec2(row, 3.0)) > 0.75 ? vec3(1.0, 0.72, 0.38) : vec3(0.38, 0.95, 0.85);
	ALBEDO = ink ? tone * 1.25 : vec3(0.035, 0.12, 0.2);
}
