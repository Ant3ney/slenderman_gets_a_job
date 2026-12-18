shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec3 tint : source_color = vec3(1.0, 0.62, 0.28);
uniform float power = 0.0;
uniform float focus = 0.0;

void fragment() {
	float distance_from_lamp = UV.y;
	float width = mix(0.11, 1.0, distance_from_lamp);
	float across = (UV.x * 2.0 - 1.0) / width;
	float dust = 0.87 + 0.08 * sin(across * 23.0) + 0.05 * sin(across * 39.0);
	float falloff = pow(1.0 - distance_from_lamp, mix(1.8, 0.6, focus));
	float soft = 1.0 - smoothstep(0.26 + 0.43 * focus, 1.0, abs(across));
	float core = focus * (1.0 - smoothstep(0.0, 0.51, abs(across)));
	float visible = smoothstep(1.8, 4.85, -VERTEX.z);
	ALBEDO = (tint * soft + mix(tint, vec3(1.0), 0.3) * core) * power * dust * falloff * visible;
	ALPHA = 1.0;
}
