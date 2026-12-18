shader_type spatial;
render_mode cull_disabled;

uniform vec3 knots[56];
uniform float width;

void vertex() {
	int start = int(round(UV.y));
	int i = min(int(UV.x), 5);
	float u = UV.x - float(i);
	// Catmull-Rom interpolation passes through the contact point on the paper.
	vec3 a = knots[start + i];
	vec3 b = knots[start + i + 1];
	vec3 v0 = (b - knots[start + max(0, i - 1)]) * 0.5;
	vec3 v1 = (knots[start + min(6, i + 2)] - a) * 0.5;
	vec3 c = 3.0 * (b - a) - 2.0 * v0 - v1;
	vec3 d = v0 + v1 - 2.0 * (b - a);
	vec3 center = a + u * (v0 + u * (c + u * d));
	vec3 axis = normalize(v0 + u * (2.0 * c + 3.0 * u * d));
	vec3 up = normalize(cross(axis, vec3(0.0, 0.0, 1.0)));
	vec3 radial = VERTEX.x * up + VERTEX.y * cross(axis, up);
	VERTEX = center + width * radial;
	NORMAL = normalize(radial + axis * 0.001);
}

void fragment() {
	vec3 facet = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	facet *= sign(dot(facet, VIEW));
	NORMAL = normalize(mix(NORMAL, facet, 0.7));
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = vec3(0.04, 0.031, 0.069);
	EMISSION = vec3(0.13, 0.17, 0.27) * rim;
	ROUGHNESS = 0.35;
	SPECULAR = 0.35;
}
