shader_type spatial;
render_mode vertex_lighting;

uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D texture_albedo : source_color, filter_nearest, hint_default_white;
uniform vec2 uv_scale = vec2(3.0, 2.0);
uniform float snap : hint_range(16.0, 512.0) = 100.0;

varying vec3 affine_uv;

void vertex() {
	vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	clip.xy = round(clip.xy / clip.w * snap) / snap * clip.w;
	POSITION = clip;
	affine_uv = vec3(UV * uv_scale * clip.w, clip.w);
}

void fragment() {
	vec2 uv = affine_uv.xy / affine_uv.z;
	ALBEDO = albedo.rgb * texture(texture_albedo, uv).rgb;
}
