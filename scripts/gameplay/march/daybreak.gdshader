shader_type sky;

uniform float blue;
uniform float sunrise;

float hash(vec2 cell) {
	vec3 h = fract(cell.xyx * vec3(0.1013, 0.1091, 0.1177));
	h += dot(h, h.yzx + 23.11);
	return fract((h.x + h.y) * h.z);
}

float wisps(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(cell), hash(cell + vec2(1.0, 0.0)), f.x),
		mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0)), f.x), f.y);
}

void sky() {
	float level = smoothstep(0.04, 0.53, EYEDIR.y);
	vec2 p = floor(EYEDIR.xy * vec2(288.0, 304.0)) / vec2(27.0, 10.0);
	p.y -= 0.37 * p.x;
	float clouds = 0.6 * wisps(p) + 0.31 * wisps(p * 2.5) + 0.09 * wisps(p * 4.0);
	vec3 low = mix(vec3(0.48, 0.19, 0.27), vec3(0.67, 0.59, 0.72), blue);
	vec3 high = mix(vec3(0.09, 0.056, 0.18), vec3(0.27, 0.33, 0.54), blue);
	low = mix(low, vec3(1.0, 0.77, 0.51), sunrise);
	high = mix(high, vec3(0.61, 0.52, 0.78), sunrise);
	vec3 color = mix(low, high, level);
	float edges = smoothstep(0.51, 0.54, clouds);
	color += vec3(0.125, 0.056, 0.045) * edges * (0.24 + 0.76 * sunrise);
	color -= vec3(0.081, 0.083, 0.086) * smoothstep(0.56, 0.68, clouds);
	COLOR = color;
}
