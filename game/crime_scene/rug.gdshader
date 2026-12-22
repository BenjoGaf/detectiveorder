shader_type spatial;
render_mode cull_disabled;

uniform sampler2D pattern : source_color, filter_linear_mipmap_anisotropic;
instance uniform float rolled = 0.0;

void vertex() {
	// Die Vorderkante in eine Spirale wickeln. Der flache Teil behält seine UVs.
	float length_m = rolled * 0.88;
	float start = 1.47 - length_m;
	float distance_m = VERTEX.z - start;
	if (distance_m > 0.0) {
		float angle = distance_m / 0.077;
		float radius = 0.088 - 0.022 * distance_m;
		VERTEX.z = start + radius * sin(angle);
		VERTEX.y += 0.088 - radius * cos(angle);
		NORMAL = vec3(0.0, cos(angle), -sin(angle));
	}
}

void fragment() {
	vec2 edge = min(UV, 1.0 - UV);
	vec3 cloth = texture(pattern, UV).rgb;
	ALBEDO = min(edge.x, edge.y) < 0.008 ? vec3(0.65, 0.32, 0.08) : cloth;
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
		ALBEDO = vec3(0.27, 0.105, 0.045);
	}
	ROUGHNESS = 0.96;
}
