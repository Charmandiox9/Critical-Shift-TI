shader_type spatial;
render_mode cull_disabled, shadows_disabled, specular_disabled;
// Vidrio de ventanas y tabiques: casi invisible de frente y más claro de lado (Fresnel).
uniform vec3 tint : source_color = vec3(0.62, 0.82, 0.9);
// Franja esmerilada a la altura de la mano, para que se note que ahí no se pasa.
uniform bool band = false;
varying vec3 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float edge = pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 3.0);
	float solid = mix(0.07, 0.5, edge);
	float rough = 0.12;
	if (band) {
		float w = fwidth(place.y);
		float y = place.y;
		float wide = smoothstep(0.92 - w, 0.92 + w, y) * (1.0 - smoothstep(1.14 - w, 1.14 + w, y));
		float thin = smoothstep(1.19 - w, 1.19 + w, y) * (1.0 - smoothstep(1.215 - w, 1.215 + w, y));
		float frost = max(wide * 0.62, thin * 0.62);
		solid = max(solid, frost);
		rough = mix(rough, 0.8, step(0.1, frost));
	}
	ALBEDO = mix(tint, vec3(0.86, 0.93, 0.96), step(0.55, solid));
	ROUGHNESS = rough;
	SPECULAR = 0.35;
	ALPHA = solid;
}
