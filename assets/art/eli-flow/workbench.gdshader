shader_type canvas_item;
render_mode unshaded;

uniform float progress : hint_range(0.0, 1.0);
uniform float beat;
uniform float motion : hint_range(0.0, 1.0) = 1.0;

const vec2 EYES = vec2(0.503, 0.338);

float hand_area(vec2 uv, vec2 center, vec2 radius) {
	return 1.0 - smoothstep(0.34, 1.0, length((uv - center) / radius));
}

vec2 press_offset(vec2 hands, float phase) {
	vec2 left = vec2(0.013 * cos(phase), 0.022 * sin(phase));
	vec2 right = vec2(-0.015 * cos(phase + 1.8), 0.019 * sin(phase + 2.8));
	return left * hands.x + right * hands.y;
}

float flour_arc(vec2 uv, vec2 center, float phase) {
	vec2 point = (uv - center) / vec2(0.073, 0.052);
	float edge = 1.0 - smoothstep(0.025, 0.09, abs(length(point) - 0.85));
	vec2 direction = vec2(cos(phase), sin(phase));
	return edge * smoothstep(0.12, 0.78, dot(point, direction));
}

void fragment() {
	float zoom = 1.0 + 1.55 * smoothstep(0.0, 0.84, progress);
	zoom += 4.15 * smoothstep(0.72, 1.0, progress);
	vec2 origin = EYES + (UV - EYES) / zoom;

	float ripple = motion * smoothstep(0.16, 0.52, progress);
	float dream = motion * smoothstep(0.43, 0.89, progress);
	float phase = beat * TAU;
	vec2 source = origin;

	// The folds belong to the set around Eli. His gaze stays on the same pixels.
	float side = sign(source.x - EYES.x);
	float room = smoothstep(0.12, 0.25, abs(source.x - EYES.x));
	float crease = abs(source.x - EYES.x) + 0.28 * (source.y - EYES.y) * side;
	float panel = fract(crease * 13.0 + 0.18 * sin(phase * 0.25));
	float pleat = 1.0 - abs(2.0 * panel - 1.0);
	float tilted = smoothstep(0.45, 0.52, panel) - 0.5;
	float wave = sin(29.0 * length((source - vec2(0.30, 0.16)) * vec2(1.0, 0.65)) - phase);
	source.x += side * dream * room * (0.09 * pleat - 0.038);
	source.y += room * (0.012 * ripple * wave + dream * (0.078 * pleat - 0.035) * side);

	vec2 hands = vec2(
		hand_area(source, vec2(0.438, 0.647), vec2(0.095, 0.155)),
		hand_area(source, vec2(0.554, 0.714), vec2(0.100, 0.145))
	);
	float kneading = motion * (0.60 + 0.40 * ripple);
	vec3 color = texture(TEXTURE, clamp(source + kneading * press_offset(hands, phase), 0.001, 0.999)).rgb;
	float trail = ripple * max(hands.x, hands.y) * 0.56;
	if (trail > 0.003) {
		vec3 past = texture(TEXTURE, source + kneading * press_offset(hands, phase - 1.7)).rgb;
		vec3 echo = texture(TEXTURE, source + kneading * press_offset(hands, phase - 3.6)).rgb;
		color = mix(color, 0.64 * past + 0.36 * echo + vec3(0.17, 0.078, 0.015), trail);
	}
	float arcs = flour_arc(source, vec2(0.439, 0.665), phase);
	arcs += flour_arc(source, vec2(0.561, 0.717), phase + 2.8);
	color += ripple * arcs * vec3(0.27, 0.15, 0.048);

	vec3 amber = vec3(0.94, 0.56, 0.25);
	vec3 lavender = vec3(0.40, 0.29, 0.85);
	vec3 light = mix(amber, lavender, 0.5 + tilted);
	color *= 1.0 + ripple * room * (0.08 * wave);
	color = mix(color, color * (0.91 + 0.39 * tilted) + light * 0.20, dream * room);
	float halo = exp(-9.0 * abs(length((source - EYES) * vec2(1.0, 0.62)) - 0.28));
	color += dream * room * halo * light * (0.07 + 0.04 * sin(phase * 0.5));
	if (dream > 0.0) {
		float wall_side = sign(UV.x - EYES.x);
		float across = abs(UV.x - EYES.x);
		float hinge = 0.46 - 0.145 * dream + wall_side * (UV.y - 0.42) * 0.15;
		hinge += 0.031 * dream * sin(phase * 0.25 + wall_side);
		float outside = across - hinge;
		if (outside > 0.0) {
			float paper = outside / 0.074;
			float facet = fract(paper);
			float pleat = 1.0 - abs(2.0 * facet - 1.0);
			float back = smoothstep(0.46, 0.54, facet);
			vec2 wall = vec2(0.5 + wall_side * (0.205 + 0.33 * outside + 0.079 * pleat), UV.y);
			wall.y = mix(0.19, 0.87, wall.y) + wall_side * dream * (0.11 * pleat - 0.05);
			wall.y += 0.017 * sin(phase * 0.5 + across * 27.0);
			vec3 panel = texture(TEXTURE, clamp(wall, 0.001, 0.999)).rgb;
			vec3 paper_light = mix(vec3(1.0, 0.71, 0.30), vec3(0.59, 0.38, 0.86), back);
			panel *= (0.78 + 0.34 * pleat) * (1.0 - 0.29 * back);
			panel += paper_light * (0.16 + 0.17 * back);
			float seam = 1.0 - smoothstep(0.015, 0.075, min(abs(facet - 0.5), facet));
			panel += dream * seam * paper_light * 0.13;
			color = mix(color, panel, dream * smoothstep(0.0, 0.025, outside));
		}
	}
	COLOR = vec4(color, 1.0);
}
