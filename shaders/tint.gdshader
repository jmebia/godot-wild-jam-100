shader_type canvas_item;

uniform vec4 tint_color : source_color = vec4(1.0, 0.15, 0.15, 1.0);
uniform float intensity : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 tex_color = texture(TEXTURE, UV);
	// Blends the original pixel toward the red tint while keeping original alpha
	COLOR = vec4(mix(tex_color.rgb, tint_color.rgb, intensity), tex_color.a);
}
