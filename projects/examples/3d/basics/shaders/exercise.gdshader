shader_type spatial;

uniform vec4 albedo : source_color = vec4(0.17, 0.13, 0.11, 1.0);
uniform vec4 rim_color : source_color = vec4(0.91, 0.33, 0.18, 1.0);
uniform float rim_power : hint_range(0.5, 8.0) = 3.0;

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
	ALBEDO = albedo.rgb;
	EMISSION = rim_color.rgb * rim;
}
