shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D picture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec2 lamp;
uniform vec3 tint;
uniform float intensity;
uniform float glint;
uniform float recording;

float iris(vec2 p, float r) {
	p = abs(p) / r;
	float d = max(p.y, dot(p, vec2(0.866, 0.5)));
	float rim = smoothstep(0.78, 1.02, d);
	return (1.0 - smoothstep(0.94, 1.06, d)) * (0.24 + 0.76 * rim);
}

vec3 glass(vec2 p, vec2 source) {
	vec2 ray = p - source;
	float radius = length(ray);
	float bloom = 0.013 / (radius * radius + 0.023);
	float line = 0.0018 / (abs(ray.y) + 0.0019) * (1.0 - smoothstep(0.02, 0.76, radius));
	float spike = 0.001 / (min(abs(ray.x + ray.y), abs(ray.x - ray.y)) + 0.002);
	vec3 shine = tint * (bloom + line * 0.9 + spike * (1.0 - smoothstep(0.0, 0.16, radius)));
	shine += vec3(0.28,0.13,0.05) * iris(p - source * 0.61, 0.036);
	shine += vec3(0.04,0.16,0.21) * iris(p + source * 0.43, 0.063);
	shine += vec3(0.24,0.14,0.09) * iris(p + source * 0.82, 0.024);
	shine += vec3(0.1,0.06,0.16) * iris(p + source * 1.32, 0.145);
	float ring = length(p + source * 0.71);
	shine += vec3(0.12,0.08,0.05) * (1.0 - smoothstep(0.0, 0.026, abs(ring - 0.37)));
	return shine;
}

void fragment() {
	vec2 aspect = vec2(1.77778, 1.0);
	vec2 p = (UV - vec2(0.5)) * aspect;
	vec3 base = textureLod(picture, SCREEN_UV, 0.0).rgb;
	vec3 soft = textureLod(picture, SCREEN_UV, 3.5).rgb;
	vec3 halo = textureLod(picture, SCREEN_UV, 5.5).rgb;
	float corner = smoothstep(0.14, 1.0, dot(p, p));
	vec3 grade = (base - 0.35) * (1.0 + 0.24 * intensity) + 0.35;
	grade *= 1.0 - corner * (0.32 * recording + 0.22 * intensity);
	grade += intensity * (max(soft - 0.52, vec3(0.0)) * 0.51 + halo * halo * 0.24);
	if (glint > 0.0) {
		vec2 offset = SCREEN_UV - UV;
		vec3 light = textureLod(picture, lamp + offset, 3.0).rgb;
		float reveal = smoothstep(0.25, 0.92, max(max(light.r, light.g), light.b));
		grade += glass(p, (lamp - vec2(0.5)) * aspect) * glint * reveal;
	}
	COLOR = vec4(grade, 1.0);
}
