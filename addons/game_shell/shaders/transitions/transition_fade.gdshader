shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform vec4 fill_color : source_color = vec4(0.05, 0.06, 0.09, 1.0);
uniform vec4 accent_color : source_color = vec4(0.35, 0.6, 0.95, 1.0);

void fragment() {
	COLOR = vec4(fill_color.rgb, progress);
}
