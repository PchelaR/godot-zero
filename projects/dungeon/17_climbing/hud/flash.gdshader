shader_type canvas_item;

uniform vec4 color : source_color = vec4(0.85, 0.1, 0.05, 1.0);
uniform float strength = 0.0;

void fragment() {
	float edge = smoothstep(0.3, 0.75, distance(UV, vec2(0.5)));
	COLOR = vec4(color.rgb, edge * strength);
}
