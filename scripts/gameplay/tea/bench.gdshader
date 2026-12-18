shader_type spatial;

float grain(vec2 cell) {
	return fract(sin(dot(cell, vec2(13.5, 32.1))) * 4301.1);
}

void fragment() {
	vec2 texel = floor(UV * vec2(112.0, 96.0));
	float wood = grain(floor(texel * vec2(0.2, 0.5))) * 0.26 + grain(texel) * 0.1;
	float seam = mod(texel.y, 21.0) == 0.0 ? 0.5 : 1.0;
	float flour = (1.0 - smoothstep(0.1, 0.3, length(UV - vec2(0.5, 0.55)))) * pow(grain(texel), 3.0);
	ALBEDO = mix(vec3(0.56, 0.33, 0.19) * (wood + 0.69) * seam, vec3(0.88, 0.7, 0.55), flour);
	ROUGHNESS = 1.0;
}
