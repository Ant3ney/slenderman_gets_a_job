shader_type canvas_item;
render_mode unshaded;

uniform float progress : hint_range(0.0, 1.0);
uniform float beat;

void fragment() {
	vec3 color = texture(TEXTURE, UV).rgb;
	float radius = length((UV - vec2(0.5, 0.42)) * vec2(1.78, 1.0));
	float halo = exp(-9.0 * abs(radius - 0.55));
	float dream = smoothstep(0.28, 0.84, progress);
	vec3 light = mix(vec3(1.0, 0.55, 0.24), vec3(0.44, 0.32, 0.92),
		0.5 + 0.5 * sin(5.0 * atan(UV.y - 0.42, UV.x - 0.5) + beat));
	color += light * dream * halo * (0.13 + 0.045 * sin(beat * 3.14159));
	color *= 1.0 - 0.19 * smoothstep(0.5, 0.9, radius) * dream;
	COLOR = vec4(color, 1.0);
}
