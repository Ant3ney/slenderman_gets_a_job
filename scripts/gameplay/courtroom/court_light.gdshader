shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_never, depth_test_disabled, fog_disabled;

uniform sampler2D image : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform float focus;
uniform float iris;
uniform float sun;
uniform float glow;
uniform vec2 source;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	float z = textureLod(scene_depth, SCREEN_UV, 0.0).r;
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
		z = z * 2.0 - 1.0;
	#endif
	vec4 point = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0);
	vec3 view = point.xyz / point.w;
	vec3 world = (INV_VIEW_MATRIX * vec4(view, 1.0)).xyz;
	float error = max(0.0, abs(-view.z - focus) - 0.76);
	float radius = clamp(iris * error / max(-view.z, 0.1), 1.0, 7.5);
	vec3 color = textureLod(image, SCREEN_UV, log2(radius)).rgb;
	vec2 screen = SCREEN_UV - 0.5;
	float halo = smoothstep(0.63, 0.94, textureLod(image, SCREEN_UV, 4.0).r);
	float column = abs(fract((world.z + 1.72 + world.x * 0.13) / 3.43) - 0.5);
	float band = world.y + 0.435 * (world.x + 6.59);
	float curtain = smoothstep(1.84, 2.32, band) * (1.0 - smoothstep(5.3, 5.8, band));
	float strip = 0.72 + 0.28 * smoothstep(0.02, 0.12, abs(fract(band / 0.72) - 0.5));
	float shafts = smoothstep(0.14, 0.23, column) * strip * curtain * smoothstep(2.3, 5.4, -view.z);
	color += vec3(1.0, 0.68, 0.29) * (0.182 * shafts * sun + 0.212 * halo);
	color *= 1.0 - 0.39 * smoothstep(0.079, 0.59, dot(screen, screen));
	if (glow > 0.0) {
		vec2 d = (SCREEN_UV - source) * vec2(1.778, 1.0);
		float r = length(d);
		float horizon = exp(-abs(d.y) * 157.0 - abs(d.x) * 2.91);
		float diagonal = exp(-abs(d.y + d.x * 0.43) * 126.0 - r * 5.1);
		float streak = exp(-abs(d.y - d.x * 0.19) * 96.0 - r * 4.54);
		float burst = exp(-r * 6.71) + horizon + 0.31 * diagonal + 0.31 * streak;
		float depth = smoothstep(2.9, 6.5, -view.z);
		float aperture = 0.79 + 0.21 * smoothstep(0.012, 0.061, abs(d.x));
		color += vec3(1.0, 0.71, 0.31) * glow * burst * (0.21 + 0.79 * depth) * aperture;
	}
	ALBEDO = color;
	ALPHA = 1.0;
}
