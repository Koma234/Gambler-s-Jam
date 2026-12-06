
shader_type canvas_item;

uniform sampler2D noise_texture : repeat_enable;
uniform float hover_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec2 mouse_pos = vec2(0.5, 0.5);

uniform float shine_strength : hint_range(0.0, 2.0) = 0.8;
uniform float rainbow_strength : hint_range(0.0, 2.0) = 0.7;
uniform float distortion : hint_range(0.0, 0.2) = 0.035;

void fragment() {
    vec4 base = texture(TEXTURE, UV);

    float noise = texture(
        noise_texture,
        UV * 3.0 + vec2(TIME * 0.04, TIME * 0.02)
    ).r;

    vec2 centered_uv = UV - mouse_pos;

    float angle = atan(centered_uv.y, centered_uv.x);

    float distance_to_mouse = length(centered_uv);

    float shine = sin(
        (UV.x + UV.y + noise * distortion) * 22.0
        + angle * 2.0
        + TIME * 1.5
    );

    shine = smoothstep(0.25, 0.95, shine);

    vec3 rainbow = vec3(
        0.5 + 0.5 * sin(angle + TIME),
        0.5 + 0.5 * sin(angle + TIME + 2.094),
        0.5 + 0.5 * sin(angle + TIME + 4.188)
    );

    float radial = 1.0 - smoothstep(
        0.0,
        0.85,
        distance_to_mouse
    );

    float effect = hover_amount;

    vec3 final_color = base.rgb;

    final_color += rainbow * rainbow_strength
        * (0.25 + shine * 0.35)
        * effect;

    final_color += vec3(1.0) * shine
        * radial * shine_strength * effect;

    COLOR = vec4(final_color, base.a);
}
