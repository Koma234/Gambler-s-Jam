
shader_type canvas_item;

uniform sampler2D dissolve_texture : source_color;
uniform float dissolve_value : hint_range(0.0, 1.0) = 1.0;
uniform float burn_size : hint_range(0.0, 1.0) = 0.08;
uniform vec4 burn_color : source_color = vec4(0.2, 0.9, 1.0, 1.0);

void fragment() {
    vec4 main_texture = texture(TEXTURE, UV);
    vec4 noise_texture = texture(dissolve_texture, UV);

    float burn = burn_size
        * step(0.001, dissolve_value)
        * step(dissolve_value, 0.999);

    float threshold = smoothstep(
        noise_texture.r - burn,
        noise_texture.r,
        dissolve_value
    );

    float border = smoothstep(
        noise_texture.r,
        noise_texture.r + burn,
        dissolve_value
    );

    vec3 final_color = mix(
        burn_color.rgb,
        main_texture.rgb,
        border
    );

    COLOR = vec4(
        final_color,
        main_texture.a * threshold
    );
}
