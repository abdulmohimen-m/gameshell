shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.65;
uniform float thickness : hint_range(0.04, 0.45) = 0.16;
uniform float start_angle_rad = -1.5707963;
uniform bool clockwise = true;
uniform bool rounded_caps = true;
uniform vec4 track_color : source_color = vec4(0.18, 0.22, 0.30, 0.75);
uniform vec4 fill_color : source_color = vec4(0.31, 0.56, 0.97, 1.0);
uniform float glow_strength : hint_range(0.0, 1.0) = 0.25;

void fragment() {
	vec2 uv = UV - vec2(0.5);
	float r = length(uv);
	float outer_r = 0.48;
	float inner_r = outer_r - thickness;
	float aa = max(fwidth(r), 0.004);

	float ring_mask = smoothstep(inner_r - aa, inner_r + aa, r) * (1.0 - smoothstep(outer_r - aa, outer_r + aa, r));

	float angle = atan(uv.y, uv.x) - start_angle_rad;
	if (!clockwise) {
		angle = -angle;
	}
	angle = mod(angle + 6.2831853, 6.2831853);
	float norm_angle = angle / 6.2831853;

	float arc_mask = 0.0;
	if (progress >= 0.999) {
		arc_mask = 1.0;
	} else if (progress > 0.001) {
		float angle_aa = aa / max(r * 6.2831853, 0.001);
		arc_mask = 1.0 - smoothstep(progress - angle_aa, progress + angle_aa, norm_angle);

		if (rounded_caps) {
			float mid_r = (inner_r + outer_r) * 0.5;
			float cap_r = thickness * 0.5;
			vec2 start_pt = vec2(cos(start_angle_rad), sin(start_angle_rad)) * mid_r;
			float end_ang = start_angle_rad + (clockwise ? 1.0 : -1.0) * progress * 6.2831853;
			vec2 end_pt = vec2(cos(end_ang), sin(end_ang)) * mid_r;
			float cap_start = 1.0 - smoothstep(cap_r - aa, cap_r + aa, length(uv - start_pt));
			float cap_end = 1.0 - smoothstep(cap_r - aa, cap_r + aa, length(uv - end_pt));
			arc_mask = max(arc_mask, max(cap_start, cap_end));
		}
	}

	vec4 col = mix(track_color, fill_color, clamp(arc_mask, 0.0, 1.0));
	col.rgb += fill_color.rgb * glow_strength * arc_mask * 0.35;
	col.a *= ring_mask;
	COLOR = col;
}
