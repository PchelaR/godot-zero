shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(1.0, 0.8, 0.5, 1.0);
uniform float ray_width : hint_range(0.001, 0.1) = 0.012;
uniform bool plus = false;

void vertex() {
	mat4 world = mat4(normalize(INV_VIEW_MATRIX[0]), normalize(INV_VIEW_MATRIX[1]), normalize(INV_VIEW_MATRIX[2]), MODEL_MATRIX[3]);
	float angle = INSTANCE_CUSTOM.x;
	world = world * mat4(vec4(cos(angle), -sin(angle), 0.0, 0.0), vec4(sin(angle), cos(angle), 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	vec3 size = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	MODELVIEW_MATRIX = VIEW_MATRIX * world * mat4(vec4(size.x, 0.0, 0.0, 0.0), vec4(0.0, size.y, 0.0, 0.0), vec4(0.0, 0.0, size.z, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float halo = pow(clamp(1.0 - r, 0.0, 1.0), 3.0);
	float rays = clamp(ray_width / (abs(p.x * p.y) + ray_width) - r, 0.0, 1.0);
	if (plus) {
		float bar = max(step(abs(p.x), 0.14) * step(abs(p.y), 0.55), step(abs(p.y), 0.14) * step(abs(p.x), 0.55));
		rays = bar;
		halo *= 0.6;
	}
	float core = 1.0 - smoothstep(0.0, 0.22, r);
	vec3 tint = color.rgb * COLOR.rgb;
	ALBEDO = mix(tint, vec3(1.0), max(core, rays * 0.6));
	ALPHA = clamp(rays + halo * 0.9 + core, 0.0, 1.0) * COLOR.a;
}
