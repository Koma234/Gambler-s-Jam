
shader_type canvas_item;

uniform float fill_amount : hint_range(0.0, 1.0) = 0.0;
uniform float wave_speed = 1.4;
uniform float wave_strength = 0.018;
uniform float bubble_speed = 0.22;
uniform float glow_strength = 1.0;

uniform vec4 empty_color : source_color = vec4(0.045, 0.025, 0.025, 1.0);
uniform vec4 bottom_color : source_color = vec4(1.0, 0.19, 0.015, 1.0);
uniform vec4 top_color : source_color = vec4(1.0, 0.025, 0.008, 1.0);
uniform vec4 surface_color : source_color = vec4(1.0, 0.62, 0.12, 1.0);

float rounded_box(vec2 uv, vec2 half_size, float radius) {
	vec2 q = abs(uv - vec2(0.5)) - half_size + radius;
	return length(max(q, vec2(0.0)))
		+ min(max(q.x, q.y), 0.0) - radius;
}

void fragment() {
	vec2 uv = UV;
	float t = TIME * wave_speed;

	// Forme arrondie du réservoir
	float box_distance = rounded_box(
		uv,
		vec2(0.47, 0.49),
		0.055
	);

	float mask = 1.0 - smoothstep(
		-0.008,
		0.008,
		box_distance
	);

	// Fond sombre
	vec3 color = empty_color.rgb;

	// Surface liquide animée
	float wave =
		sin(uv.x * 17.0 + t * 1.7) * wave_strength
		+ sin(uv.x * 29.0 - t * 1.2) * wave_strength * 0.45;

	float surface = 1.0 - fill_amount + wave;

	// Le liquide monte depuis le bas
	float liquid = step(surface, uv.y);

	// Dégradé incandescent
	float gradient = clamp(
		(1.0 - uv.y - (1.0 - fill_amount)) * 2.0 + 0.5,
		0.0,
		1.0
	);

	vec3 lava = mix(
		bottom_color.rgb,
		top_color.rgb,
		gradient
	);

	// Lueur de la surface
	float surface_glow = exp(
		-abs(uv.y - surface) * 100.0
	);

	lava += surface_color.rgb * surface_glow * 0.65 * glow_strength;

	// Bulles animées
	float bubbles = 0.0;

	for (int i = 0; i < 9; i++) {
		float fi = float(i);

		float x = fract(
			fi * 0.371 + sin(fi * 8.3) * 0.12
		);

		float y = fract(
			1.0 - TIME * bubble_speed * (0.65 + fi * 0.035)
			+ fi * 0.173
		);

		vec2 bubble_position = vec2(
			0.12 + x * 0.76,
			0.12 + y * max(fill_amount, 0.02) * 0.76
		);

		float radius = 0.008 + fract(fi * 0.37) * 0.009;

		float d = distance(uv, bubble_position);

		float bubble = 1.0 - smoothstep(
			radius * 0.65,
			radius,
			d
		);

		bubbles += bubble * liquid;
	}

	lava += vec3(1.0, 0.65, 0.25) * bubbles * 0.9;

	// Mélange du liquide et du fond
	color = mix(color, lava, liquid);

	// Reflet vertical sur le verre
	float reflection = exp(
		-pow((uv.x - 0.13) * 22.0, 2.0)
	);

	color += vec3(1.0, 0.65, 0.35) * reflection * 0.10;

	// Bords lumineux
	float border = smoothstep(0.46, 0.43, abs(uv.x - 0.5));
	color += vec3(1.0, 0.16, 0.025) * border * 0.10 * glow_strength;

	COLOR = vec4(color, mask);
}
