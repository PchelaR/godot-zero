shader_type spatial;

uniform vec4 albedo : source_color = vec4(0.91, 0.33, 0.18, 1.0);
uniform int bands : hint_range(1, 6) = 3;

void fragment() {
	ALBEDO = albedo.rgb;
}

void light() {
	float intensity = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	float stepped = ceil(intensity * float(bands)) / float(bands);
	DIFFUSE_LIGHT += stepped * ATTENUATION * LIGHT_COLOR / PI;
}
