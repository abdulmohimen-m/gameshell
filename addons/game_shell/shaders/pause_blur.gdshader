shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform float blur_amount : hint_range(0.0, 5.0) = 2.6;
uniform vec4 tint_color : source_color = vec4(0.05, 0.07, 0.12, 0.52);

void fragment() {
	vec2 step_uv = SCREEN_PIXEL_SIZE * blur_amount * 2.2;
	vec3 sum = texture(screen_texture, SCREEN_UV).rgb * 0.20;
	sum += texture(screen_texture, SCREEN_UV + vec2(step_uv.x, 0.0)).rgb * 0.12;
	sum += texture(screen_texture, SCREEN_UV - vec2(step_uv.x, 0.0)).rgb * 0.12;
	sum += texture(screen_texture, SCREEN_UV + vec2(0.0, step_uv.y)).rgb * 0.12;
	sum += texture(screen_texture, SCREEN_UV - vec2(0.0, step_uv.y)).rgb * 0.12;
	sum += texture(screen_texture, SCREEN_UV + step_uv * 0.85).rgb * 0.08;
	sum += texture(screen_texture, SCREEN_UV - step_uv * 0.85).rgb * 0.08;
	sum += texture(screen_texture, SCREEN_UV + vec2(step_uv.x, -step_uv.y) * 0.85).rgb * 0.08;
	sum += texture(screen_texture, SCREEN_UV + vec2(-step_uv.x, step_uv.y) * 0.85).rgb * 0.08;
	COLOR = vec4(mix(sum, tint_color.rgb, tint_color.a), 1.0);
}
