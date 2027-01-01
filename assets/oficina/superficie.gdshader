shader_type spatial;
// Muebles, muros y personas. El color viene en los vértices y su alfa dice de qué es:
// 0 liso, 0.25 / 0.5 / 0.75 madera con la veta en X / Y / Z, 1 tela.
#include "res://assets/oficina/ruido.gdshaderinc"
// Lo que camina usa su propio espacio, para que el dibujo no resbale por el cuerpo.
uniform bool moving = false;
varying vec3 place;
varying vec3 facing;

void vertex() {
	COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92, lessThan(COLOR.rgb, vec3(0.04045)));
	place = moving ? VERTEX : (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	facing = moving ? NORMAL : mat3(MODEL_MATRIX) * NORMAL;
}

void fragment() {
	// Cada cara se dibuja de frente. El pequeño paso hacia dentro evita saltos justo en el borde.
	vec3 side = abs(facing);
	vec3 at = place - normalize(facing) * 0.004;
	int axis = side.y > side.x && side.y > side.z ? 1 : (side.x > side.z ? 0 : 2);
	vec2 flat_uv = axis == 1 ? at.xz : (axis == 0 ? at.zy : at.xy);
	float depth = axis == 1 ? at.y : (axis == 0 ? at.x : at.z);
	float near = closeness(flat_uv);
	vec2 p = floor(flat_uv * 32.0) / 32.0;
	// Cada plano recibe otra parte del ruido: dos cajones juntos no salen iguales.
	p += floor(depth * 8.0) * vec2(3.7, 1.9);
	int kind = int(round(COLOR.a * 4.0));
	float shade;
	if (kind >= 1 && kind <= 3) {
		int along = kind - 1;
		// La testa del tablón no tiene veta: queda un poco más oscura.
		if (along == axis) shade = 0.86 + 0.1 * layers(p * 9.0);
		else {
			bool first = (axis == 0 && along == 2) || (axis != 0 && along == 0);
			vec2 g = first ? p : p.yx;
			shade = 1.0 + (grain(g) - 0.5) * 0.62 * mix(0.35, 1.0, near);
		}
	} else if (kind == 4) {
		// Trama cruzada de tela.
		vec2 cell = floor(flat_uv * 64.0);
		shade = 1.0 + (layers(p * 5.0) - 0.5) * 0.22 + (mod(cell.x + cell.y, 2.0) - 0.5) * 0.06 * near;
	} else {
		shade = 1.0 + (layers(p * 2.2) - 0.5) * 0.24 + (hash(p * 32.0) - 0.5) * 0.06 * near;
	}
	ALBEDO = COLOR.rgb * shade;
	ROUGHNESS = clamp(0.85 + (1.0 - shade) * 0.5, 0.6, 1.0);
}
