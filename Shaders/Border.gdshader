
shader_type canvas_item;

uniform float border_width : hint_range(0.005, 0.08) = 0.035;
uniform float glow_intensity : hint_range(0.0, 4.0) = 1.5;
uniform float animation_speed = 0.8;

uniform vec4 metal_color : source_color =
	vec4(0.20, 0.16, 0.15, 1.0);

uniform vec4 glow_color : source_color =
	vec4(1.0, 0.20, 0.025, 1.0);


void fragment() {
	vec2 uv = UV;

	// Distance au bord du rectangle
	float edge = min(
		min(uv.x, 1.0 - uv.x),
		min(uv.y, 1.0 - uv.y)
	);

	// Masque du contour
	float border = 1.0 - smoothstep(
		border_width,
		border_width + 0.008,
		edge
	);

	// Bordure extérieure
	float outer = 1.0 - smoothstep(
		border_width * 1.8,
		border_width * 1.8 + 0.008,
		edge
	);

	// Animation lumineuse
	float perimeter =
		uv.x + uv.y + (1.0 - uv.x) + (1.0 - uv.y);

	float pulse = 0.75 + sin(
		TIME * animation_speed * 2.0 + perimeter * 8.0
	) * 0.25;

	// Reflet qui circule
	float traveling = pow(
		max(
			0.0,
			sin(TIME * animation_speed * 3.0 + perimeter * 6.0)
		),
		8.0
	);

	vec3 color = metal_color.rgb;

	color = mix(
		color,
		glow_color.rgb,
		traveling * 0.65
	);

	color += glow_color.rgb *
		pulse *
		glow_intensity *
		0.45;

	float alpha = max(
		border * 0.95,
		outer * 0.0
	);

	COLOR = vec4(color, alpha);
}
