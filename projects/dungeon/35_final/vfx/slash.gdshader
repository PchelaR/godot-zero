shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(0.9, 0.25, 0.05, 1.0);
uniform vec4 mid_color : source_color = vec4(1.0, 0.6, 0.1, 1.0);
uniform vec4 edge_color : source_color = vec4(1.0, 0.95, 0.6, 1.0);
uniform sampler2D noise : repeat_enable;
uniform float progress : hint_range(0.0, 1.0) = 1.0;
uniform float fade : hint_range(0.0, 1.0) = 1.0;
uniform float sweep = 2.8;
uniform float thickness = 0.6;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float angle = atan(p.x, -p.y);
	float head = mix(-sweep * 0.5, sweep * 0.5, progress);
	float behind = head - angle;
	float along = clamp(1.0 - behind / (sweep * 0.8), 0.0, 1.0) * step(0.0, behind);
	float inner = 0.95 - thickness * sqrt(along);
	float across = clamp((r - inner) / max(0.95 - inner, 0.001), 0.0, 1.0);
	float lines = texture(noise, vec2(angle * 0.12 - progress * 0.2, r * 14.0)).r;
	float chunks = texture(noise, vec2(angle * 0.5 + 3.0, r * 2.5)).r;
	float cut = (1.0 - along) * 0.85 + fade * 1.4;
	float inside = smoothstep(inner, inner + 0.01, r) * (1.0 - smoothstep(0.95, 0.96, r));
	float body = inside * smoothstep(cut, cut + 0.02, chunks * 0.55 + across * 0.5 + along * 0.15);
	float tone = across * 0.7 + lines * 0.5 + along * 0.2;
	vec3 tint = color.rgb;
	tint = mix(tint, mid_color.rgb, step(0.5, tone));
	tint = mix(tint, edge_color.rgb, step(0.85, tone));
	ALBEDO = tint;
	ALPHA = body * (0.7 + 0.3 * lines);
}
