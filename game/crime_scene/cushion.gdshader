shader_type spatial;

uniform vec3 fabric : source_color;

// Die Rundung in Metern berechnen, damit sie trotz Skalierung gleich breit bleibt.
void vertex() {
	vec3 size = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	vec3 point = VERTEX * size;
	vec3 inner = size * 0.5 - vec3(0.065);
	vec3 core = clamp(point, -inner, inner);
	vec3 outward = normalize(point - core);
	VERTEX = (core + outward * 0.065) / size;
	NORMAL = normalize(outward * size);
}

void fragment() {
	ALBEDO = fabric;
	ROUGHNESS = 0.95;
	RIM = 0.17;
	RIM_TINT = 0.6;
}
