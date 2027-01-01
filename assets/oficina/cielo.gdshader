shader_type sky;
// Cielo de la ciudad con nubes. mundo_fp.gd cambia los colores según la hora.
#include "res://assets/oficina/ruido.gdshaderinc"
uniform vec3 top : source_color = vec3(0.3, 0.52, 0.82);
uniform vec3 horizon : source_color = vec3(0.8, 0.88, 0.94);
uniform vec3 cloud : source_color = vec3(1.0);
uniform vec3 sun_color : source_color = vec3(1.0, 0.9, 0.7);
uniform vec3 sun_dir = vec3(0.3, 0.5, 0.8);
uniform float drift = 0.0;

void sky() {
	float high = max(EYEDIR.y, 0.0);
	vec3 color = mix(horizon, top, pow(high, 0.55));
	float near_sun = max(dot(EYEDIR, normalize(sun_dir)), 0.0);
	color += sun_color * (pow(near_sun, 24.0) * 0.18 + smoothstep(0.9988, 0.9993, near_sun) * 1.2);
	if (EYEDIR.y > 0.01) {
		vec2 p = EYEDIR.xz / (EYEDIR.y + 0.14) * 1.3 + vec2(drift, 0.0);
		float body = layers(p) * 0.65 + layers(p * 2.7 + 9.0) * 0.35;
		float cover = smoothstep(0.5, 0.72, body) * smoothstep(0.01, 0.16, EYEDIR.y);
		float shade = smoothstep(0.5, 0.9, layers(p * 1.4 + vec2(0.12, 0.2)));
		color = mix(color, cloud * (1.0 - shade * 0.16), cover * 0.85);
	}
	COLOR = color;
}
