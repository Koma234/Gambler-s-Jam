
shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;

// Pixel art
uniform float pixel_size : hint_range(1.0, 4.0) = 1.0;

// Ambiance
uniform float darkness : hint_range(0.0, 1.0) = 0.12;
uniform float contrast : hint_range(0.5, 2.0) = 1.25;
uniform float saturation : hint_range(0.0, 2.0) = 0.85;

// Lumière
uniform float glow_strength : hint_range(0.0, 2.0) = 0.55;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.20;

// CRT subtil
uniform float scanline_strength : hint_range(0.0, 0.3) = 0.035;

void fragment() {
	vec2 uv = SCREEN_UV;

	// Pixelisation légère
	vec2 resolution = 1.0 / SCREEN_PIXEL_SIZE;
	vec2 pixel_uv = floor(uv * resolution / pixel_size)
		* pixel_size / resolution;

	vec3 color = texture(screen_texture, pixel_uv).rgb;

	// Contraste
	color = (color - 0.5) * contrast + 0.5;

	// Saturation
	float gray = dot(color, vec3(0.299, 0.587, 0.114));
	color = mix(vec3(gray), color, saturation);

	// Assombrissement
	color *= 1.0 - darkness;

	// Lueur des pixels lumineux
	vec2 texel = SCREEN_PIXEL_SIZE * 2.0;

	vec3 glow = vec3(0.0);
	glow += texture(screen_texture, uv + vec2(texel.x, 0.0)).rgb;
	glow += texture(screen_texture, uv - vec2(texel.x, 0.0)).rgb;
	glow += texture(screen_texture, uv + vec2(0.0, texel.y)).rgb;
	glow += texture(screen_texture, uv - vec2(0.0, texel.y)).rgb;

	glow *= 0.25;
	glow = max(glow - vec3(0.55), vec3(0.0));

	color += glow * glow_strength;

	// Vignettage
	vec2 centered = uv * 2.0 - 1.0;
	float vignette = dot(centered, centered);

	color *= 1.0 - vignette * vignette_strength;

	// Scanlines très discrètes
	float scanline = sin(uv.y / SCREEN_PIXEL_SIZE.y * 3.14159);
	color *= 1.0 - scanline * scanline_strength;

	COLOR = vec4(color, 1.0);
}
