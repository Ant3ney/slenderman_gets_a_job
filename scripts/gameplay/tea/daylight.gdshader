shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled;

uniform sampler2D image : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform float distance_to_subject;
uniform float depth_of_field;
uniform float sunlight;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

// Project the back window onto the air behind the bench. The actors occlude
// the rays and a pan changes the apparent spacing of the window bars.
float shafts(vec3 eye, vec3 surface) {
	vec3 ray = surface - eye;
	vec3 pane = eye + ray * ((eye.z + 0.82) / max(0.01, -ray.z));
	float strip = pane.x + 1.87 * pane.y;
	float bars = smoothstep(0.04, 0.21, abs(fract(strip * 0.85) - 0.5));
	float light = smoothstep(-1.5, 0.8, strip) * (1.0 - smoothstep(3.8, 7.5, strip));
	return light * bars * (1.0 - smoothstep(-1.45, -0.62, surface.z));
}

void fragment() {
	float z = textureLod(scene_depth, SCREEN_UV, 0.0).r;
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
		z = z * 2.0 - 1.0;
	#endif
	vec4 point = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0);
	vec3 view = point.xyz / point.w;
	vec3 world = (INV_VIEW_MATRIX * vec4(view, 1.0)).xyz;
	float error = max(0.0, abs(-view.z - distance_to_subject) - depth_of_field);
	float radius = clamp(13.0 * error / max(-view.z, 0.1), 1.0, 9.0);
	float lod = log2(radius);
	vec3 color = textureLod(image, SCREEN_UV, lod).rgb;
	if (radius > 1.0) {
		vec2 r = (radius - 1.0) * 0.55 / VIEWPORT_SIZE;
		for (int i = 0; i < 6; i++) {
			float a = float(i) * 1.0472;
			color += textureLod(image, SCREEN_UV + r * vec2(cos(a), sin(a)), lod).rgb;
		}
		color /= 7.0;
	}
	vec3 haze = textureLod(image, SCREEN_UV, 4.0).rgb;
	float halo = smoothstep(0.47, 0.91, dot(haze, vec3(0.41, 0.47, 0.12)));
	float rays = shafts(INV_VIEW_MATRIX[3].xyz, world);
	vec2 uv = (SCREEN_UV - 0.5) * vec2(1.17, 1.0);
	color = (color - vec3(0.32)) * 1.08 + vec3(0.335, 0.323, 0.332);
	color += vec3(1.0, 0.66, 0.31) * (0.23 * rays + 0.34 * halo) * sunlight;
	color *= 1.0 - 0.35 * smoothstep(0.07, 0.59, dot(uv, uv));
	ALBEDO = color;
	ALPHA = 1.0;
}
