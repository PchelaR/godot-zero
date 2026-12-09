shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 rim_color : source_color = vec4(0.85, 0.92, 1.0, 1.0);
uniform vec4 glow_color : source_color = vec4(0.55, 0.45, 1.0, 1.0);
uniform vec4 inner_color : source_color = vec4(0.2, 0.25, 0.8, 1.0);
uniform sampler2D noise : repeat_enable;
uniform float open : hint_range(0.0, 1.0) = 0.0;
uniform float speed = 0.2;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p) / max(open, 0.001);
	float a = atan(p.y, p.x);
	float swirl = texture(noise, vec2(a / 6.28318 * 2.0 + TIME * speed, r * 0.8 - TIME * speed * 1.5)).r;
	float wisps = texture(noise, vec2(a / 6.28318 * 5.0 - TIME * speed * 2.0, r * 2.0)).r;
	float ring = abs(r - 0.8 - (swirl - 0.5) * 0.1);
	float rim = 1.0 - smoothstep(0.0, 0.035, ring);
	float halo = pow(1.0 - smoothstep(0.0, 0.3, ring), 2.0);
	float inside = 1.0 - smoothstep(0.7, 0.82, r);
	float mist = inside * (0.15 + 0.3 * smoothstep(0.45, 0.8, swirl));
	float threads = halo * smoothstep(0.55, 0.7, wisps) * 0.6;
	vec3 tint = mix(inner_color.rgb, glow_color.rgb, clamp(halo + threads, 0.0, 1.0));
	ALBEDO = mix(tint, rim_color.rgb, clamp(rim + threads, 0.0, 1.0));
	ALPHA = clamp(rim + halo * 0.7 + threads + mist, 0.0, 1.0) * step(0.001, open);
}
