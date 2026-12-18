shader_type spatial;
render_mode unshaded, depth_draw_never, depth_test_disabled, cull_disabled, fog_disabled;

uniform sampler2D picture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform float focus;
uniform float field;
uniform float pressure;
uniform float clock;
uniform float angle;
uniform float rupture;
uniform bool clean;
uniform float fade;
uniform bool rim;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

float grain(vec2 p) {
	vec3 h = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	h += dot(h, h.yzx + 33.33);
	return fract((h.x + h.y) * h.z);
}

// The stage ends behind the detached panels. Long arcs of mist extend that
// rotation through the gaps without putting an effect in front of the cast.
vec3 hollow(vec2 p) {
	float r = length(p);
	float a = atan(p.y, p.x) + angle;
	float warp = 0.32 * sin(4.0 * a + r) + 0.18 * cos(a - r * 11.0);
	float path = 4.0 * a + r * 21.0 + warp;
	float clouds = 0.18 + 0.33 * smoothstep(-0.67, 0.85, sin(path + 0.56 * sin(9.0 * r)));
	clouds += 0.12 * sin(path * 1.5 + warp) + 0.04 * cos(path * 3.0 + 23.0 * r);
	clouds += 0.09 * sin(4.0 * a + r * 85.0 + warp * 4.0);
	clouds += 0.18 * cos(a + warp + 3.0 * r);
	vec3 glow = mix(vec3(0.29, 0.41, 0.63), vec3(0.82, 0.86, 0.96), max(0.0, 1.0 - r * 1.58));
	return vec3(0.052, 0.041, 0.094) + glow * max(0.0, clouds) * smoothstep(0.0, 0.08, r);
}

void fragment() {
	float z = textureLod(scene_depth, SCREEN_UV, 0.0).r;
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
		z = z * 2.0 - 1.0;
	#endif
	vec4 point = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0);
	float depth = -point.z / point.w;
	float error = max(0.0, abs(depth - focus) - field);
	vec2 uv = SCREEN_UV;
	vec2 p = (uv - vec2(0.5)) * vec2(1.61, 1.0);
	float edge = smoothstep(0.37, 0.97, length(p));
	float behind = smoothstep(focus + field, focus + field + 0.7, depth);
	float drift = clean ? 0.0 : edge * behind * smoothstep(0.39, 0.98, pressure);
	float lod = clean ? 0.0 : log2(clamp(14.0 * error / max(depth, 0.1), 1.0, 8.0));
	lod *= 1.0 - 0.65 * rupture;
	vec2 tangent = vec2(-p.y * 0.62, p.x);
	uv += tangent * 0.072 * drift * (1.0 + 0.25 * sin(uv.y * 11.0 + 3.0 * clock));
	vec3 color = textureLod(picture, uv, lod).rgb;
	if (lod > 0.1 && rupture < 0.8) {
		vec2 spread = vec2(exp2(lod) - 1.0) / VIEWPORT_SIZE;
		for (int i = 1; i <= 7; i++) {
			float a = float(i) * 2.399963;
			vec2 offset = vec2(cos(a), sin(a)) * sqrt(float(i) / 7.0) * spread;
			color += textureLod(picture, uv + offset, lod).rgb;
		}
		color *= 0.125;
	}
	if (drift > 0.0 && rupture > 0.0) {
		vec2 offset = tangent * 0.023 * drift * rupture;
		color = color * 0.5 + 0.3 * textureLod(picture, uv + offset, lod).rgb
				+ 0.2 * textureLod(picture, uv + 2.0 * offset, lod).rgb;
	}
	if (rupture > 0.0 && depth > 26.0) {
		color = mix(vec3(0.08, 0.058, 0.10), hollow(p), rupture);
	}
	if (rim) {
		float veil = smoothstep(focus + 0.6, focus + 1.72, depth);
		float cone = 1.0 - smoothstep(0.1, 0.72, length(p * vec2(0.91, 1.16)));
		color += vec3(0.31, 0.39, 0.54) * veil * (0.22 + cone);
	}
	color *= 1.0 - 0.19 * behind * (0.58 + 1.1 * pressure) * (1.0 - rupture);
	color = mix(color, vec3(0.08, 0.058, 0.10), fade * behind);
	float gray = dot(color, vec3(0.29, 0.59, 0.12));
	color = mix(color, vec3(gray), pressure * (0.12 + (0.56 - 0.24 * rupture) * behind));
	color *= 1.0 - edge * (0.09 + pressure * 0.35);
	if (!clean && pressure > 0.38) {
		vec2 cell = floor(SCREEN_UV * vec2(280.0, 160.0));
		float tick = clock * 6.0;
		float noise = mix(grain(cell + floor(tick)), grain(cell + floor(tick) + 1.0), fract(tick));
		color += (noise - 0.5) * edge * smoothstep(0.38, 1.0, pressure) * 0.245;
	}
	ALBEDO = color;
	ALPHA = 1.0;
}
