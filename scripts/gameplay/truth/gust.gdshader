shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, fog_disabled;

uniform vec3 center;
uniform float speed;
uniform float age;
uniform float drive;
uniform float fold;
uniform bool still;
uniform bool vortex = false;
uniform bool major = false;
uniform float wind_hold;
uniform float wind_end;

varying vec3 location;
varying vec3 tint;
varying float density;
varying float seed;

void vertex() {
	vec4 trait = INSTANCE_CUSTOM;
	vec3 mark = MODEL_MATRIX[3].xyz;
	vec2 offset = mark.xz - center.xz;
	vec2 radial = normalize(offset + vec2(0.001));
	vec2 side = vec2(-radial.y, radial.x);
	float arrive = length(offset) / speed + 0.06 + 0.44 * trait.w;
	float elapsed = age - arrive;
	float hold = major ? wind_hold : 4.05;
	float settle = major ? wind_end : 6.76;
	float wave = smoothstep(-0.055, 0.54, elapsed) * (1.0 - smoothstep(hold, settle, elapsed));
	float flow = vortex ? 1.0 : wave * (major ? 1.0 : 1.0 - smoothstep(8.72, 10.24, age));
	float t = still ? 1.16 + 1.79 * trait.y : (vortex ? age : max(elapsed, 0.0));
	float phase = fract(t * mix(0.55, 1.34, trait.y) * (major ? 1.31 : 1.0) + trait.x);
	float current = sin(2.2 * t + 6.28 * trait.z);
	float curl = major ? max(0.35, fold) : fold;
	vec2 heading = normalize(radial * (1.0 - 0.76 * curl) + side * (0.54 + 0.93 * curl + 0.57 * current));
	float reach = mix(2.4, 7.5, trait.w) * (0.57 + 0.43 * drive);
	float recirculate = major ? (still ? 1.0 : smoothstep(1.46, 3.45, elapsed)) : 0.0;
	float drift = mix(vortex ? 2.7 : 0.32, 0.53 * reach, recirculate);
	vec2 travel = heading * (phase * reach - drift);
	travel += side * (sin(phase * 3.14) * (0.42 + curl));
	float low = 1.0 - smoothstep(0.13, 1.08, mark.y);
	float lift = sin(phase * 3.14) * mix(0.54, 1.72, trait.z) + 0.19 * current;
	float thread = smoothstep(0.18, 0.84, trait.x);
	float span = mix(0.41, 4.62, thread) * (0.64 + drive * 0.64);
	float depth = mix(0.095, 0.89, trait.z) * (0.77 + 0.42 * low);
	depth *= mix(1.80, 0.68, thread);
	if (major) {
		span *= 1.44;
		depth *= 1.52;
	}
	vec3 along = vec3(heading.x, 0.12 + 0.28 * current, heading.y);
	vec3 up = normalize(vec3(side.x * (0.88 * current), 1.0, side.y * (0.88 * current)));
	VERTEX = vec3(travel.x, lift, travel.y) + along * VERTEX.x * span + up * VERTEX.y * depth;
	VERTEX.y += depth * 0.52 * sin(3.14 * UV.x + 3.14 * trait.z);
	location = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	density = flow * drive * smoothstep(0.0, 0.15, phase) * (1.0 - smoothstep(0.61, 1.0, phase));
	density *= (0.44 + 0.56 * trait.z) * (still ? 0.82 : 1.0);
	density *= mix(1.0, 1.55, recirculate);
	if (major && !still) {
		density *= mix(0.54, 0.72, recirculate);
	}
	tint = mix(vec3(0.69, 0.83, 0.99), vec3(0.99, 0.96, 0.88), trait.y);
	tint = mix(tint, vec3(0.93, 0.74, 0.49), low * (0.46 + 0.47 * trait.r));
	seed = trait.z;
}

void fragment() {
	float waist = abs(2.0 * UV.y - 1.0);
	float edge = smoothstep(0.0, 0.36, UV.x) * (1.0 - smoothstep(0.66, 1.0, UV.x));
	float vein = 1.0 - smoothstep(0.06, 0.95, waist + 0.12 * sin(UV.x * 12.0 + seed * 9.0));
	float face = 0.77 + 0.23 * sin(UV.y * 14.0 + UV.x * 17.0 + seed * 8.0);
	float sides = 1.0 - smoothstep(6.13, 6.77 + fold * 2.3, abs(location.x));
	float ends = smoothstep(-3.55 - fold * 2.0, -2.75, location.z) *
		(1.0 - smoothstep(12.81, 14.20 + fold * 2.0, location.z));
	float camera = major ? smoothstep(0.25, 1.30, -VERTEX.z) : smoothstep(0.36, 1.64, -VERTEX.z);
	float height = smoothstep(0.02, 0.16, location.y) * (1.0 - smoothstep(5.65, 7.0, location.y));
	ALBEDO = tint;
	ALPHA = min(0.67, density * edge * vein * face * sides * ends * camera * height * 1.34);
}
