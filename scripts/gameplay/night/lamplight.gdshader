shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled;

uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform float focus;
uniform float field;
uniform float shadow;
uniform float fade;
uniform vec3 lamp;
uniform bool simple;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	float z = textureLod(scene_depth, SCREEN_UV, 0.0).r;
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
		z = z * 2.0 - 1.0;
	#endif
	vec4 point = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0);
	vec3 surface = point.xyz / point.w;
	float depth = -surface.z;
	float behind = smoothstep(focus + field, focus + field + 1.2, depth);
	float blur = max(0.0, abs(depth - focus) - field);
	float radius = simple ? 1.0 : clamp(13.0 * blur / max(depth, 0.1), 1.0, 8.0);
	float lod = log2(radius);
	vec3 color = textureLod(scene, SCREEN_UV, lod).rgb;
	if (radius > 1.0) {
		vec2 step_uv = (radius - 1.0) / VIEWPORT_SIZE;
		for (int i = 1; i <= 7; i++) {
			float a = float(i) * 2.399963;
			vec2 offset = vec2(cos(a), sin(a)) * sqrt(float(i) / 7.0) * step_uv;
			color += textureLod(scene, SCREEN_UV + offset, lod).rgb;
		}
		color *= 0.125;
	}
	if (!simple && lamp.z < 0.0) {
		vec3 ray = normalize(surface);
		float distance_to_wick = length(lamp - ray * clamp(dot(lamp, ray), 0.0, length(surface)));
		float halo = 0.047 / (0.058 + distance_to_wick * distance_to_wick);
		color += halo * vec3(0.63, 0.33, 0.086);
	}
	vec2 uv = (SCREEN_UV - 0.5) * vec2(1.3, 1.0);
	float edges = smoothstep(0.06, 0.65, dot(uv, uv));
	color = color * (1.0 - shadow * behind) * (1.0 - 0.34 * edges);
	ALBEDO = color * (1.0 - fade);
	ALPHA = 1.0;
}
