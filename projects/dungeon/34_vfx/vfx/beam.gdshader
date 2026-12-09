shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(1.0, 0.4, 0.08, 1.0);
uniform vec4 core_color : source_color = vec4(1.0, 0.85, 0.4, 1.0);
uniform sampler2D noise : repeat_enable;
uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform float speed = 3.0;

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float core = smoothstep(0.55, 0.95, facing);
	float lines = texture(noise, vec2(UV.x * 4.0, UV.y * 0.15 - TIME * speed)).r;
	float streak = smoothstep(0.5, 0.65, lines);
	float ground = smoothstep(0.75, 1.0, UV.y);
	float top = smoothstep(0.0, 0.5, UV.y);
	ALBEDO = mix(color.rgb, core_color.rgb, clamp(core + streak * 0.5 + ground * 0.5, 0.0, 1.0));
	ALPHA = clamp(0.3 + core * 0.7 + streak * 0.4, 0.0, 1.0) * top * strength;
}
