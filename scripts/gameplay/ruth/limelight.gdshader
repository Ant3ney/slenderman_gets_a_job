shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled;

uniform sampler2D image : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec3 principal;
uniform float pool;
uniform float warmth;
uniform float dawn;
uniform float saturation;
uniform bool lit;
uniform vec3 inner_l;
uniform vec3 inner_r;
uniform vec3 outer_l;
uniform vec3 outer_r;
uniform vec3 side_l;
uniform vec3 side_r;
uniform vec3 pool_l;
uniform vec3 pool_r;
uniform vec2 glint;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

float glare(vec3 lamp, vec2 uv) {
	vec2 aperture = min(lamp.xy, 1.0 - lamp.xy);
	float gain = lamp.z * smoothstep(-0.035, 0.05, min(aperture.x, aperture.y));
	if (gain <= 0.0) {
		return 0.0;
	}
	vec2 d = (uv - lamp.xy) * vec2(1.7778, 1.0);
	float radius = dot(d, d);
	float halo = 0.28 / (0.34 + 66.0 * radius);
	float streak = 0.004 / (abs(d.y) + 0.004 + 0.041 * radius);
	float ray = min(abs(dot(d, glint)), abs(dot(d, vec2(-glint.y, glint.x))));
	float star = 0.0031 / (ray + 0.0026 + 0.17 * radius);
	vec2 ghost = uv - 0.5 + (lamp.xy - 0.5) * 0.77;
	float ring = abs(length(ghost * vec2(1.7778, 1.0)) - 0.096);
	float lens = 0.043 * (1.0 - smoothstep(0.002, 0.024, ring));
	float light = textureLod(image, lamp.xy, 3.0).r;
	return gain * smoothstep(0.3, 0.83, light) * (halo + streak + star + lens);
}

float footprint(vec3 mark, vec2 p) {
	vec2 d = (p - mark.xy) * vec2(0.72, 1.0);
	return mark.z * (1.0 - smoothstep(0.18, 0.76, dot(d, d)));
}

void fragment() {
	float z = textureLod(scene_depth, SCREEN_UV, 0.0).r;
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
		z = z * 2.0 - 1.0;
	#endif
	vec4 point = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0);
	vec3 world = (INV_VIEW_MATRIX * vec4(point.xyz / point.w, 1.0)).xyz;
	float spot = pool * (1.0 - smoothstep(0.34, 0.88, length(world.xz - principal.xz)));
	float warm = max(warmth, spot * 0.74);
	vec3 color = textureLod(image, SCREEN_UV, 0.0).rgb;
	float gray = dot(color, vec3(0.28, 0.59, 0.13));
	vec3 cold = vec3(0.67, 0.77, 0.92) * gray + vec3(0.005, 0.018, 0.037);
	color = mix(cold, color, 0.08 + warm * 0.92 + saturation);
	// A patch of first light from the west window, broken by the timber grilles.
	vec2 pane = world.zy + (world.x + 5.57) * vec2(-0.27, 0.52);
	vec2 bars = abs(fract((pane - vec2(-3.79, 0.824)) / vec2(0.72, 0.66)) - 0.5);
	float stripe = 1.0 - smoothstep(0.31, 0.49, max(bars.x, bars.y));
	float floor_light = (1.0 - smoothstep(0.0, 0.09, world.y)) * smoothstep(0.74, 0.95, pane.y);
	floor_light *= (1.0 - smoothstep(3.73, 4.1, pane.y));
	color += vec3(0.21, 0.14, 0.033) * stripe * dawn * floor_light;
	vec2 v = SCREEN_UV - 0.5;
	color *= 1.0 - (0.55 - 0.35 * warmth) * smoothstep(0.07, 0.47, dot(v, v));
	if (lit) {
		if (world.y < 0.018) {
			color += vec3(0.48, 0.29, 0.11) * (footprint(pool_l, world.xz) + footprint(pool_r, world.xz));
		}
		float amber = glare(inner_l, SCREEN_UV) + glare(inner_r, SCREEN_UV);
		float lilac = glare(outer_l, SCREEN_UV) + glare(outer_r, SCREEN_UV);
		float red = glare(side_l, SCREEN_UV) + glare(side_r, SCREEN_UV);
		color += vec3(1.0, 0.79, 0.35) * amber + vec3(0.59, 0.44, 1.0) * lilac;
		color += vec3(1.0, 0.34, 0.14) * red;
	}
	ALBEDO = color;
	ALPHA = 1.0;
}
