
shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;

// Réglages
uniform float scanline_strength : hint_range(0.0, 1.0) = 0.20;
uniform float curvature : hint_range(0.0, 0.2) = 0.035;
uniform float chromatic_aberration : hint_range(0.0, 5.0) = 1.2;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.35;
uniform float brightness : hint_range(0.5, 2.0) = 1.05;
uniform float flicker_strength : hint_range(0.0, 0.1) = 0.015;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 centered = uv * 2.0 - 1.0;

	// Courbure de l'écran
	uv += centered * dot(centered, centered) * curvature;

	// Vérification des limites de l'écran
	float edge = step(0.0, uv.x)
		* step(0.0, uv.y)
		* step(uv.x, 1.0)
		* step(uv.y, 1.0);

	// Aberration chromatique RGB
	float offset = chromatic_aberration * SCREEN_PIXEL_SIZE.x;

	float red = texture(
		screen_texture,
		uv + vec2(offset, 0.0)
	).r;

	float green = texture(screen_texture, uv).g;

	float blue = texture(
		screen_texture,
		uv - vec2(offset, 0.0)
	).b;

	vec3 color = vec3(red, green, blue);

	// Scanlines
	float scanlines = sin(uv.y / SCREEN_PIXEL_SIZE.y * 3.14159);
	float scanline = 1.0 - scanlines * scanline_strength;

	color *= scanline;

	// Vignettage
	float vignette = centered.x * centered.x
		+ centered.y * centered.y;

	float vignette_factor = 1.0
		- vignette * vignette_strength;

	color *= max(vignette_factor, 0.0);

	// Scintillement
	float flicker = 1.0
		- flicker_strength * abs(sin(TIME * 12.0));

	color *= flicker * brightness;

	// Résultat
	COLOR = vec4(color * edge, 1.0);
}
