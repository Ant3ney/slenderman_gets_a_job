shader_type spatial;
render_mode cull_disabled, specular_disabled;

uniform float seconds;
uniform float heat;
uniform float damage;
uniform float rise;
uniform float flare;
uniform float mark;
varying vec3 world;

void vertex() {
	if (COLOR.a > 0.63 && COLOR.a < 0.67) {
		// The shutters jolt out of their frames on the orchestral entrance.
		float split = sign(VERTEX.x);
		float fall = smoothstep(0.06, 0.83, damage);
		VERTEX.y -= fall * (0.48 + split * 0.19 * VERTEX.x);
		VERTEX.z += fall * 0.18 * VERTEX.y;
	} else if (COLOR.a > 0.86 && COLOR.a < 0.91) {
		VERTEX.z += 0.24 * sin(seconds * 2.1 + VERTEX.x * 1.52);
	}
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float patch(vec2 p) {
	vec3 cell = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	cell += dot(cell, cell.yzx + 33.33);
	return fract((cell.x + cell.y) * cell.z);
}

void fragment() {
	vec2 tile = floor(UV);
	vec3 color = COLOR.rgb;
	float texel = max(fwidth(UV.x), fwidth(UV.y));
	float close_range = 1.0 - smoothstep(1.34, 4.6, texel);
	vec3 glow = vec3(0.0);
	float ember = 0.5 + 0.32 * sin(seconds * 2.19 + world.z) + 0.18 * sin(seconds * 3.1 + world.y * 1.9);
	if (COLOR.a < 0.1) {
		glow = color;
		if (COLOR.a > 0.03) {
			float height = 1.0 - 0.76 * fract((world.y - 0.77) / 3.0);
			vec3 pane = vec3(0.94, 0.19 + 0.42 * height, 0.04) * (0.71 + 0.32 * ember);
			glow = mix(color * (0.32 + 0.67 * height), pane, heat);
		}
		color = vec3(0.0);
	} else {
		vec2 scale = COLOR.a > 0.6 ? vec2(0.18, 0.8) : vec2(0.44);
		color *= mix(0.968, 0.77 + patch(floor(tile * scale)) * 0.27 + patch(tile) * 0.18, close_range);
		if (world.y < 0.001) {
			// Staggered setts and the broken reflections between the raised edges.
			vec2 p = world.xz * vec2(2.13, 3.93);
			p.x += 0.5 * mod(floor(p.y), 2.0);
			float value = patch(floor(p));
			vec2 edge = min(fract(p), 1.0 - fract(p));
			float bevel = min(edge.x * 1.71, edge.y) - 0.025;
			float aa = clamp(texel * 0.058, 0.019, 0.29);
			float mortar = smoothstep(-aa, aa, bevel);
			color *= (0.65 + 0.41 * value) * (0.33 + mortar * 0.65);
			float pool = smoothstep(1.6, 6.8, abs(world.x));
			float ripple = 0.26 + value * 0.46 + 0.48 * patch(floor(tile * vec2(0.12, 0.95)));
			float stripe = smoothstep(0.42, 1.0, cos(world.x * 1.76 + world.z * 0.23 + ripple * 0.57));
			float mirrored = pool * (0.11 + stripe * 0.42) * ripple * ripple;
			float gold = 0.5 + 0.5 * cos(world.z * 2.7 + world.x * 1.28 + seconds * 0.43);
			float bars = smoothstep(0.7, 0.96, gold) * rise * 0.22;
			float glint = pow(value, 5.0) * mortar * (0.06 + 0.26 * heat);
			float beyond = smoothstep(0.0, 17.0, mark - world.z);
			glow = mix(vec3(0.44, 0.57, 1.0), vec3(1.0, 0.38, 0.09), heat)
				* (glint + bars + 0.19 * heat * beyond);
			glow += vec3(1.0, 0.51, 0.16) * mirrored * (0.58 + 0.62 * heat) * mortar;
			glow += vec3(1.0, 0.53, 0.18) * flare * (0.12 + 0.79 * beyond);
		} else {
			if (COLOR.a > 0.47 && COLOR.a < 0.53 && abs(NORMAL.y) < 0.9) {
				vec2 brick = UV / vec2(10.2, 4.82);
				brick.x += 0.5 * mod(floor(brick.y), 2.0);
				vec2 joint = min(fract(brick), 1.0 - fract(brick));
				color *= (0.71 + 0.34 * patch(floor(brick))) *
					(0.54 + 0.46 * smoothstep(0.015, 0.06, min(joint.x * 2.0, joint.y)));
			}
			float pool = 0.47 + 0.42 * cos(world.z * 0.785 + world.x * 0.5) + 0.11 * ember;
			glow = color * vec3(1.0, 0.31, 0.06) * pool * (0.23 + heat * 0.68);
			glow *= 1.0 - smoothstep(3.1, 7.8, world.y);
		}
	}
	ALBEDO = color;
	EMISSION = glow;
	ROUGHNESS = 1.0;
}
