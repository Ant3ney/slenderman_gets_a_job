shader_type spatial;
render_mode unshaded, cull_disabled;

uniform float seconds;
uniform float heat;
varying vec3 tint;

void vertex() {
	float seed = VERTEX.z * 13.5;
	float age = fract(seed + seconds * (0.089 + 0.03 * sin(seed)));
	float flake = 0.018 + 0.009 * cos(seed);
	flake *= smoothstep(0.0, 0.21, age) - smoothstep(0.77, 1.0, age);
	vec3 center = VERTEX;
	center.y = mix(6.23, 0.03, age);
	center.x += 0.58 * sin(seed + seconds * 1.24) - sign(center.x) * age * 2.63;
	vec4 view = MODELVIEW_MATRIX * vec4(center, 1.0);
	view.xy += vec2(UV.x * sin(seconds * 3.0 + seed), UV.y) * flake;
	POSITION = PROJECTION_MATRIX * view;
	tint = mix(vec3(0.23, 0.19, 0.21), vec3(1.0, 0.54, 0.135), heat * fract(seed));
}

void fragment() {
	ALBEDO = tint;
}
