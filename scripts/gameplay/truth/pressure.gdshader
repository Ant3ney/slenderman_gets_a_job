shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;

uniform float power;
uniform float intensity;
uniform float major;
uniform float age;
uniform float speed;
uniform float wind_turn;

varying vec3 world_position;
varying float density;
varying vec3 tint;

void vertex() {
	float rise = UV.x;
	float wake = UV.y;
	float elapsed = age - UV2.x;
	float around = UV2.y;
	float curve = around + (0.06 + 0.35 * wake) * wind_turn;
	float swell = smoothstep(0.0, 0.90, age);
	float surge = major * smoothstep(0.20, 0.78, age);
	float radius = 0.36 + speed * max(0.0, elapsed);
	radius += swell * (0.16 * sin(around * 5.0) + 0.10 * sin(around * 11.0 + age));
	radius += surge * (0.32 * sin(around * 5.0 + rise * 4.0) + 0.23 * sin(around * 13.0));
	float height = rise * (2.03 + 2.64 * intensity + 1.42 * surge);
	height += swell * (0.27 + 0.12 * wake) * sin(around * 8.0 + rise * 3.0 + wind_turn * 3.0);
	float floor_y = 0.075 - MODEL_MATRIX[3].y;
	VERTEX.xz = vec2(sin(curve), cos(curve)) * radius;
	VERTEX.y = mix((rise - 0.48) * 1.68, floor_y + height, swell);
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;

	float appear = smoothstep(-0.025, mix(0.13, 0.43, wake), elapsed);
	float fade = 1.0 - smoothstep(2.82, 4.23, elapsed);
	float aisle = mix(0.73, 1.0, smoothstep(-0.72, 0.84, cos(around + 0.28)));
	density = COLOR.g * appear * fade * aisle * mix(0.98, 0.65, wake);
	float spine = 1.0 - smoothstep(0.045, 0.25, abs(rise - 0.51));
	density *= mix(1.0, smoothstep(0.38, 0.93, age), COLOR.b);
	density *= mix(1.0, mix(0.56, 1.57, spine), surge);
	vec3 blue = vec3(0.36, 0.63, 0.98);
	vec3 white = vec3(0.97, 0.98, 1.0);
	vec3 dust = vec3(0.93, 0.82, 0.65);
	tint = mix(blue, white, COLOR.r);
	tint = mix(tint, white, surge * smoothstep(0.47, 0.91, COLOR.r) * 0.64);
	tint = mix(tint, dust, wake * (1.0 - smoothstep(0.10, 0.60, rise)));
}

void fragment() {
	float sides = 1.0 - smoothstep(6.34, 6.76, abs(world_position.x));
	float ends = smoothstep(-3.52, -3.14, world_position.z) *
		(1.0 - smoothstep(13.45, 14.06, world_position.z));
	float ground = smoothstep(0.02, 0.17, world_position.y);
	float eye = smoothstep(0.19, 1.02, -VERTEX.z);
	ALBEDO = tint;
	ALPHA = min(0.80 + 0.07 * major, power * density * sides * ends * ground * eye);
}
