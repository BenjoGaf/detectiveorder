shader_type spatial;

uniform vec3 stain : source_color = vec3(0.44, 0.275, 0.17);
uniform vec2 boards = vec2(1.0);

float hash(vec2 p) {
	vec3 v = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	v += dot(v, v.yzx + 33.33);
	return fract((v.x + v.y) * v.z);
}

float noise_at(vec2 p) {
	vec2 cell = floor(p);
	vec2 t = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(hash(cell), hash(cell + vec2(1, 0)), t.x),
		mix(hash(cell + vec2(0, 1)), hash(cell + vec2(1, 1)), t.x), t.y);
}

void fragment() {
	vec2 p = UV * boards;
	float joint = 1.0;
	if (boards.x > 1.0) {
		p.x += hash(vec2(floor(p.y), 7.0));
		vec2 gap = min(fract(p), 1.0 - fract(p));
		vec2 aa = max(fwidth(p), vec2(0.0001));
		vec2 seams = smoothstep(vec2(0.0), vec2(0.001, 0.006) + aa, gap);
		joint = mix(0.44, 1.0, min(seams.x, seams.y));
	}
	float seed = hash(floor(p));
	vec2 grain = vec2(p.x, p.y + seed * 12.0);
	grain.y += 0.13 * noise_at(grain * vec2(4, 2)) + 0.02 * noise_at(grain * 11.0);
	float rings = noise_at(grain * vec2(3, 25));
	float pores = noise_at(grain * vec2(28, 180));
	ALBEDO = stain * joint * (0.57 + seed * 0.23 + rings * 0.43 + pores * 0.19);
	ROUGHNESS = 0.49 + rings * 0.12;
}
