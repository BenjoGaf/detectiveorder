shader_type spatial;

uniform vec3 fabric : source_color;
uniform bool pillow = false;
varying vec3 local_point;
varying vec3 dimensions;

void vertex() {
	dimensions = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	vec3 point = VERTEX * dimensions;
	float radius = min(0.06, min(dimensions.y, dimensions.z) * 0.4);
	vec3 inner = dimensions * 0.5 - radius;
	vec3 core = clamp(point, -inner, inner);
	vec3 normal = normalize(point - core);
	local_point = core + normal * radius;

	// Die Füllung wölbt die Kissen zwischen den Nähten nach außen.
	vec2 xy = VERTEX.xy * 2.0;
	vec2 falloff = 1.0 - xy * xy;
	float depth = pillow ? 0.06 : 0.018;
	float side = sign(normal.z);
	local_point.z += side * depth * falloff.x * falloff.y;
	normal.xy += abs(normal.z) * 4.0 * depth * xy * falloff.yx / dimensions.xy;
	VERTEX = local_point / dimensions;
	NORMAL = normalize(normal * dimensions);
}

void fragment() {
	vec3 edge = dimensions * 0.5 - abs(local_point);
	float seam = pillow ? abs(local_point.z) : abs(edge.z - 0.028);
	float width = max(fwidth(seam), 0.0001);
	float piping = 1.0 - smoothstep(0.001, 0.002 + width, seam);
	// Feines Gewebe bei größerem Abstand ausblenden.
	vec2 thread = UV * vec2(186.0, 144.0);
	float weave = sin(thread.x * 6.283) * cos(thread.y * 6.283);
	float detail = 1.0 - smoothstep(0.2, 0.85, length(fwidth(thread)));
	ALBEDO = fabric * (1.0 + detail * weave * 0.18 - piping * 0.32);
	ROUGHNESS = 0.89;
	RIM = 0.23;
	RIM_TINT = 0.8;
}
