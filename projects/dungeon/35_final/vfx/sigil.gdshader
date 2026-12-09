shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(1.0, 0.15, 0.2, 1.0);
uniform float reveal : hint_range(0.0, 1.05) = 0.0;
uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform float spin = 0.15;

float line(float d, float w) {
	return 1.0 - smoothstep(0.0, w, abs(d));
}

float polygon(vec2 p, float sides, float turn) {
	float a = atan(p.y, p.x) + turn;
	float step_angle = 6.28318 / sides;
	return cos(floor(0.5 + a / step_angle) * step_angle - a) * length(p);
}

float hash(float n) {
	return fract(sin(n * 12.9898) * 43758.5453);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float turn = TIME * spin;
	float rings = line(r - 0.97, 0.012) + line(r - 0.9, 0.008) + line(r - 0.62, 0.01) + line(r - 0.56, 0.006);
	rings += line(r - 0.3, 0.008) + line(r - 0.2, 0.012);
	float slice = fract((a + turn) / 6.28318) * 72.0;
	float rune = step(0.25, fract(slice)) * step(0.35, hash(floor(slice))) * step(0.915, r) * step(r, 0.955);
	float spokes = line(fract((a - turn * 2.0) / 6.28318 * 16.0) - 0.5, 0.04 / max(r, 0.1));
	spokes *= step(0.3, r) * step(r, 0.56);
	float squares = line(polygon(p, 4.0, turn) - 0.6, 0.008) + line(polygon(p, 4.0, turn + 0.785) - 0.6, 0.008);
	squares *= step(r, 0.9);
	float thorns = line(fract((a + turn * 3.0) / 6.28318 * 24.0) - 0.5, 0.12 * (r - 0.2) / 0.1);
	thorns *= step(0.2, r) * step(r, 0.3);
	float shape = clamp(rings + rune + spokes * 0.7 + squares + thorns * 0.6, 0.0, 1.0);
	float glow = (1.0 - smoothstep(0.2, 1.0, r)) * 0.18 * step(0.12, r);
	float shown = 1.0 - smoothstep(reveal - 0.05, reveal, r);
	ALBEDO = mix(color.rgb, vec3(1.0, 0.75, 0.75), shape * 0.4);
	ALPHA = clamp(shape + glow, 0.0, 1.0) * shown * strength;
}
