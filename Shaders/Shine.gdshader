
shader_type canvas_item;

uniform float shine_intensity : hint_range(0.0, 3.0) = 1.0;
uniform float animation_speed = 0.45;
uniform float sweep_width = 0.12;

uniform vec4 shine_color : source_color =
	vec4(1.0, 0.88, 0.72, 1.0);


void fragment() {
	vec2 uv = UV;

	float t = TIME * animation_speed;

	// Reflet vertical principal
	float left_reflection = exp(
		-pow((uv.x - 0.12) * 24.0, 2.0)
	);

	// Reflet secondaire
	float right_reflection = exp(
		-pow((uv.x - 0.88) * 35.0, 2.0)
	);

	// Bande lumineuse animée
	float sweep_position = fract(t * 0.35);

	float sweep = exp(
		-pow((uv.y - sweep_position) / sweep_width, 2.0)
	);

	// Reflet supérieur
	float top_glow = exp(-uv.y * 18.0);

	float shine =
		left_reflection * 0.28
		+ right_reflection * 0.10
		+ sweep * 0.18
		+ top_glow * 0.12;

	// Atténuation sur les bords arrondis
	float corner = smoothstep(
		0.0,
		0.045,
		min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y))
	);

	float alpha = shine * shine_intensity * corner;

	COLOR = vec4(
		shine_color.rgb,
		alpha
	);
}
