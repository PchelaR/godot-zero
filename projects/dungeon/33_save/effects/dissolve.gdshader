shader_type spatial;
render_mode diffuse_toon, specular_disabled;

uniform vec4 albedo : source_color = vec4(0.78, 0.65, 0.86, 1.0);
uniform vec4 edge_color : source_color = vec4(1.0, 0.55, 0.2, 1.0);
uniform sampler2D noise;
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float edge_width = 0.08;

void fragment() {
	float value = texture(noise, UV).r;
	if (value < progress) {
		discard;
	}
	ALBEDO = albedo.rgb;
	if (value < progress + edge_width) {
		ALBEDO = edge_color.rgb;
		EMISSION = edge_color.rgb * 2.0;
	}
}
