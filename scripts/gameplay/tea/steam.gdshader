shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled;

uniform float elapsed;
varying float offset;

void vertex() {
	offset = MODEL_MATRIX[3].x * 3.2;
}

void fragment() {
	float y = 1.0 - UV.y;
	float phase = 10.5 * y - elapsed * 3.0 + offset;
	float x = UV.x - 0.5 - (0.065 + 0.092 * y) * sin(phase);
	float wisp = exp(-x * x * 105.0) + 0.55 * exp(-pow(abs(x - 0.16 * cos(phase)), 2.0) * 65.0);
	ALBEDO = vec3(1.0, 0.89, 0.66);
	ALPHA = 0.38 * wisp * smoothstep(0.0, 0.27, y) * (1.0 - smoothstep(0.3, 1.0, y));
}
