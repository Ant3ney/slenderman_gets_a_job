shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never;

void fragment() {
	float angle = UV.x + 0.44 * UV.y + VIEW.x * 0.71;
	float streak = 1.0 - smoothstep(0.02, 0.13, abs(angle - 0.87));
	float margin = 1.0 - smoothstep(0.0, 0.1, min(UV.y, 1.0 - UV.y));
	ALBEDO = vec3(0.65, 0.75, 0.92);
	ALPHA = (0.036 + 0.064 * margin + 0.115 * streak) * smoothstep(0.61, 3.67, -VERTEX.z);
}
