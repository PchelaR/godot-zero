shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform vec4 root_color : source_color = vec4(0.2, 0.4, 0.13, 1.0);
uniform vec4 tip_color : source_color = vec4(0.56, 0.78, 0.3, 1.0);
uniform vec4 gust_color : source_color = vec4(0.84, 0.95, 0.56, 1.0);
uniform sampler2D gust_noise : repeat_enable;
uniform vec2 wind_direction = vec2(1.0, 0.4);
uniform float wind_speed = 3.0;
uniform float wind_strength = 0.3;
uniform float gust_size = 25.0;

varying float height;
varying float gust;
varying vec3 tint;

void vertex() {
	height = 1.0 - UV.y;
	tint = COLOR.rgb;
	VERTEX.x *= 1.0 - height * 0.9;
	vec3 root = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec2 direction = normalize(wind_direction);
	vec2 point = (root.xz - direction * TIME * wind_speed) / gust_size;
	gust = textureLod(gust_noise, point, 0.0).r;
	float sway = gust * wind_strength + sin(TIME * 2.0 + root.x * 0.7 + root.z * 0.5) * 0.05;
	vec3 bend = vec3(direction.x, 0.0, direction.y) * sway * height * height;
	VERTEX += inverse(mat3(MODEL_MATRIX)) * bend;
}

void fragment() {
	vec3 color = mix(root_color.rgb, tip_color.rgb, height) * tint;
	color = mix(color, gust_color.rgb, smoothstep(0.55, 0.85, gust) * height);
	ALBEDO = color;
}
