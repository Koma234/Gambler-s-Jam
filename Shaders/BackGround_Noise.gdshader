
shader_type canvas_item;
render_mode unshaded;

// ==========================================
// TEXTURE NOISE PERSONNALISABLE
// ==========================================

uniform sampler2D noise_texture : repeat_enable, filter_linear;

// Contrôle du noise
uniform float noise_scale : hint_range(0.1, 10.0) = 2.0;
uniform float noise_contrast : hint_range(0.1, 5.0) = 1.5;
uniform float noise_offset : hint_range(-1.0, 1.0) = 0.0;

// Animation
uniform float animation_speed : hint_range(0.0, 2.0) = 0.08;
uniform vec2 movement_direction = vec2(0.1, 0.05);

// ==========================================
// PALETTE ANIMAL WELL
// ==========================================

uniform vec4 color_1 : source_color = vec4(0.003, 0.006, 0.012, 1.0);
uniform vec4 color_2 : source_color = vec4(0.008, 0.025, 0.045, 1.0);
uniform vec4 color_3 : source_color = vec4(0.015, 0.075, 0.105, 1.0);
uniform vec4 color_4 : source_color = vec4(0.035, 0.19, 0.21, 1.0);
uniform vec4 color_5 : source_color = vec4(0.12, 0.34, 0.32, 1.0);

// Répartition des couleurs
uniform float threshold_1 : hint_range(0.0, 1.0) = 0.20;
uniform float threshold_2 : hint_range(0.0, 1.0) = 0.40;
uniform float threshold_3 : hint_range(0.0, 1.0) = 0.60;
uniform float threshold_4 : hint_range(0.0, 1.0) = 0.80;

uniform float color_smoothness : hint_range(0.001, 0.3) = 0.12;

// Intensité générale
uniform float brightness : hint_range(0.0, 3.0) = 1.0;

// ==========================================
// FRAGMENT
// ==========================================

void fragment() {

    // Coordonnées du noise
    vec2 uv = UV * noise_scale;

    // Mouvement continu
    uv += movement_direction * TIME * animation_speed;

    // Lecture du noise
    float noise_value = texture(noise_texture, uv).r;

    // Contraste
    noise_value = clamp(
        (noise_value - 0.5) * noise_contrast
        + 0.5 + noise_offset,
        0.0,
        1.0
    );

    // Mélange progressif de la palette
    vec3 col = mix(
        color_1.rgb,
        color_2.rgb,
        smoothstep(
            threshold_1 - color_smoothness,
            threshold_1 + color_smoothness,
            noise_value
        )
    );

    col = mix(
        col,
        color_3.rgb,
        smoothstep(
            threshold_2 - color_smoothness,
            threshold_2 + color_smoothness,
            noise_value
        )
    );

    col = mix(
        col,
        color_4.rgb,
        smoothstep(
            threshold_3 - color_smoothness,
            threshold_3 + color_smoothness,
            noise_value
        )
    );

    col = mix(
        col,
        color_5.rgb,
        smoothstep(
            threshold_4 - color_smoothness,
            threshold_4 + color_smoothness,
            noise_value
        )
    );

    COLOR = vec4(col * brightness, 1.0);
}
