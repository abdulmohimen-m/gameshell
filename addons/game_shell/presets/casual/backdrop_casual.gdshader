shader_type canvas_item;
render_mode blend_add;

uniform vec4 sparkle_warm : source_color = vec4(1.0, 0.96, 0.80, 0.22);
uniform vec4 sparkle_cool : source_color = vec4(0.65, 0.92, 1.0, 0.16);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(17.1, 89.3))) * 43758.5453);
}

void fragment() {
	vec2 uv = UV;
	float b_a = 0.0;
	float b_b = 0.0;
	for (int i = 0; i < 12; i++) {
		float fi = float(i);
		vec2 seed = vec2(hash(vec2(fi, 1.7)), hash(vec2(fi, 4.3)));
		vec2 pos = vec2(
			fract(seed.x + TIME * (0.015 + seed.y * 0.015)),
			fract(seed.y + sin(TIME * 0.45 + fi) * 0.03)
		);
		float r = 0.012 + seed.x * 0.025;
		float d = length((uv - pos) * vec2(1.77, 1.0));
		float soft_glow = smoothstep(r * 1.4, 0.0, d) * (0.5 + 0.5 * sin(TIME * 1.8 + fi));
		if (mod(fi, 2.0) < 0.5) {
			b_a += soft_glow * sparkle_warm.a;
		} else {
			b_b += soft_glow * sparkle_cool.a;
		}
	}
	vec3 col = sparkle_warm.rgb * b_a + sparkle_cool.rgb * b_b;
	COLOR = vec4(col, 1.0);
}
