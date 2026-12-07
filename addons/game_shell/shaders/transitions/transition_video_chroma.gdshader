shader_type canvas_item;

uniform vec4 key_color : source_color = vec4(1.0, 0.0, 1.0, 1.0);
uniform float similarity : hint_range(0.05, 0.85) = 0.46;
uniform float smoothness : hint_range(0.01, 0.45) = 0.22;
uniform float edge_despill : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float dist = distance(tex.rgb, key_color.rgb);
	float alpha = smoothstep(similarity, similarity + smoothness, dist);

	vec3 rgb = tex.rgb;
	if (key_color.r > 0.7 && key_color.b > 0.7 && key_color.g < 0.3) {
		// Suppress YUV 4:2:0 subsampled magenta edge fringes without touching cyan or sky-blue
		float mag_excess = max(0.0, min(rgb.r, rgb.b) - rgb.g);
		alpha = min(alpha, 1.0 - smoothstep(0.26, 0.62, mag_excess));
		float spill = smoothstep(0.03, 0.24, mag_excess) * edge_despill;
		rgb.b = mix(rgb.b, rgb.g * 0.90, spill);
		rgb.r = mix(rgb.r, min(rgb.r, rgb.g * 1.35 + 0.03), spill);
	} else if (key_color.g > 0.7 && key_color.r < 0.3 && key_color.b < 0.3) {
		// Suppress YUV 4:2:0 subsampled green edge fringes
		float grn_excess = max(0.0, rgb.g - max(rgb.r, rgb.b));
		alpha = min(alpha, 1.0 - smoothstep(0.26, 0.62, grn_excess));
		float spill = smoothstep(0.03, 0.24, grn_excess) * edge_despill;
		rgb.g = mix(rgb.g, max(rgb.r, rgb.b) * 0.92, spill);
	}

	COLOR = vec4(rgb, alpha * tex.a);
}
