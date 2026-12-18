shader_type spatial;
render_mode cull_disabled, specular_disabled;

// Costumes beyond the solo spotlight read as a dark mass with colored edges.
uniform float warm;
void fragment() {
	float grain = fract(dot(floor(UV), vec2(0.713, 0.499)));
	vec3 cloth = COLOR.rgb * (0.82 + 0.34 * grain);
	vec3 blue = vec3(0.12, 0.237, 0.61);
	vec3 edge = mix(blue, vec3(0.863, 0.227, 0.092), warm);
	float grazing = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.1);
	ALBEDO = cloth * mix(vec3(0.115, 0.168, 0.274), vec3(0.327, 0.218, 0.253), warm);
	EMISSION = (cloth + 0.126) * edge * grazing * 0.744;
	if (COLOR.a < 0.1) {
		EMISSION += cloth * (0.28 + 0.18 * warm);
	}
	ROUGHNESS = 1.0;
}
