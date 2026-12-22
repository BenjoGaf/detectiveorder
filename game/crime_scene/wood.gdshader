shader_type spatial;

uniform vec3 stain : source_color = vec3(0.45, 0.28, 0.17);
uniform vec2 boards = vec2(1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.3, 73.7))) * 4375.3);
}

void fragment() {
	vec2 p = UV * boards;
	p.x += hash(vec2(floor(p.y), 5.0));
	float seed = hash(floor(p));
	vec2 local = fract(p);
	vec2 edge = min(local, 1.0 - local) / max(fwidth(p), vec2(0.0001));
	float seam = smoothstep(0.0, 1.0, min(edge.x, edge.y));
	if (boards.x == 1.0) {
		seam = 1.0;
	}
	float wave = sin(12.0 * p.x + seed * 20.0) + sin(p.x * 36.0 + p.y);
	float grain = sin(p.y * 47.0 + wave * 1.7 + seed * 13.0);
	ALBEDO = stain * (0.75 + seed * 0.42 + grain * 0.035) * mix(0.48, 1.0, seam);
	ROUGHNESS = 0.73 + grain * 0.01;
}
