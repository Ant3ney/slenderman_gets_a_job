shader_type spatial;
render_mode cull_disabled;

uniform float kicker = 0.0;
varying vec3 world;
varying vec3 axis;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	axis = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

float grain(vec2 p) {
	vec3 cell = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	cell += dot(cell, cell.yzx + 33.33);
	return fract((cell.x + cell.y) * cell.z);
}

void fragment() {
	vec3 base = COLOR.rgb;
	float finish = COLOR.a;
	vec2 pixel = floor(UV);
	float wear = grain(floor(pixel * 0.4));
	float speck = grain(pixel);
	float edge = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 2.4);
	float dark = mix(0.57, 1.0, smoothstep(-0.91, 0.84, axis.y));
	float variation = 1.0;
	if (finish < 0.9) {
		variation = 0.77 + 0.24 * wear + 0.135 * speck;
		if (finish < 0.34) {
			variation -= 0.28 * smoothstep(0.42, 0.81, wear * speck);
		} else if (finish > 0.64) {
			variation += 0.181 * grain(floor(pixel * vec2(0.125, 0.86)));
		}
	}
	vec3 rim = mix(vec3(0.1, 0.434, 0.996), vec3(1.0, 0.524, 0.086), smoothstep(-0.23, 0.47, axis.x));
	float gloss = finish > 0.91 ? 0.36 : 0.07;
	bool tile = abs(world.y) < 0.005 && axis.y > 0.95;
	if (tile) {
		vec2 floor_pos = fract((world.xz + vec2(0.36, 0.0)) / 0.72);
		vec2 border = min(floor_pos, 1.0 - floor_pos);
		variation *= mix(0.26, 1.0, smoothstep(0.0, 0.026, min(border.x, border.y)));
		gloss = 0.18;
	}
	ROUGHNESS = 0.9 - gloss;
	SPECULAR = gloss;
	ALBEDO = finish < 0.1 ? vec3(0.0) : base * variation * dark;
	float edge_light = edge * max(0.0, 0.55 + 0.72 * axis.y);
	float glint = pow(max(0.0, dot(normalize(vec3(abs(axis.x), axis.yz)), vec3(0.847, 0.506, 0.16))), 7.0);
	float polish = (edge_light + glint * 0.53) * (0.71 + speck * 0.383);
	vec3 spill = rim * (0.08 * edge_light + kicker * polish);
	EMISSION = finish < 0.1 ? base : (tile ? vec3(0.0) : spill);
}
