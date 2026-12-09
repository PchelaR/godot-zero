shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(0.3, 1.0, 0.5, 1.0);
uniform float reveal : hint_range(0.0, 1.0) = 0.0;
uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform float spin = 0.6;
uniform float crosses = 6.0;

float line(float d, float w) {
	return 1.0 - smoothstep(0.0, w, abs(d));
}

float plus(vec2 q, float size) {
	float bar = size * 0.32;
	return max(step(abs(q.x), bar) * step(abs(q.y), size), step(abs(q.y), bar) * step(abs(q.x), size));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float turn = TIME * spin;
	float rings = line(r - 0.95, 0.02) + line(r - 0.8, 0.012) + line(r - 0.45, 0.01);
	float marks = step(0.82, r) * step(r, 0.93) * step(0.6, fract((a + turn) / 6.28318 * 40.0)) * 0.8;
	float cell = 6.28318 / crosses;
	float local = mod(a + turn + cell * 0.5, cell) - cell * 0.5;
	vec2 q = vec2(cos(local), sin(local)) * r - vec2(0.62, 0.0);
	float symbols = plus(q, 0.09) + plus(p, 0.2);
	float shape = clamp(rings + marks + symbols, 0.0, 1.0);
	float shown = 1.0 - smoothstep(reveal - 0.05, reveal, r);
	ALBEDO = mix(color.rgb, vec3(1.0), shape * 0.35);
	ALPHA = (shape + (1.0 - r) * 0.15 * step(r, 1.0)) * shown * strength;
}
