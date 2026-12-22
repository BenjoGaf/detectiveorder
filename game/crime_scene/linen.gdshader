shader_type spatial;

instance uniform float power = 1.0;

void fragment() {
	float glow = 1.0 - smoothstep(0.0, 0.6, abs(UV.y - 0.25));
	float pleat = 0.96 + 0.04 * sin(UV.x * 301.59);
	ALBEDO = vec3(0.31, 0.18, 0.08);
	EMISSION = vec3(1.0, 0.61, 0.26) * (0.38 + glow * 1.55) * pleat * power;
}
