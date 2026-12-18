shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform float beat;
uniform float pace;
uniform float call;
uniform float salute;

void vertex() {
	vec4 traits = INSTANCE_CUSTOM;
	float phase = (beat + 0.066 * traits.b) * PI;
	float rock = pace * sin(phase);
	float swing = pace * cos(phase);
	float part = COLOR.a;
	float h = VERTEX.y;
	float rise = pace * (0.023 * cos(phase * 2.0) + 0.016);
	if (part > 0.25 && part < 0.55) {
		float side = part < 0.4 ? -1.0 : 1.0;
		float foot = 1.0 - smoothstep(0.18, 0.81, h);
		VERTEX.z -= side * swing * 0.313 * foot;
		VERTEX.y += max(0.0, side * rock) * 0.144 * foot;
		VERTEX.z += 0.092 * abs(rock) * max(0.0, 1.0 - 2.55 * abs(0.41 - h));
		VERTEX.y -= (1.0 - foot) * rise;
	} else {
		VERTEX.y -= rise;
		if (part > 0.55) {
			float hand = clamp((1.31 - h) * 1.8, 0.0, 1.0);
			if (part < 0.71) {
				VERTEX.z -= 0.247 * swing * hand * (1.0 - salute);
				VERTEX.x -= salute * max(0.0, 1.0 - 2.93 * abs(h - 1.0)) * 0.159;
				VERTEX.y += 0.684 * hand * salute;
			} else {
				VERTEX.z += 0.061 * swing;
			}
		} else if (part > 0.15) {
			VERTEX.y += (h - 1.426) * call * 3.4 - 0.009 * call;
		}
		VERTEX.y += (h > 1.3 ? 0.029 * call : 0.0);
	}
	VERTEX.x += 0.034 * rock * min(h, 1.0);
	COLOR.rgb *= part > 0.05 && part < 0.15 ? (0.46 + 0.55 * traits.r) : (0.65 + 0.42 * traits.g);
}

void fragment() {
	float grain = fract(dot(floor(UV), vec2(0.73, 0.493)));
	ALBEDO = COLOR.rgb * (0.74 + 0.29 * grain);
	ROUGHNESS = 1.0;
}
