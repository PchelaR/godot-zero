shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(0.4, 1.0, 0.5, 1.0);
uniform float strength : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	ALBEDO = mix(color.rgb, vec3(1.0), rim * 0.5);
	ALPHA = (rim + 0.15) * strength;
}
