shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(0.4, 0.8, 1.0, 1.0);
uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform float spin = 1.5;
uniform float splashes = 16.0;

float hash(float n) {
	return fract(sin(n * 12.9898) * 43758.5453);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float turn = fract((a + TIME * spin) / 6.28318);
	float ring = (1.0 - smoothstep(0.0, 0.03, abs(r - 0.82))) * step(0.1, fract(turn * 4.0));
	float slice = a / 6.28318 + 0.5;
	float sector = floor(slice * splashes);
	float reach = 0.3 + 0.45 * hash(sector);
	float width = (0.4 / splashes) * clamp(1.0 - r / reach, 0.0, 1.0);
	float splash = step(abs(slice - (sector + 0.5) / splashes), width) * step(0.14, r) * step(r, reach);
	float dot_mark = 1.0 - smoothstep(0.05, 0.08, r);
	float pulse = 0.8 + 0.2 * sin(TIME * 8.0);
	float shape = clamp(ring + splash * 0.8 + dot_mark, 0.0, 1.0);
	ALBEDO = mix(color.rgb, vec3(1.0), clamp(ring * 0.6 + dot_mark, 0.0, 1.0));
	ALPHA = shape * strength * pulse;
}
