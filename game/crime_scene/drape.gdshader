shader_type spatial;
render_mode cull_disabled;

void vertex() {
	float hang = 1.0 - UV.y;
	float phase = UV.x * 31.416 + 0.38 * sin(hang * 3.14 + UV.x * 9.0);
	float amplitude = 0.046 + 0.018 * UV.y;
	VERTEX.z += sin(phase) * amplitude;
	NORMAL = normalize(vec3(-cos(phase) * amplitude * 31.416, 0.0, 0.48));
}

void fragment() {
	float hem = smoothstep(0.014, 0.015, min(UV.y, 1.0 - UV.y));
	ALBEDO = vec3(0.022, 0.076, 0.089) * mix(0.68, 1.0, hem);
	ROUGHNESS = 0.94;
	RIM = 0.24;
}
