shader_type canvas_item;

void fragment() {
 vec4 sprite = texture(TEXTURE, UV);
 vec3 backdrop = texture(TEXTURE, vec2(0.001)).rgb;
 vec2 p = UV / TEXTURE_PIXEL_SIZE;
 // Preserve dark sprites on the diamond even if they share the backdrop color.
 bool inside = p.y > 83.0 + abs(p.x-398.0)*0.5 && p.y < 514.0 - abs(p.x-496.0)*0.5;
 if (!inside) {
  sprite.a *= step(0.008, distance(sprite.rgb, backdrop));
 }
 COLOR = sprite;
}
