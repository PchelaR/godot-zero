shader_type canvas_item;

uniform float color_depth : hint_range(2.0, 256.0) = 32.0;
uniform bool dithering = true;

void fragment() {
	vec3 color = texture(TEXTURE, UV).rgb;
	if (dithering) {
		float bayer[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0,
				3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
		ivec2 pixel = ivec2(UV * vec2(textureSize(TEXTURE, 0))) % 4;
		color += (bayer[pixel.y * 4 + pixel.x] / 16.0 - 0.5) / color_depth;
	}
	COLOR = vec4(round(color * color_depth) / color_depth, 1.0);
}
