
shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;

// Couleurs
uniform vec4 empty_color : source_color = vec4(0.008, 0.015, 0.035, 1.0);
uniform vec4 liquid_color : source_color = vec4(0.0, 0.55, 0.9, 1.0);
uniform vec4 bright_color : source_color = vec4(0.0, 0.95, 1.0, 1.0);
uniform vec4 glow_color : source_color = vec4(0.15, 0.9, 1.0, 1.0);

// Vagues
uniform float wave_amplitude : hint_range(0.0, 0.08) = 0.018;
uniform float wave_frequency : hint_range(1.0, 40.0) = 15.0;
uniform float wave_speed : hint_range(0.0, 8.0) = 1.5;

// Lumière
uniform float glow_intensity : hint_range(0.0, 3.0) = 1.2;
uniform float edge_glow_width : hint_range(0.001, 0.08) = 0.025;
uniform float liquid_gradient : hint_range(0.0, 1.0) = 0.35;

// Animation
uniform float shimmer_speed : hint_range(0.0, 5.0) = 1.2;


void fragment() {
    // Distance depuis le centre
    float distance_center = abs(UV.x - 0.5) * 2.0;

    // Vagues organiques combinées
    float wave1 = sin(
        UV.y * wave_frequency + TIME * wave_speed
    );

    float wave2 = sin(
        UV.y * wave_frequency * 0.55 - TIME * wave_speed * 0.7
    );

    float wave = (wave1 * 0.7 + wave2 * 0.3)
        * wave_amplitude;

    // Réduire les vagues lorsque la barre est presque vide
    float wave_strength = smoothstep(0.0, 0.08, progress);

    float edge = progress + wave * wave_strength;

    // Garder les extrémités propres
    edge = clamp(edge, 0.0, 1.0);

    if (progress >= 0.999) {
        edge = 1.0;
    }

    // Anti-aliasing du bord liquide
    float aa = max(fwidth(distance_center), 0.001);

    float fill = 1.0 - smoothstep(
        edge - aa,
        edge + aa,
        distance_center
    );

    // Dégradé vertical du liquide
    float vertical_gradient = smoothstep(0.0, 1.0, UV.y);

    vec3 liquid = mix(
        bright_color.rgb,
        liquid_color.rgb,
        vertical_gradient * liquid_gradient
    );

    // Reflet animé dans le liquide
    float shimmer = sin(
        UV.x * 12.0 - TIME * shimmer_speed
    ) * 0.5 + 0.5;

    liquid += bright_color.rgb * shimmer * 0.08;

    // Fond
    vec3 background = empty_color.rgb;

    float background_glow = 1.0 - smoothstep(
        0.0,
        0.5,
        abs(UV.y - 0.5)
    );

    background += glow_color.rgb * background_glow * 0.025;

    // Mélange fond / liquide
    vec3 color = mix(background, liquid, fill);

    // Liseré lumineux autour du liquide
    float edge_distance = abs(distance_center - edge);

    float edge_glow = 1.0 - smoothstep(
        0.0,
        edge_glow_width,
        edge_distance
    );

    // Halo doux
    float halo = exp(
        -edge_distance * 45.0
    );

    color += glow_color.rgb * edge_glow * fill * glow_intensity * 0.35;
    color += glow_color.rgb * halo * fill * glow_intensity * 0.15;

    // Lueur intérieure
    float inner_light = smoothstep(
        0.0,
        0.35,
        distance_center
    );

    color += bright_color.rgb * inner_light * fill * 0.04;

    COLOR = vec4(color, 1.0);
}
