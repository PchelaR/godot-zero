shader_type canvas_item;

uniform float vignette : hint_range(0.0, 1.0) = 0.85;
uniform float grain : hint_range(0.0, 0.5) = 0.12;

float hash(vec2 point) {
	return fract(sin(dot(point, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	float edge = smoothstep(0.3, 1.0, length(UV - 0.5) * 1.414) * vignette;
	float noise = (hash(floor(FRAGCOORD.xy / 2.0) + floor(TIME * 24.0)) - 0.5) * grain;
	vec3 color = noise > 0.0 ? vec3(1.0) : vec3(0.0);
	float alpha = abs(noise);
	color = mix(color, vec3(0.0), edge / max(edge + alpha, 0.0001));
	COLOR = vec4(color, 1.0 - (1.0 - alpha) * (1.0 - edge));
}
