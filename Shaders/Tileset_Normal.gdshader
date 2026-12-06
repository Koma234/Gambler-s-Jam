
shader_type canvas_item;

render_mode blend_mix;

uniform sampler2D normal_map : hint_normal, filter_nearest, repeat_disable;

uniform float normal_strength : hint_range(0.0, 3.0) = 1.0;

void fragment() {
    // Texture originale du tileset
    vec4 albedo = texture(TEXTURE, UV);

    // Normal map
    vec3 normal = texture(normal_map, UV).rgb;

    // Ajustement de l'intensité
    normal.xy = (normal.xy * 2.0 - 1.0) * normal_strength;
    normal.z = sqrt(max(0.0, 1.0 - dot(normal.xy, normal.xy)));

    NORMAL_MAP = vec3(
        normal.xy * 0.5 + 0.5,
        normal.z * 0.5 + 0.5
    );

    NORMAL_MAP_DEPTH = 1.0;

    COLOR = albedo * COLOR;
}
