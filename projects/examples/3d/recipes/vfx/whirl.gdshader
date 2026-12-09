shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(0.75, 0.12, 0.02, 1.0);
uniform vec4 mid_color : source_color = vec4(1.0, 0.45, 0.05, 1.0);
uniform vec4 core_color : source_color = vec4(1.0, 0.85, 0.35, 1.0);
uniform sampler2D noise : repeat_enable;
uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform float speed = 1.5;
uniform float twist = 0.6;
uniform float layers = 7.0;
uniform float sway = 0.15;

void vertex() {
	float h = UV.y;
	VERTEX.xz += vec2(sin(h * 4.0 + TIME * 2.0), cos(h * 3.0 + TIME * 1.6)) * sway * h;
}

void fragment() {
	float h = UV.y;
	float u = UV.x + h * twist - TIME * speed;
	float streak = texture(noise, vec2(u * 2.0, h * layers)).r;
	float fine = texture(noise, vec2(u * 5.0, h * layers * 2.5 + 0.37)).r;
	float edge = 1.0 - abs(dot(NORMAL, VIEW));
	float cut = mix(1.2, 0.38, strength);
	float body = smoothstep(cut, cut + 0.03, streak * 0.75 + fine * 0.35);
	float tone = streak * 0.6 + fine * 0.3 + edge * 0.6;
	vec3 tint = color.rgb;
	tint = mix(tint, mid_color.rgb, step(0.55, tone));
	tint = mix(tint, core_color.rgb, step(0.85, tone));
	tint *= FRONT_FACING ? 1.0 : 0.5;
	float ends = smoothstep(0.0, 0.03, h) * (1.0 - smoothstep(0.96, 1.0, h));
	ALBEDO = tint;
	ALPHA = body * ends * (0.7 + 0.3 * edge);
}
