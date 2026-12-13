
shader_type canvas_item;

uniform float time_speed : hint_range(0.0, 5.0) = 0.7;

uniform vec2 pixel_resolution = vec2(480.0, 270.0);

uniform float pixel_strength : hint_range(0.0, 1.0) = 1.0;
uniform float distortion : hint_range(0.0, 0.05) = 0.009;
uniform float wave_strength : hint_range(0.0, 0.05) = 0.006;

uniform float chromatic_strength : hint_range(0.0, 0.02) = 0.002;
uniform float color_intensity : hint_range(0.0, 3.0) = 1.25;
uniform float contrast : hint_range(0.5, 2.0) = 1.15;
uniform float brightness : hint_range(0.0, 2.0) = 1.0;

uniform vec3 color1 : source_color = vec3(0.0, 0.015, 0.08);
uniform vec3 color2 : source_color = vec3(0.0, 0.65, 0.85);
uniform vec3 color3 : source_color = vec3(0.55, 0.05, 0.75);

vec2 pixelate(vec2 uv) {
	vec2 pixel_uv = floor(uv * pixel_resolution) / pixel_resolution;
	return mix(uv, pixel_uv, pixel_strength);
}

void fragment() {
	float t = TIME * time_speed;

	vec2 uv = UV;

	// Ondulations organiques
	float wave1 = sin(uv.y * 18.0 + t * 1.3);
	float wave2 = cos(uv.x * 15.0 - t * 0.8);

	uv.x += wave1 * wave_strength;
	uv.y += wave2 * wave_strength * 0.5;

	// Distorsion animée
	float distortion_x = sin(uv.y * 35.0 + t * 1.7);
	float distortion_y = cos(uv.x * 30.0 + t * 1.2);

	uv += vec2(distortion_x, distortion_y) * distortion;

	// Pixellisation
	vec2 pixel_uv = pixelate(uv);

	// Aberration chromatique
	float red = texture(
		TEXTURE,
		pixel_uv + vec2(chromatic_strength, 0.0)
	).r;

	float green = texture(TEXTURE, pixel_uv).g;

	float blue = texture(
		TEXTURE,
		pixel_uv - vec2(chromatic_strength, 0.0)
	).b;

	vec4 tex = texture(TEXTURE, pixel_uv);
	vec3 result = vec3(red, green, blue);

	// Color grading
	float luminance = dot(result, vec3(0.299, 0.587, 0.114));

	vec3 palette = mix(color1, color2, luminance);
	palette = mix(palette, color3, smoothstep(0.35, 0.9, luminance));

	result = mix(result, palette, 0.35 * color_intensity);

	// Contraste et luminosité
	result = (result - 0.5) * contrast + 0.5;
	result *= brightness;

	// Pulsation lumineuse discrète
	float pulse = 1.0 + sin(t * 1.5) * 0.035;
	result *= pulse;

	COLOR = vec4(result, tex.a) * COLOR;
}
