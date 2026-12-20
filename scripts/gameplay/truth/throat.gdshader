shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform float turn;
uniform float force;
uniform float second;
uniform float glint;
uniform float truth_light;

// The Confrontation's hollow() wind, viewed through the opened wall.
// Break each spiral into the same angular facets as the court's sun relief.
void fragment() {
	vec2 p = (UV - 0.5) * vec2(1.778, 1.0);
	float a = atan(p.y, p.x) - turn * 0.68;
	float r = length(p) * cos(mod(a + 0.157, 0.314) - 0.157);
	float warp = 0.32 * sin(4.0 * a + r) + 0.18 * cos(a - r * 11.0);
	float path = 4.0 * a + r * (21.0 + second * 4.0) + warp;
	float clouds = 0.22 + 0.31 * smoothstep(-0.67, 0.85, sin(path + 0.56 * sin(9.0 * r)));
	clouds += 0.12 * sin(path * 1.5 + warp) + 0.04 * cos(path * 3.0 + 23.0 * r);
	clouds += 0.09 * sin(4.0 * a + r * 85.0 + warp * 4.0);
	clouds += 0.17 * cos(a + warp + 3.0 * r);
	float veil = 1.0 - smoothstep(0.04, 0.89, r);
	vec3 blue = mix(vec3(0.29, 0.39, 0.65), vec3(0.58, 0.65, 0.8), veil);
	vec3 sky = vec3(0.057, 0.051, 0.11) + blue * max(0.0, clouds) * (0.68 + 0.19 * veil);
	float core = 1.0 - smoothstep(0.04, 0.38, r);
	float spoke = 3.0 * a + r * 19.0 + warp;
	float cut = smoothstep(0.73, 0.82, sin(spoke));
	float shaft = smoothstep(0.3, 0.9, sin(spoke - 0.48)) * (1.0 - cut);
	vec3 warm = vec3(1.0, 0.77, 0.52) * (0.12 * cut + 0.32 * core + 0.23 * shaft * veil);
	sky += (0.8 + 0.2 * glint) * mix(vec3(0.09, 0.13, 0.18) * core, warm, second);
	// On "truth" the light catches the spiral behind the moving mist.
	sky += truth_light * vec3(0.85, 0.73, 0.58) * veil * (0.08 + 0.46 * clouds);
	ALBEDO = sky * (0.64 + 0.36 * force);
}
