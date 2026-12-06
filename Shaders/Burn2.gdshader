
shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D dissolve_texture : repeat_enable;

uniform float dissolve_value : hint_range(0.0, 1.0) = 1.0;
uniform float burn_size : hint_range(0.0, 0.2) = 0.06;
uniform vec4 burn_color : source_color = vec4(0.2, 0.9, 1.0, 1.0);

void fragment() {
    // Récupération de toute la carte fusionnée
    vec4 card = textureLod(screen_texture, SCREEN_UV, 0.0);

    if (card.a <= 0.001) {
        discard;
    }

    // Décompression de la couleur prémultipliée
    card.rgb /= card.a;

    // Bruit de dissolution
    float noise = texture(
        dissolve_texture,
        SCREEN_UV * 8.0
    ).r;

    float burn = burn_size
        * step(0.001, dissolve_value)
        * step(dissolve_value, 0.999);

    float threshold = smoothstep(
        noise - burn,
        noise,
        dissolve_value
    );

    float edge = smoothstep(
        noise,
        noise + burn,
        dissolve_value
    );

    // Bordure lumineuse
    vec3 final_color = mix(
        burn_color.rgb,
        card.rgb,
        edge
    );

    COLOR = vec4(
        final_color,
        card.a * threshold
    ) * COLOR;
}
