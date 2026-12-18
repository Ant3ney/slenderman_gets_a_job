shader_type canvas_item;
render_mode unshaded;

uniform float progress : hint_range(0.0, 1.0);
uniform float elapsed;

float hash_cell(vec2 cell) {
	return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}

float flour(vec2 uv, vec2 grid, float seed, float size) {
	vec2 position = uv * grid;
	vec2 cell = floor(position) + seed;
	vec2 point = vec2(hash_cell(cell), hash_cell(cell + 7.3));
	point = mix(vec2(0.20), vec2(0.80), point);
	float radius = size * mix(0.45, 1.0, hash_cell(cell + 23.1));
	float mote = 1.0 - smoothstep(radius * 0.35, radius, length(fract(position) - point));
	return mote * smoothstep(0.33, 0.86, hash_cell(cell + 5.7));
}

void fragment() {
	vec3 color = texture(TEXTURE, UV).rgb;
	float distant = flour(UV + vec2(-0.005, -0.009) * elapsed, vec2(42.0, 23.0), 8.0, 0.071);
	float foreground = flour(UV + vec2(0.017, -0.018) * elapsed, vec2(16.0, 9.0), 51.0, 0.047);
	float light = smoothstep(0.23, 0.84, dot(color, vec3(0.30, 0.58, 0.12)));
	color = mix(color, vec3(1.0, 0.81, 0.52), distant * (0.21 + 0.39 * light));
	color = mix(color, vec3(1.0, 0.89, 0.71), foreground * (0.22 + 0.42 * light));
	float edge = smoothstep(0.33, 0.75, length((UV - vec2(0.5, 0.46)) * vec2(1.04, 0.84)));
	COLOR = vec4(color * (1.0 - (0.11 + 0.08 * progress) * edge), 1.0);
}
