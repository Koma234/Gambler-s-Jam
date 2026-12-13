
shader_type canvas_item;

// Ta normal map correspondant à l'atlas
uniform sampler2D normal_texture : hint_normal;

// Intensité de la normal map
uniform float normal_strength : hint_range(0.0, 3.0) = 1.0;

void fragment() {
	// Récupère la normale au même endroit que la texture du tileset
	vec3 normal = texture(normal_texture, UV).rgb;

	// Convertit la normale dans l'espace -1 à 1
	normal = normal * 2.0 - 1.0;

	// Contrôle l'intensité de l'effet
	normal.xy *= normal_strength;

	// Normalise le résultat
	normal = normalize(normal);

	// Renvoie la normale au moteur 2D
	NORMAL_MAP = normal * 0.5 + 0.5;
}
