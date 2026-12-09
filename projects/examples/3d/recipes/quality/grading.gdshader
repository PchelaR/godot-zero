shader_type canvas_item;

uniform sampler2D screen : hint_screen_texture;
uniform float contrast : hint_range(0.5, 2.0) = 1.1;
uniform float saturation : hint_range(0.0, 2.0) = 1.2;
uniform vec4 light_tint : source_color = vec4(1.0, 0.95, 0.85, 1.0);
uniform vec4 shadow_tint : source_color = vec4(0.8, 0.85, 1.0, 1.0);
uniform float vignette : hint_range(0.0, 1.0) = 0.35;

void fragment() {
	vec3 color = texture(screen, SCREEN_UV).rgb;
	float brightness = dot(color, vec3(0.299, 0.587, 0.114));
	color = mix(vec3(brightness), color, saturation);
	color = (color - 0.5) * contrast + 0.5;
	color *= mix(shadow_tint.rgb, light_tint.rgb, brightness);
	color *= 1.0 - vignette * smoothstep(0.4, 1.0, length(UV - 0.5) * 1.414);
	COLOR = vec4(clamp(color, 0.0, 1.0), 1.0);
}
