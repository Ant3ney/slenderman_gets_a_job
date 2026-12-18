shader_type spatial;
render_mode unshaded, cull_disabled;

uniform float seconds;
uniform float heat;

varying float temperature;

void vertex() {
	float h = COLOR.r;
	float radius = UV2.x;
	float phase = UV2.y;
	float flicker = seconds * 6.0 + phase;
	float height = VERTEX.y * heat;
	if (radius > 0.0) {
		// Swells travel from the foot to the tip as the entire column leans.
		float wave = flicker - h * 8.0;
		float billow = sin(wave) + 0.55 * sin(2.1 * wave + phase);
		float pinch = smoothstep(0.16, 0.76, h) * smoothstep(0.2, 0.92, cos(wave + 0.83));
		float thickness = radius * (1.0 - h * h) * (0.90 + 0.39 * billow);
		vec2 bend = vec2(sin(wave + 1.2), cos(wave + phase)) * radius * 0.74;
		bend.x += 0.28 + 0.4 * sin(3.0 * seconds + VERTEX.x);
		VERTEX.xz += UV * thickness * (1.0 - pinch * 0.84) * sqrt(heat) + h * bend * heat;
		VERTEX.y = -0.07 + height * h * (0.81 + 0.20 * sin(flicker) + 0.09 * cos(wave));
		float edge = abs(normalize(mat3(MODELVIEW_MATRIX) * vec3(UV.x, 0.0, UV.y)).z);
		temperature = 0.74 + 0.26 * edge + 0.08 * billow - 0.70 * h
			+ 0.26 * VERTEX.z - 0.1 * (1.0 - heat);
	} else {
		float age = fract(seconds * (0.43 + phase * 0.065) + phase);
		float size = -radius * sin(PI * age) * smoothstep(0.04, 0.8, heat);
		float drift = age * 8.0 + phase;
		VERTEX.xz += UV * size * (1.0 - abs(h * 2.0 - 1.0));
		VERTEX.xz += vec2(0.72 + sin(drift), cos(drift + phase)) * age;
		VERTEX.x += size * (h - 0.5) * sin(drift) * 2.0;
		VERTEX.y = height * age + size * (h - 0.5) * 4.2;
		temperature = 1.04 - age * 0.77 + 0.18 * sin(flicker);
	}
}

void fragment() {
	float warmth = floor(temperature * 12.0) / 12.0;
	vec3 ember = mix(vec3(0.76, 0.10, 0.04), vec3(1.0, 0.42, 0.045), smoothstep(0.0, 0.45, warmth));
	vec3 amber = mix(ember, vec3(1.0, 0.82, 0.14), smoothstep(0.34, 0.8, warmth));
	ALBEDO = mix(amber, vec3(1.0, 0.98, 0.78), smoothstep(0.77, 1.0, warmth));
}
