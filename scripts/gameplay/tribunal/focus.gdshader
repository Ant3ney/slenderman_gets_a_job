shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, depth_draw_never, depth_test_disabled;

uniform sampler2D picture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform float focus_distance;
uniform float sharp_range;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	float z = textureLod(scene_depth, SCREEN_UV, 0.0).r;
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
		z = z * 2.0 - 1.0;
	#endif
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0);
	float depth = -view.z / view.w;
	float error = max(0.0, abs(depth - focus_distance) - sharp_range);
	float radius = min(9.0, (13.0 + focus_distance) * error / max(depth, 0.1));
	float lod = log2(max(1.0, radius));
	vec3 color = textureLod(picture, SCREEN_UV, lod).rgb;
	if (radius > 1.0) {
		vec2 step_uv = (radius - 1.0) * 0.66 / VIEWPORT_SIZE;
		for (int i = 1; i <= 12; i++) {
			float angle = float(i) * 2.399963;
			vec2 offset = vec2(cos(angle), sin(angle)) * sqrt(float(i) / 12.0) * step_uv;
			color += textureLod(picture, SCREEN_UV + offset, lod).rgb;
		}
		color /= 13.0;
	}
	ALBEDO = color;
	ALPHA = 1.0;
}
