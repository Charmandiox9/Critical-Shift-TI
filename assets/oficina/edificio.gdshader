shader_type spatial;
// Edificios de la ciudad: una caja por edificio y las ventanas dibujadas. INSTANCE_CUSTOM trae su tamaño y una semilla.
#include "res://assets/oficina/ruido.gdshaderinc"
uniform float dusk = 0.0;
uniform vec3 haze : source_color = vec3(0.8, 0.88, 0.94);
varying vec3 at;
varying vec3 size;
varying vec3 flat_normal;
varying float seed;

void vertex() {
	size = INSTANCE_CUSTOM.xyz * vec3(64.0, 128.0, 64.0);
	seed = INSTANCE_CUSTOM.w;
	at = VERTEX * size;
	flat_normal = NORMAL;
	COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92, lessThan(COLOR.rgb, vec3(0.04045)));
}

void fragment() {
	vec3 wall = COLOR.rgb;
	float glass = 0.0;
	float lit = 0.0;
	if (abs(flat_normal.y) < 0.5) {
		bool side = abs(flat_normal.x) > 0.5;
		float width = side ? size.z : size.x;
		vec2 p = vec2((side ? at.z : at.x) + width * 0.5, at.y + size.y * 0.5);
		// Ventanas separadas, corridas o de piso a techo, según el edificio.
		float style = floor(seed * 3.0);
		vec2 cell = style < 1.0 ? vec2(2.4, 3.2) : (style < 2.0 ? vec2(4.8, 3.2) : vec2(1.6, 3.2));
		cell.x = width / max(1.0, floor(width / cell.x));
		vec2 id = floor(p / cell);
		vec2 f = fract(p / cell);
		vec2 hole = style < 1.0 ? vec2(0.24, 0.24) : (style < 2.0 ? vec2(0.06, 0.28) : vec2(0.07, 0.12));
		vec2 w = fwidth(p / cell);
		vec2 open = smoothstep(hole - w, hole + w, f) * (1.0 - smoothstep(1.0 - hole - w, 1.0 - hole + w, f));
		glass = open.x * open.y * step(p.y, size.y - 1.0);
		// Lejos las ventanas se vuelven un solo tono.
		float fine = 1.0 - smoothstep(0.35, 0.9, max(w.x, w.y));
		glass = mix(0.42, glass, fine);
		float chance = hash(id + floor(seed * 90.0));
		lit = step(chance, 0.12 + 0.5 * dusk) * glass;
		wall *= 0.94 + 0.08 * hash(vec2(id.y, seed * 50.0));
		// Zócalo comercial en la planta baja.
		if (p.y < 3.4) wall *= 0.72;
	}
	vec3 pane = mix(vec3(0.2, 0.3, 0.42), vec3(0.42, 0.58, 0.72), clamp(at.y / 40.0 + 0.5, 0.0, 1.0));
	vec3 color = mix(wall, pane, glass);
	// Distancia a la cámara.
	float mist = 1.0 - exp(-max(length(VERTEX) - 45.0, 0.0) / 300.0);
	ALBEDO = color * (1.0 - mist);
	EMISSION = vec3(1.0, 0.74, 0.4) * lit * mix(0.12, 0.85, dusk) * (1.0 - mist * 0.6) + haze * mist * 0.92;
	ROUGHNESS = mix(0.95, 0.35, glass);
	SPECULAR = mix(0.2, 0.5, glass) * (1.0 - mist);
}
