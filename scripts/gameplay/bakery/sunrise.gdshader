shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled;

uniform sampler2D image : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform float sunshine;
uniform float winter;
uniform float dusk;
uniform float focus;
uniform float depth;
uniform float time;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

// The rear grille breaks up the sun. Fade the beams in front of the bread
// rack, where a baker or tray can cross the window without catching glare.
float window_light(vec3 eye, vec3 p) {
	vec3 ray = p - eye;
	vec3 pane = eye + ray * ((eye.z + 1.13) / max(0.01, -ray.z));
	float x = pane.x + 1.69 * pane.y;
	float stripe = smoothstep(0.05, 0.22, abs(fract(x * 0.86) - 0.5));
	float spread = smoothstep(-1.35, 0.53, x) * (1.0 - smoothstep(3.1, 7.0, x));
	float beam = (0.28 + stripe * 0.72) * spread;
	float dust = sin(pane.y * 36.0 + time) * sin(pane.x * 56.0 + time * 0.73);
	return beam * (0.91 + 0.16 * dust) * (1.0 - smoothstep(-2.2, -0.43, p.z));
}

void fragment() {
	float z = textureLod(scene_depth, SCREEN_UV, 0.0).r;
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
		z = z * 2.0 - 1.0;
	#endif
	vec4 point = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0);
	vec3 view = point.xyz / point.w;
	vec3 world = (INV_VIEW_MATRIX * vec4(view, 1.0)).xyz;
	float out_of_focus = max(0.0, abs(view.z + focus) - depth);
	float radius = clamp(7.0 * out_of_focus / max(-view.z, 0.1), 1.0, 4.5);
	vec3 color = textureLod(image, SCREEN_UV, log2(radius)).rgb;
	vec3 haze = textureLod(image, SCREEN_UV, 4.0).rgb;
	float halo = smoothstep(0.51, 0.93, dot(haze, vec3(0.4, 0.5, 0.1)));
	float shafts = window_light(INV_VIEW_MATRIX[3].xyz, world);
	vec3 gold = mix(vec3(1.0, 0.68, 0.34), vec3(1.0, 0.46, 0.23), dusk);
	vec3 tint = mix(gold, vec3(0.71, 0.76, 1.0), winter);
	float distance_haze = smoothstep(4.0, 20.0, -view.z);
	color = mix(color, vec3(0.62, 0.64, 0.85), distance_haze * winter * 0.54);
	color += tint * (halo * 0.27 + shafts * sunshine * 0.31);
	vec2 uv = (SCREEN_UV - vec2(0.5, 0.53)) * vec2(1.15, 1.0);
	color = (color - vec3(0.36)) * 1.06 + vec3(0.366, 0.355, 0.37);
	color *= 1.0 - 0.29 * smoothstep(0.09, 0.56, dot(uv, uv));
	ALBEDO = color;
	ALPHA = 1.0;
}
