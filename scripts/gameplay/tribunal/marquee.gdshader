shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform float power;
uniform float chase;
uniform float fanfare;

void fragment() {
	float d = length(UV);
	float runner = pow(0.5 + 0.5 * cos(chase - UV2.x), 4.0);
	float bulb = 1.0 - smoothstep(0.14, 0.19, d);
	float halo = pow(max(0.0, 1.0 - d), 3.0);
	float glint = max(0.0, 1.0 - d) * exp(-abs(UV.x * UV.y) * 98.0);
	float gold = power * (0.54 + runner * 0.65 + fanfare * 0.32);
	ALBEDO = gold * (vec3(1.0, 0.71, 0.29) * bulb + vec3(1.0, 0.32, 0.05) * halo
		+ vec3(1.0, 0.82, 0.55) * glint * runner * fanfare);
	ALPHA = 1.0;
}
