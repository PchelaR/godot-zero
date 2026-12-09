shader_type spatial;

uniform vec4 albedo : source_color = vec4(0.78, 0.65, 0.86, 1.0);
uniform float height : hint_range(0.0, 1.0) = 0.25;
uniform float wave_length = 2.0;
uniform float speed = 2.0;

void vertex() {
	VERTEX.y += sin(VERTEX.x * wave_length + TIME * speed) * height;
}

void fragment() {
	ALBEDO = albedo.rgb;
	ROUGHNESS = 0.2;
}
