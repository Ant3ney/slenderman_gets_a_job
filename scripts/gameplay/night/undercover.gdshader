shader_type spatial;
render_mode cull_disabled, specular_disabled;

uniform float heat;
uniform float seconds;
varying vec3 ground;

void vertex() {
	ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// A sliver of cold light behind the shoulders and a low, warm source
	// under the faces. The duet keeps its own steady lantern exposure.
	float street = smoothstep(0.95, 3.45, abs(ground.x)) * smoothstep(7.7, 8.9, -ground.z);
	float corner = smoothstep(1.34, 2.28, ground.x);
	float close = smoothstep(-7.8, -1.25, ground.z);
	float light = (0.47 + 0.42 * close) * (1.0 - max(corner, street));
	float grain = fract(dot(floor(UV), vec2(0.321, 0.872)));
	vec3 dye = COLOR.rgb * (0.9 + 0.16 * grain);
	vec3 n = mat3(INV_VIEW_MATRIX) * NORMAL;
	float rim = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.5);
	float edge = max(0.0, dot(n, vec3(-0.55, 0.47, -0.68)));
	float cheek = max(0.0, dot(n, normalize(vec3(-0.4 * ground.x, -0.95, 0.48))));
	float rise = smoothstep(0.3, 1.28, ground.y);
	float flicker = 0.9 + 0.1 * sin(seconds * 2.4 + ground.z * 1.7 + ground.x);
	vec3 low = vec3(0.69, 0.109, 0.041) * (0.28 + heat) * flicker * rise * cheek;
	vec3 moon = vec3(0.17, 0.43, 0.72) * (0.49 * rim + 0.64 * edge);
	ALBEDO = dye * vec3(0.52, 0.61, 0.85) * light;
	EMISSION = ((dye + 0.136) * moon + (dye + 0.069) * low) * light;
	if (COLOR.a < 0.1) {
		EMISSION += COLOR.rgb * (1.0 + heat * 0.59) * light;
	}
	ROUGHNESS = 1.0;
}
