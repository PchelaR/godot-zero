shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 color : source_color = vec4(0.8, 0.12, 0.02, 1.0);
uniform vec4 mid_color : source_color = vec4(1.0, 0.45, 0.05, 1.0);
uniform vec4 hot_color : source_color = vec4(1.0, 0.85, 0.4, 1.0);
uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform float seed = 0.0;
uniform float shards = 9.0;
uniform float rings = 4.0;

vec2 hash2(vec2 p) {
	p.x = mod(p.x, shards);
	vec2 q = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
	return fract(sin(q + seed) * 43758.5453);
}

float edge_distance(vec2 x) {
	vec2 cell = floor(x);
	vec2 local = fract(x);
	vec2 nearest_cell = vec2(0.0);
	vec2 nearest = vec2(0.0);
	float best = 8.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 r = g + hash2(cell + g) - local;
			float d = dot(r, r);
			if (d < best) {
				best = d;
				nearest = r;
				nearest_cell = g;
			}
		}
	}
	best = 8.0;
	for (int j = -2; j <= 2; j++) {
		for (int i = -2; i <= 2; i++) {
			vec2 g = nearest_cell + vec2(float(i), float(j));
			vec2 r = g + hash2(cell + g) - local;
			if (dot(nearest - r, nearest - r) > 0.00001) {
				best = min(best, dot(0.5 * (nearest + r), normalize(r - nearest)));
			}
		}
	}
	return best;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	vec2 q = vec2((a / 6.28318 + 0.5) * shards, sqrt(r) * rings);
	float edge = edge_distance(q);
	float width = 0.14 * (1.0 - r) * strength + 0.01;
	float line = 1.0 - smoothstep(width * 0.5, width, edge);
	float halo = (1.0 - smoothstep(width, width * 3.0, edge)) * 0.3;
	float edge_r = mix(0.25, 0.9, strength);
	float reach = 1.0 - smoothstep(edge_r, edge_r + 0.1, r);
	float core = 1.0 - smoothstep(0.0, 0.2 * strength, r);
	vec3 tint = mix(color.rgb, mid_color.rgb, line);
	tint = mix(tint, hot_color.rgb, max(line * step(r, 0.4), core));
	ALBEDO = tint;
	ALPHA = clamp((line + halo) * reach + core, 0.0, 1.0) * min(strength * 2.0, 1.0);
}
