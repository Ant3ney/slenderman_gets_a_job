shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

uniform float seconds;
uniform float heat;
varying float density;
varying float lamp;

void vertex() {
	float size = UV2.x;
	float phase = UV2.y + 0.077 * MODEL_MATRIX[3].z;
	lamp = float(size < 0.0);
	vec4 p = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	if (size > 0.0) {
		float age = fract(seconds * 0.14 + phase);
		float drift = seconds * 0.61 + phase * 33.8;
		p.x += (1.8 * sin(drift) + 1.58) * age;
		p.y += 7.4 * age;
		size *= 0.61 + age * 0.79;
		density = heat * 0.72 * sin(PI * age);
	} else {
		density = 0.67;
	}
	p.xy += UV * abs(size);
	POSITION = PROJECTION_MATRIX * p;
}

void fragment() {
	float distance_to_center = length(UV);
	if (lamp > 0.5) {
		ALBEDO = vec3(1.0, 0.5, 0.14);
		ALPHA = density * pow(max(0.0, 1.0 - distance_to_center), 2.3);
	} else {
		ALBEDO = mix(vec3(0.66, 0.17, 0.09), vec3(0.18, 0.096, 0.23),
			smoothstep(-0.91, 0.48, UV.y));
		ALPHA = density * (1.0 - smoothstep(0.25, 1.0, distance_to_center));
	}
}
