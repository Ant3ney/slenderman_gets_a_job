shader_type spatial;
render_mode cull_disabled, specular_disabled;

uniform vec3 principal;
uniform float evening;
uniform float sunlight;
varying vec3 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float patch(vec2 p) {
	vec3 cell = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	cell += dot(cell, cell.yzx + 33.33);
	return fract((cell.x + cell.y) * cell.z);
}

// Project the west windows across the paneling without another depth pass.
float window_light() {
	vec2 pane = vec2(world.z + 1.7, world.y) + (6.49 + world.x) * vec2(0.36, 0.49);
	float strip = abs(fract(pane.x / 3.43 + 0.5) - 0.5) * 3.43;
	float width = 1.0 - smoothstep(1.02, 1.16, strip);
	float height = smoothstep(1.94, 2.13, pane.y) * (1.0 - smoothstep(5.52, 5.74, pane.y));
	vec2 mullion = abs(fract((vec2(strip, pane.y) - vec2(0.0, 2.03)) / vec2(0.56, 0.72) + 0.5) - 0.5);
	return width * height * smoothstep(0.0, 0.138, min(mullion.x, mullion.y));
}

void fragment() {
	vec2 pixel = floor(UV);
	vec2 scale = COLOR.a > 0.6 ? vec2(0.18, 0.8) : vec2(0.44);
	float grain = 0.81 + patch(floor(pixel * scale)) * 0.24 + patch(pixel) * 0.14;
	vec3 shade = vec3(0.69, 0.693, 0.784) + vec3(0.46, 0.39, 0.266) * window_light() * sunlight;
	shade *= mix(vec3(1.0), vec3(0.41, 0.46, 0.64), evening);
	float level = smoothstep(0.0, 0.68, world.y);
	shade *= 0.8 + 0.2 * level;
	vec2 offset = world.xz - principal.xz;
	float shadow = (1.0 - smoothstep(0.02, 0.65, length(offset * vec2(0.91, 1.19))));
	float contact = 1.0 - smoothstep(0.03, 0.19, abs(world.y - principal.y));
	shade *= 1.0 - 0.86 * shadow * contact;
	vec3 color = COLOR.rgb * grain * shade;
	ALBEDO = COLOR.a < 0.1 ? vec3(0.0) : color;
	EMISSION = COLOR.a < 0.1 ? COLOR.rgb * mix(vec3(1.0), vec3(0.476, 0.363, 0.334), evening) : vec3(0.0);
	ROUGHNESS = 1.0;
}
