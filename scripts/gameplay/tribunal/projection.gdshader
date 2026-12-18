shader_type canvas_item;
render_mode unshaded;

uniform float exposure = 0.0;
uniform vec3 house_left;
uniform vec3 centre;
uniform vec3 house_right;

vec3 glare(vec3 source, vec2 uv) {
	vec2 ray = (source.xy - uv) * vec2(1.777778, 1.0);
	float d = dot(ray, ray);
	float bloom = 0.052 / (1.0 + d * 47.0) + 0.24 / (1.0 + d * 450.0);
	float streak = exp(-abs(ray.y) * 371.0 - abs(ray.x) * 9.0);
	return source.z * (bloom * vec3(1.0, 0.53, 0.19) + streak * vec3(0.26, 0.145, 0.08));
}

vec3 bright(vec3 rgb) {
	float value = max(max(rgb.r, rgb.g), rgb.b);
	return rgb * smoothstep(0.71, 1.0, value);
}

void fragment() {
	if (exposure <= 0.0) {
		COLOR = texture(TEXTURE, UV);
	} else {
		vec2 p = TEXTURE_PIXEL_SIZE;
		vec3 frame = texture(TEXTURE, UV).rgb;
		vec3 halo = vec3(0.0);
		for (int i = 0; i < 4; i++) {
			vec2 corner = vec2(i < 2 ? -1.0 : 1.0, i % 2 == 0 ? 1.0 : -1.0);
			halo += bright(texture(TEXTURE, UV + corner * p * 2.0).rgb);
			halo += bright(texture(TEXTURE, UV + corner * p * vec2(7.0, 4.0)).rgb) * 0.7;
			halo += bright(texture(TEXTURE, UV + corner * p * vec2(16.0, 1.0)).rgb) * 0.3;
		}
		vec2 offset = (UV - vec2(0.5)) * vec2(1.29, 1.0);
		float vignette = smoothstep(0.12, 0.72, dot(offset, offset));
		vec3 shadows = vec3(0.008, 0.013, 0.045) * (1.0 - smoothstep(0.05, 0.39, frame.b));
		vec3 grade = max(vec3(0.0), (frame - 0.152) * 1.109 + 0.132) + shadows;
		grade = (grade + halo * 0.041) * (1.0 - 0.39 * vignette);
		grade += glare(centre, UV) + glare(house_left, UV) + glare(house_right, UV);
		// Hold back the marquee and crossing spots behind the lyrics.
		float top = 1.0 - smoothstep(0.09, 0.24, UV.y);
		grade *= 1.0 - 0.59 * top * (1.0 - smoothstep(0.16, 0.34, abs(offset.x)));
		COLOR = vec4(mix(frame, grade, exposure), 1.0);
	}
}
