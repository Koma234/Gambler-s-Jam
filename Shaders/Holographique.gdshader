
shader_type canvas_item;

uniform vec4 rarity_color : source_color = vec4(0.2, 0.8, 1.0, 1.0);
uniform vec2 mouse_pos = vec2(0.5, 0.5);
uniform float hover_amount = 0.0;

float rounded_box(vec2 p, vec2 size, float radius) {
    vec2 q = abs(p) - size + radius;
    return length(max(q, vec2(0.0))) +
        min(max(q.x, q.y), 0.0) - radius;
}

void fragment() {
    vec2 uv = UV;

    // Fond sombre
    vec3 base = vec3(0.025, 0.035, 0.065);

    // Dégradé de profondeur
    float depth = smoothstep(0.0, 1.0, uv.y);
    base += rarity_color.rgb * (0.10 + depth * 0.12);

    // Motif énergétique
    float pattern = sin((uv.x + uv.y) * 32.0 + TIME * 1.5);
    base += rarity_color.rgb * pattern * 0.025;

    // Reflet diagonal animé
    float diagonal = uv.x * 0.8 + uv.y * 0.45;
    float shine_position = fract(TIME * 0.16 - 0.2);
    float shine = exp(-pow((diagonal - shine_position) * 18.0, 2.0));
    base += vec3(0.65, 0.85, 1.0) * shine * 0.30;

    // Hologramme arc-en-ciel
    float rainbow = uv.x * 5.0 + uv.y * 3.0
        + TIME * 0.7;
    vec3 holo = 0.5 + 0.5 * cos(
        rainbow + vec3(0.0, 2.1, 4.2)
    );

    float distance_to_mouse = distance(uv, mouse_pos);
    float holo_strength = exp(-distance_to_mouse * 3.5);
    base += holo * rarity_color.rgb * holo_strength
        * hover_amount * 0.28;

    // Contour lumineux
    float edge = min(
        min(uv.x, 1.0 - uv.x),
        min(uv.y, 1.0 - uv.y)
    );

    float border = 1.0 - smoothstep(0.0, 0.012, edge);
    base += rarity_color.rgb * border * 1.8;

    // Halo intérieur
    float inner_glow = exp(-edge * 12.0);
    base += rarity_color.rgb * inner_glow * 0.12;

    COLOR = vec4(base, 0.97);
}
