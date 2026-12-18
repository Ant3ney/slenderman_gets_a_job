shader_type canvas_item;
render_mode unshaded;

uniform float progress : hint_range(0.0, 1.0);
uniform float elapsed;
uniform vec4 camera;
uniform vec4 effort_a;
uniform vec4 effort_b;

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

vec2 weight_shift(vec2 uv, vec4 effort) {
	float falloff = length((uv - effort.xy) / vec2(0.18, 0.21));
	return (1.0 - smoothstep(0.25, 1.0, falloff)) * effort.zw;
}

void fragment() {
	float drift = smoothstep(0.0, 1.0, progress);
	float zoom = mix(1.06, 1.23, drift);
	vec2 source = camera.xy + (UV - camera.xy) / zoom + camera.zw * drift;

	// Let hands and trays move through a single stroke between the cuts.
	float shift = smoothstep(0.02, 0.93, progress) - 0.40;
	source -= shift * (weight_shift(source, effort_a) + weight_shift(source, effort_b));
	vec3 color = texture(TEXTURE, clamp(source, 0.001, 0.999)).rgb;

	float distant = flour(source + vec2(-0.005, -0.009) * elapsed, vec2(42.0, 23.0), 8.0, 0.071);
	float foreground = flour(UV + vec2(0.017, -0.018) * elapsed, vec2(16.0, 9.0), 51.0, 0.047);
	float light = smoothstep(0.23, 0.84, dot(color, vec3(0.30, 0.58, 0.12)));
	color = mix(color, vec3(1.0, 0.81, 0.52), distant * (0.21 + 0.39 * light));
	color = mix(color, vec3(1.0, 0.89, 0.71), foreground * (0.22 + 0.42 * light));
	float edge = smoothstep(0.33, 0.75, length((UV - vec2(0.5, 0.46)) * vec2(1.04, 0.84)));
	COLOR = vec4(color * (1.0 - 0.19 * edge), 1.0);
}
