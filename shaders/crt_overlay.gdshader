shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

// Inspector Controls
uniform float curvature : hint_range(0.0, 10.0, 0.1) = 10.0;
uniform float scanline_opacity : hint_range(0.0, 1.0, 0.05) = 0.1;
uniform float scanline_density : hint_range(100.0, 1000.0, 10.0) = 360.0;
uniform float chromatic_aberration : hint_range(0.0, 5.0, 0.1) = .5;
uniform float vignette_strength : hint_range(0.0, 2.0, 0.05) = 0.1;
uniform float brightness : hint_range(0.5, 2.0, 0.05) = 1.1;

vec2 curve_uv(vec2 uv) {
	if (curvature <= 0.0) {
		return uv;
	}
	vec2 centered = uv * 2.0 - 1.0;
	vec2 offset = centered.yx / curvature;
	centered = centered + centered * offset * offset;
	return centered * 0.5 + 0.5;
}

void fragment() {
	vec2 warped_uv = curve_uv(SCREEN_UV);
	
	// Black out pixels outside the curved screen border
	if (warped_uv.x < 0.0 || warped_uv.x > 1.0 || warped_uv.y < 0.0 || warped_uv.y > 1.0) {
		COLOR = vec4(0.0, 0.0, 0.0, 1.0);
	} else {
		// Subtle RGB color separation (chromatic aberration)
		vec2 ca_offset = vec2(chromatic_aberration, 0.0) * SCREEN_PIXEL_SIZE;
		float r = texture(screen_texture, warped_uv - ca_offset).r;
		float g = texture(screen_texture, warped_uv).g;
		float b = texture(screen_texture, warped_uv + ca_offset).b;
		vec3 color = vec3(r, g, b);
		
		// Horizontal scanlines
		float scanline = sin(warped_uv.y * scanline_density * PI) * 0.5 + 0.5;
		color *= 1.0 - (scanline * scanline_opacity);
		
		// Edge vignette
		vec2 vig_uv = warped_uv * (1.0 - warped_uv.yx);
		float vignette = vig_uv.x * vig_uv.y * 15.0;
		vignette = pow(clamp(vignette, 0.0, 1.0), vignette_strength);
		color *= vignette;
		
		// Compensate brightness lost from scanlines/vignette
		color *= brightness;
		
		COLOR = vec4(color, 1.0);
	}
}
