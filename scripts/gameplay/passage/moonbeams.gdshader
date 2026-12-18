shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, cull_disabled, fog_disabled;

uniform vec3 tint : source_color;
uniform float strength;
varying vec2 beam;

void vertex() {
	// Facets constructs each shaft from two consecutive triangles.
	int corner = VERTEX_ID % 6;
	beam = vec2(corner == 1 || corner == 2 || corner == 5 ? 1.0 : 0.0,
		corner == 1 || corner == 4 || corner == 5 ? 1.0 : 0.0);
}

void fragment() {
	float soft = 1.0 - smoothstep(0.0, 0.5, abs(beam.x - 0.5));
	float fade = smoothstep(0.04, 0.58, beam.y) * (1.0 - smoothstep(0.68, 1.0, beam.y));
	ALBEDO = tint;
	ALPHA = strength * soft * fade * smoothstep(0.4, 5.0, -VERTEX.z);
}
