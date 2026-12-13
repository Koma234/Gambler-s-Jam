
shader_type canvas_item;

uniform float fill_amount : hint_range(0.0, 1.0) = 1.0;
uniform float animation_speed : hint_range(0.0, 5.0) = 1.5;
uniform float glow_intensity : hint_range(0.0, 5.0) = 2.0;
uniform float detail_intensity : hint_range(0.0, 3.0) = 1.5;
uniform float edge_intensity : hint_range(0.0, 5.0) = 3.0;
uniform float pulse_intensity : hint_range(0.0, 1.0) = 0.12;

uniform vec4 dark_red : source_color = vec4(0.12, 0.002, 0.012, 1.0);
uniform vec4 blood_red : source_color = vec4(0.75, 0.008, 0.035, 1.0);
uniform vec4 bright_red : source_color = vec4(1.0, 0.035, 0.07, 1.0);
uniform vec4 hot_red : source_color = vec4(1.0, 0.24, 0.16, 1.0);
uniform vec4 white_hot : source_color = vec4(1.0, 0.75, 0.62, 1.0);
uniform vec4 empty_color : source_color = vec4(0.018, 0.008, 0.016, 1.0);

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);

	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));

	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float value = 0.0;
	float amplitude = 0.5;

	for (int i = 0; i < 5; i++) {
		value += noise(p) * amplitude;
		p *= 2.0;
		amplitude *= 0.5;
	}

	return value;
}

void fragment() {
	vec2 uv = UV;
	float t = TIME * animation_speed;
	float fill = clamp(fill_amount, 0.0, 1.0);

	// Matière organique
	vec2 p = uv * vec2(8.0, 3.5);

	float n1 = fbm(p + vec2(t * 0.65, -t * 0.2));
	float n2 = fbm(p * 1.8 - vec2(t * 0.4, t * 0.55));
	float n3 = noise(p * 3.0 + vec2(-t, t));

	float plasma = n1 * 0.5 + n2 * 0.35 + n3 * 0.15;

	float core = smoothstep(0.25, 0.8, plasma);
	float hot = smoothstep(0.65, 0.95, plasma);

	vec3 energy = mix(dark_red.rgb, blood_red.rgb, core);
	energy = mix(energy, bright_red.rgb, core * 0.7);
	energy = mix(energy, hot_red.rgb, hot * 0.65);

	// Veines lumineuses organiques
	float veins_noise = fbm(vec2(
		uv.x * 22.0 - t * 1.4,
		uv.y * 8.0 + t * 0.3
	));

	float veins = smoothstep(
		0.72,
		0.92,
		veins_noise
	);

	energy += hot_red.rgb * veins * detail_intensity * 0.45;

	// Micro-particules
	vec2 cells = floor(uv * vec2(60.0, 16.0));
	float particle = hash21(cells);
	float sparkle = step(0.992, particle);

	sparkle *= 0.5 + 0.5 * sin(t * 6.0 + particle * 50.0);

	energy += white_hot.rgb * sparkle * detail_intensity;

	// Pulsation
	float pulse = 1.0 + sin(t * 2.8) * pulse_intensity;
	energy *= pulse * glow_intensity * 0.65;

	// Remplissage
	float filled = 1.0 - smoothstep(
		fill - 0.002,
		fill + 0.002,
		uv.x
	);

	// Bord incandescent
	float edge_distance = abs(uv.x - fill);

	float edge = 1.0 - smoothstep(
		0.0,
		0.035,
		edge_distance
	);

	float edge_core = 1.0 - smoothstep(
		0.0,
		0.008,
		edge_distance
	);

	energy += bright_red.rgb * edge * edge_intensity;
	energy += white_hot.rgb * edge_core * edge_intensity * 0.6;

	// Fond vide
	float background_noise = noise(uv * vec2(40.0, 12.0));

	vec3 empty = empty_color.rgb;
	empty += blood_red.rgb * background_noise * 0.06;

	// Composition
	vec3 final_color = mix(empty, energy, filled);

	// Lueur interne
	final_color += bright_red.rgb * filled * 0.06;

	COLOR = vec4(final_color, COLOR.a);
}
