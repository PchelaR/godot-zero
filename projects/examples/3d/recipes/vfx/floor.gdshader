shader_type spatial;
render_mode specular_disabled;

uniform vec4 light_tile : source_color = vec4(0.16, 0.17, 0.2, 1.0);
uniform vec4 dark_tile : source_color = vec4(0.12, 0.13, 0.15, 1.0);
uniform float tile_size = 1.0;

void fragment() {
	vec2 cell = floor(UV * 30.0 / tile_size);
	float checker = mod(cell.x + cell.y, 2.0);
	ALBEDO = mix(dark_tile.rgb, light_tile.rgb, checker);
	ROUGHNESS = 0.8;
}
