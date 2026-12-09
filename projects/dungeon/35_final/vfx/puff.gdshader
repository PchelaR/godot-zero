shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform sampler2D noise : repeat_enable;
uniform sampler2D heat_colors : source_color, repeat_disable;
uniform float erosion_start : hint_range(0.0, 1.0) = 0.05;
uniform float edge : hint_range(0.0, 0.2) = 0.03;
uniform float roughness : hint_range(0.0, 2.0) = 0.5;
uniform float noise_scale = 0.45;
uniform vec4 rim_color : source_color = vec4(1.0, 0.45, 0.1, 1.0);
uniform float rim_strength : hint_range(0.0, 1.0) = 0.0;

varying float age;
varying float seed;

void vertex() {
	mat4 world = mat4(normalize(INV_VIEW_MATRIX[0]), normalize(INV_VIEW_MATRIX[1]), normalize(INV_VIEW_MATRIX[2]), MODEL_MATRIX[3]);
	float angle = INSTANCE_CUSTOM.x;
	world = world * mat4(vec4(cos(angle), -sin(angle), 0.0, 0.0), vec4(sin(angle), cos(angle), 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	vec3 size = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	MODELVIEW_MATRIX = VIEW_MATRIX * world * mat4(vec4(size.x, 0.0, 0.0, 0.0), vec4(0.0, size.y, 0.0, 0.0), vec4(0.0, 0.0, size.z, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
	age = INSTANCE_CUSTOM.y;
	seed = INSTANCE_CUSTOM.x;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float n = texture(noise, UV * noise_scale + vec2(seed * 0.31, seed * 0.17)).r;
	float shape = 1.0 - length(p) + (n - 0.5) * roughness;
	float cut = mix(erosion_start, 1.0, pow(age, 1.5));
	float mask = smoothstep(cut, cut + edge, shape);
	float heat = clamp((shape - cut) * 2.5, 0.0, 1.0);
	vec4 tint = texture(heat_colors, vec2(heat, 0.5));
	float rim = (1.0 - smoothstep(0.0, 0.12, shape - cut)) * rim_strength * (1.0 - age);
	ALBEDO = mix(tint.rgb * COLOR.rgb, rim_color.rgb, rim);
	ALPHA = mask * tint.a * COLOR.a;
}
