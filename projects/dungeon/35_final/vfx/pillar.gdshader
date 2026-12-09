shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(0.4, 1.0, 0.5, 1.0);
uniform sampler2D noise : repeat_enable;
uniform float strength : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float height = 1.0 - UV.y;
	float streaks = texture(noise, vec2(UV.x * 2.0, UV.y * 0.5 + TIME * 0.8)).r;
	float fade = pow(1.0 - height, 1.5) * smoothstep(0.0, 0.1, height);
	ALBEDO = mix(color.rgb, vec3(1.0), streaks * 0.4);
	ALPHA = fade * smoothstep(0.35, 0.75, streaks) * strength;
}
