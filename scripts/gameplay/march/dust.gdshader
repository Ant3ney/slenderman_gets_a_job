shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

uniform float age;
uniform float brightness;
uniform float spread;

void vertex() {
	vec4 center = MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0);
	center.xy += VERTEX.xy * spread * (0.58 + age * 0.62);
	center.y += age * 0.83;
	POSITION = PROJECTION_MATRIX * center;
}

void fragment() {
	vec2 local = floor(UV * 84.0) / 84.0 - 0.5;
	float angle = atan(local.y, local.x);
	float radius = length(local);
	float ray = 0.5 + 0.5 * cos(9.0 * angle);
	float burst = 1.0 - smoothstep(0.0, 0.21 + 0.15 * ray, radius);
	float lamp = brightness * burst * (1.0 - smoothstep(0.14, 0.44, age));
	float shape = radius + 0.037 * sin(angle * 5.0 + age * 5.2) + 0.042 * cos(angle * 8.0);
	float dust = (1.0 - smoothstep(0.08, 0.43, shape)) * sin(age * PI);
	ALBEDO = mix(vec3(0.37, 0.32, 0.4), vec3(1.0, 0.79, 0.42), lamp);
	ALPHA = clamp(lamp + dust * 0.74, 0.0, 0.84);
}
