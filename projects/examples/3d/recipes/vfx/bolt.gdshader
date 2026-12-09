shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(0.3, 0.5, 1.0, 1.0);
uniform float strength : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float d = abs(UV.x * 2.0 - 1.0);
	float core = 1.0 - smoothstep(0.2, 0.35, d);
	float glow = pow(1.0 - d, 2.0);
	ALBEDO = mix(color.rgb, vec3(1.0), core);
	ALPHA = clamp(core + glow * 0.8, 0.0, 1.0) * strength;
}
