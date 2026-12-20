shader_type spatial;
render_mode cull_disabled, specular_disabled, fog_disabled;

uniform vec3 center;
uniform float speed;
uniform float age;
uniform float drive;
uniform float fold;
uniform bool still;
uniform bool paper;
uniform bool heavy;
uniform bool major = false;

varying float finish;
varying float shade;

mat3 rotation(float a, float b) {
	float c = cos(a);
	float s = sin(a);
	float d = cos(b);
	float e = sin(b);
	return mat3(vec3(c, s * e, -s * d), vec3(0.0, d, e), vec3(s, -c * e, c * d));
}

void vertex() {
	vec4 trait = INSTANCE_CUSTOM;
	vec3 mark = MODEL_MATRIX[3].xyz;
	vec2 offset = mark.xz - center.xz;
	vec2 outward = normalize(offset + vec2(0.001));
	vec2 crosswind = vec2(-outward.y, outward.x);
	float arrive = length(offset) / speed + mix(0.03, 0.48, trait.y) + (heavy ? 0.22 : 0.0);
	float elapsed = (age - arrive) * (heavy ? 0.74 : 1.0);
	float life = mix(3.42, 6.48, trait.z);
	if (major) {
		life *= paper ? 1.73 : 1.12;
	}
	float t = still ? mix(1.03, 2.06, trait.r) : clamp(elapsed, 0.0, life);
	float air = clamp(t / life, 0.0, 1.0);
	float ride = sin(air * 3.14159);
	if (major) {
		ride = smoothstep(0.0, 1.16, t) * (1.0 - smoothstep(0.38, 1.0, air));
	}
	float drag = 1.0 - exp(-t * (0.88 + 0.46 * trait.x));
	float spread = drag * mix(1.65, 5.94, trait.y) * (0.44 + 0.56 * drive);
	float sweep = t * mix(0.58, 1.42, trait.a) + trait.r * 2.3;
	float curl = sin(sweep) * (0.61 + (paper ? 1.68 : 0.74) * drive) * ride;
	curl *= major ? 1.28 : 1.0;
	vec2 drift = outward * (spread + 0.22 * sin(sweep * 2.13)) + crosswind * curl;
	float lift = ride * mix(0.53, paper ? 3.67 : 2.95, trait.w) * drive;
	lift *= major ? 1.24 : 1.0;
	lift += sin(sweep * 2.54) * ride * (paper ? 0.49 : 0.27);
	vec3 flight = vec3(drift.x, max(-mark.y + 0.05, lift), drift.y);

	float show_particle = smoothstep(0.02, 0.28, elapsed) * (1.0 - smoothstep(life - 0.86, life, elapsed));
	show_particle *= 1.0 - (major && paper ? smoothstep(11.55, 13.8, age) : smoothstep(8.12, 10.23, age));
	vec3 center_at = mark + flight;
	show_particle *= 1.0 - smoothstep(6.1, 6.9 + fold * 1.4, abs(center_at.x));
	show_particle *= smoothstep(-3.45, -2.82, center_at.z) * (1.0 - smoothstep(12.9, 14.1 + fold * 1.5, center_at.z));
	float size = show_particle * mix(paper ? 0.62 : 0.26, paper ? 1.64 : 1.56, trait.r);
	if (heavy) {
		size = show_particle * mix(0.73, 1.44, trait.r);
	}
	float turn = t * (paper ? 4.6 : 3.2) * (0.62 + 0.73 * trait.r);
	mat3 tumble = rotation(sweep + 0.82 * sin(turn), turn + 6.28 * trait.z);
	if (paper) {
		VERTEX.y += sin(UV.x * 4.1 + turn * 2.2) * 0.095;
	} else {
		VERTEX.z *= 0.9 + 2.1 * trait.g * abs(VERTEX.x);
	}
	VERTEX = tumble * VERTEX * size + flight;
	NORMAL = normalize(tumble * NORMAL);
	finish = trait.g;
	shade = trait.r;
}

void fragment() {
	if (paper) {
		float row = floor(UV.y * 10.0);
		float line = step(0.63, fract(UV.y * 10.0));
		line *= smoothstep(0.12, 0.17, UV.x) * (1.0 - smoothstep(0.62, 0.85, UV.x + 0.23 * sin(row * 4.1)));
		vec3 linen = mix(vec3(0.77, 0.64, 0.46), vec3(1.0, 0.96, 0.81), shade);
		ALBEDO = mix(linen, vec3(0.34, 0.22, 0.14), line * 0.61);
		EMISSION = linen * 0.12;
	} else {
		float grain = 0.84 + 0.16 * sin(UV.y * 74.0 + sin(UV.x * 11.0) * 1.3);
		ALBEDO = mix(vec3(0.19, 0.095, 0.046), vec3(0.59, 0.34, 0.16), finish) * grain;
		EMISSION = ALBEDO * 0.18;
	}
	ROUGHNESS = 1.0;
}
