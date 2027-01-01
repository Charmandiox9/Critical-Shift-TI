shader_type spatial;
// Muebles, muros y personas. El color viene en los vértices y su alfa dice de qué es:
// 0 mate, 1 / 2 / 3 madera con la veta en X / Y / Z, 4 tela, 5 metal o plástico, 6 mueble pintado (en octavos).
#include "res://assets/oficina/ruido.gdshaderinc"
// Lo que camina usa su propio espacio, para que el dibujo no resbale por el cuerpo.
uniform bool moving = false;
uniform float relief = 1.0;
varying vec3 place;
varying vec3 facing;

void vertex() {
	COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92, lessThan(COLOR.rgb, vec3(0.04045)));
	place = moving ? VERTEX : (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	facing = moving ? NORMAL : mat3(MODEL_MATRIX) * NORMAL;
}

// Claridad de un píxel del dibujo. También sirve de altura: lo oscuro queda hundido.
// along: 0 la veta va por X, 1 por Y, 2 es la testa del tablón.
float tone(vec2 p, int kind, int along, float near) {
	if (kind >= 1 && kind <= 3) {
		if (along == 2) return 0.86 + 0.1 * layers(p * 9.0);
		return 1.0 + (grain(along == 0 ? p : p.yx) - 0.5) * 0.62 * mix(0.35, 1.0, near);
	}
	if (kind == 4) return 1.0 + (layers(p * 5.0) - 0.5) * 0.22;
	return 1.0 + (layers(p * 2.2) - 0.5) * 0.24 + (hash(p * 32.0) - 0.5) * 0.06 * near;
}

void fragment() {
	// Cada cara se dibuja de frente. El pequeño paso hacia dentro evita saltos justo en el borde.
	vec3 out_dir = normalize(facing);
	vec3 side = abs(out_dir);
	vec3 at = place - out_dir * 0.004;
	int axis = side.y > side.x && side.y > side.z ? 1 : (side.x > side.z ? 0 : 2);
	vec2 flat_uv = axis == 1 ? at.xz : (axis == 0 ? at.zy : at.xy);
	vec3 right = axis == 0 ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
	vec3 up = axis == 1 ? vec3(0.0, 0.0, 1.0) : vec3(0.0, 1.0, 0.0);
	float depth = axis == 1 ? at.y : (axis == 0 ? at.x : at.z);
	float near = closeness(flat_uv);
	vec2 p = floor(flat_uv * 32.0) / 32.0;
	// Cada plano recibe otra parte del ruido: dos cajones juntos no salen iguales.
	p += floor(depth * 8.0) * vec2(3.7, 1.9);
	int kind = int(round(COLOR.a * 8.0));
	int grain_axis = kind - 1;
	int along = grain_axis == axis ? 2 : ((axis == 0 && grain_axis == 2) || (axis != 0 && grain_axis == 0) ? 0 : 1);
	float shade = tone(p, kind, along, near);
	vec2 slope = vec2(0.0);
	if (near > 0.0) {
		// Pendiente entre este píxel y sus vecinos.
		slope = vec2(tone(p + vec2(1.0 / 32.0, 0.0), kind, along, near), tone(p + vec2(0.0, 1.0 / 32.0), kind, along, near)) - shade;
	}
	if (kind == 4) {
		// Trama cruzada de tela: cada hilo sube y baja al revés que el de al lado.
		vec2 cell = floor(flat_uv * 64.0);
		float thread = mod(cell.x + cell.y, 2.0) - 0.5;
		shade += thread * 0.06 * near;
		slope += vec2(thread, -thread) * 0.08;
	}
	vec3 bent = normalize(out_dir - (right * slope.x + up * slope.y) * 2.2 * relief * near);
	NORMAL = normalize(mat3(VIEW_MATRIX) * (moving ? MODEL_NORMAL_MATRIX * bent : bent));
	ALBEDO = COLOR.rgb * shade;
	// Mapa de aspereza: el acabado de cada material, con roces y zonas gastadas que brillan distinto.
	float smudge = layers(p * 3.1 + 71.0) - 0.5;
	float rough = 0.92;
	if (kind >= 1 && kind <= 3) rough = (along == 2 ? 0.85 : 0.5) + (1.0 - shade) * 1.1 + smudge * 0.4;
	else if (kind == 4) rough = 0.97;
	else if (kind == 5) rough = 0.4 + smudge * 0.5 + (hash(vec2(p.y * 32.0, 7.0)) - 0.5) * 0.12 * near;
	else if (kind == 6) rough = 0.52 + smudge * 0.5;
	else rough += smudge * 0.15;
	// Lejos el brillo fino se promedia para que no titile.
	ROUGHNESS = clamp(mix(max(rough, 0.6), rough, near), 0.25, 1.0);
}
