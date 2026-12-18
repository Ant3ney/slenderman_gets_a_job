shader_type spatial;
render_mode cull_disabled, specular_disabled;

uniform float breeze = 0.0;

void vertex() {
	if (COLOR.a > 0.9 && COLOR.a < 0.98) {
		VERTEX.x += VERTEX.y * breeze * (0.12 + 0.06 * sin(VERTEX.z * 3.0));
	}
}

float patch(vec2 p) {
	vec3 cell = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	cell += dot(cell, cell.yzx + 33.33);
	return fract((cell.x + cell.y) * cell.z);
}

void fragment() {
	vec2 tile = floor(UV);
	float shade = 1.0;
	if (COLOR.a > 0.1 && COLOR.a < 0.9) {
		vec2 scale = COLOR.a > 0.6 ? vec2(0.18, 0.8) : vec2(0.44);
		shade = 0.81 + patch(floor(tile * scale)) * 0.24 + patch(tile) * 0.14;
	}
	vec3 color = COLOR.rgb * shade;
	ALBEDO = COLOR.a < 0.1 ? vec3(0.0) : color;
	EMISSION = COLOR.a < 0.1 ? color : vec3(0.0);
	ROUGHNESS = 1.0;
}
