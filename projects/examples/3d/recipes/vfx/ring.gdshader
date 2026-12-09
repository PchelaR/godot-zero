shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(1.0, 0.6, 0.2, 1.0);
uniform sampler2D noise : repeat_enable;
uniform float progress : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float width = 0.18 * (1.0 - progress) + 0.015;
	float outer = 1.0 - smoothstep(progress, progress + 0.01, r);
	float inner = smoothstep(progress - width, progress, r);
	float broken = texture(noise, vec2(atan(p.y, p.x) * 0.48, progress * 0.6)).r;
	float band = outer * inner * step(0.32 + progress * 0.25, broken);
	ALBEDO = mix(color.rgb, vec3(1.0), smoothstep(progress - width * 0.4, progress, r));
	ALPHA = band * (1.0 - progress * progress);
}
