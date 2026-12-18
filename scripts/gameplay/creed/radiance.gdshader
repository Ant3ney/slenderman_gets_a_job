shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

uniform float seconds;
uniform float flare;

float ghost(vec2 p, float size) {
	float radius = length(p) / size;
	return (1.0 - smoothstep(0.86, 1.02, radius)) * (0.16 + 0.66 * radius * radius);
}

void fragment() {
	vec2 uv = (SCREEN_UV - vec2(0.5, 0.54)) * vec2(1.78, 1.0);
	vec2 light = uv + vec2(0.13 * sin(seconds * 0.41), 0.018);
	float angle = atan(light.y, light.x);
	float beams = 0.39 + 0.41 * cos(18.0 * angle + seconds * 0.44)
		+ 0.14 * cos(31.0 * angle - seconds * 0.27);
	float glow = 1.0 - smoothstep(0.0, 1.09, length(light));
	float roll = 0.064 * sin(seconds * 0.67);
	float rings = ghost(uv - vec2(0.76, -0.19 + roll), 0.203)
		+ ghost(uv - vec2(-0.62 + roll, 0.15), 0.131)
		+ ghost(uv - vec2(-0.48, 0.03 + roll), 0.057);
	vec3 gold = mix(vec3(0.97, 0.31, 0.018), vec3(1.0, 0.77, 0.26), glow);
	ALBEDO = gold + vec3(0.26, 0.43, 0.69) * (beams * glow + rings * 0.75);
	ALPHA = clamp(flare * (0.74 + beams * 0.17 + glow * 0.09 + rings * 0.23), 0.0, 0.97);
}
