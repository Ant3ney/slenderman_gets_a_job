shader_type spatial;
render_mode cull_disabled, specular_disabled;

uniform float wind;

void vertex() {
	float u = UV.x;
	float phase = wind * 2.83 - 7.85 * u + 0.618 * UV.y;
	float ripple = phase * 1.87 + 1.416;
	VERTEX.z += u * (0.281 * sin(phase) + 0.067 * sin(ripple));
	VERTEX.y += u * (0.083 * cos(phase) - 0.095);
	NORMAL = normalize(vec3(u * (1.14 * cos(phase) + 0.48 * cos(ripple)), -0.072 * u, 1.0));
}

void fragment() {
	vec3 ivory = vec3(0.973, 0.952, 0.823);
	vec3 cloth = mix(vec3(0.742, 0.073, 0.133), ivory, mod(floor(UV.y * 13.0), 2.0));
	vec2 canton = UV / vec2(0.4, 7.0 / 13.0);
	if (canton.x < 1.0 && canton.y < 1.0) {
		// Nine rows of six and five stars alternate within the canton.
		vec2 grid = canton * vec2(12.0, 10.0);
		float row = clamp(floor(grid.y + 0.5), 1.0, 9.0);
		float stagger = mod(row, 2.0);
		float col = clamp(floor((grid.x - stagger) * 0.5 + 0.5) * 2.0 + stagger, 2.0 - stagger, 10.0 + stagger);
		vec2 d = grid - vec2(col, row);
		float a = mod(atan(d.x, -d.y) + PI * 0.2, PI * 0.4) - PI * 0.2;
		float star = cos(abs(a) - 1.257) * length(d);
		float edge = max(0.014, 0.42 * fwidth(star));
		cloth = mix(vec3(0.059, 0.125, 0.349), ivory, 1.0 - smoothstep(0.17 - edge, 0.17 + edge, star));
	}
	ALBEDO = cloth;
	EMISSION = cloth * 0.179;
	ROUGHNESS = 1.0;
}
