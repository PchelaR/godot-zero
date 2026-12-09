shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(1.0, 0.4, 0.08, 1.0);
uniform float strength : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float glow = pow(clamp(1.0 - r, 0.0, 1.0), 2.0);
	float rim = 1.0 - smoothstep(0.0, 0.03, abs(r - 0.45 - sin(TIME * 6.0) * 0.02));
	ALBEDO = mix(color.rgb, vec3(1.0, 0.9, 0.6), glow * glow);
	ALPHA = clamp(glow + rim * 0.7, 0.0, 1.0) * strength;
}
