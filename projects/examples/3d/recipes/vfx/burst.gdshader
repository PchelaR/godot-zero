shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(1.0, 0.7, 0.3, 1.0);
uniform float spikes = 14.0;
uniform float seed = 0.0;
uniform float fade : hint_range(0.0, 1.0) = 1.0;
uniform bool billboard = true;

float hash(float n) {
	return fract(sin(n * 12.9898 + seed * 78.233) * 43758.5453);
}

void vertex() {
	if (billboard) {
		mat4 world = mat4(normalize(INV_VIEW_MATRIX[0]), normalize(INV_VIEW_MATRIX[1]), normalize(INV_VIEW_MATRIX[2]), MODEL_MATRIX[3]);
		float angle = INSTANCE_CUSTOM.x;
		world = world * mat4(vec4(cos(angle), -sin(angle), 0.0, 0.0), vec4(sin(angle), cos(angle), 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
		vec3 size = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
		MODELVIEW_MATRIX = VIEW_MATRIX * world * mat4(vec4(size.x, 0.0, 0.0, 0.0), vec4(0.0, size.y, 0.0, 0.0), vec4(0.0, 0.0, size.z, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
		MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
	}
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float turn = atan(p.y, p.x) / 6.28318 + 0.5;
	float sector = floor(turn * spikes);
	float center = (sector + 0.5) / spikes;
	float reach = 0.35 + 0.65 * hash(sector);
	float width = (0.5 / spikes) * clamp(1.0 - r / reach, 0.0, 1.0);
	float spike = step(abs(turn - center), width) * step(r, reach);
	ALBEDO = mix(color.rgb, vec3(1.0), clamp(1.0 - r / reach, 0.0, 1.0));
	ALPHA = spike * (1.0 - fade);
}
