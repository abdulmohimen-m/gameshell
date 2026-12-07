shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform vec4 fill_color : source_color = vec4(0.11, 0.16, 0.28, 1.0);
uniform vec4 accent_color : source_color = vec4(0.32, 0.80, 0.95, 1.0);

void fragment() {
	vec2 p = (UV - vec2(0.5)) * vec2(1.7778, 1.0);
	float dist = length(p);
	float radius = mix(1.15, -0.05, progress);
	float mask = smoothstep(radius - 0.04, radius + 0.04, dist);
	float ring = exp(-pow((dist - radius) * 32.0, 2.0)) * step(0.01, progress) * step(progress, 0.99);
	vec3 col = mix(fill_color.rgb, accent_color.rgb, ring * 0.9);
	COLOR = vec4(col, mask);
}
