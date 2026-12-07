
shader_type canvas_item;

uniform float fill_amount : hint_range(0.0, 1.0) = 1.0;
uniform float animation_speed : hint_range(0.0, 5.0) = 1.5;
uniform float energy_intensity : hint_range(0.0, 4.0) = 2.0;
uniform float electric_intensity : hint_range(0.0, 4.0) = 2.0;
uniform float edge_glow : hint_range(0.0, 5.0) = 2.5;

uniform vec4 deep_red : source_color = vec4(0.20, 0.002, 0.012, 1.0);
uniform vec4 plasma_red : source_color = vec4(1.0, 0.015, 0.025, 1.0);
uniform vec4 plasma_orange : source_color = vec4(1.0, 0.20, 0.025, 1.0);
uniform vec4 hot_white : source_color = vec4(1.0, 0.85, 0.65, 1.0);
uniform vec4 empty_color : source_color = vec4(0.012, 0.008, 0.018, 1.0);

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);

    f = f * f * (3.0 - 2.0 * f);

    float a = hash21(i);
    float b = hash21(i + vec2(1.0, 0.0));
    float c = hash21(i + vec2(0.0, 1.0));
    float d = hash21(i + vec2(1.0, 1.0));

    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
    float result = 0.0;
    float amplitude = 0.5;

    for (int i = 0; i < 5; i++) {
        result += noise(p) * amplitude;
        p *= 2.0;
        amplitude *= 0.5;
    }

    return result;
}

void fragment() {
    vec2 uv = UV;
    float t = TIME * animation_speed;

    float fill = clamp(fill_amount, 0.0, 1.0);

    // Plasma organique
    vec2 plasma_uv = uv * vec2(7.0, 3.0);

    float n1 = fbm(plasma_uv + vec2(t * 0.8, -t * 0.3));
    float n2 = fbm(plasma_uv * 1.8 - vec2(t * 0.5, t * 0.7));

    float plasma = n1 * 0.65 + n2 * 0.35;

    // Cœur incandescent
    float core = smoothstep(0.35, 0.85, plasma);
    float white_core = smoothstep(0.72, 0.96, plasma);

    vec3 energy = mix(deep_red.rgb, plasma_red.rgb, core);
    energy = mix(energy, plasma_orange.rgb, smoothstep(0.55, 0.9, plasma));
    energy = mix(energy, hot_white.rgb, white_core * 0.8);

    // Éclairs électriques
    float lightning_noise = fbm(vec2(uv.x * 32.0 - t * 2.0, uv.y * 5.0));
    float lightning_line = abs(uv.y - (0.5 + (lightning_noise - 0.5) * 0.7));
    float lightning = 1.0 - smoothstep(0.0, 0.045, lightning_line);

    float electric = pow(max(lightning, 0.0), 5.0);
    energy += hot_white.rgb * electric * electric_intensity;

    // Particules énergétiques
    vec2 cell = floor(uv * vec2(45.0, 12.0));
    float particles = hash21(cell);
    float sparkle = step(0.985, particles);
    sparkle *= sin(t * 8.0 + particles * 30.0) * 0.5 + 0.5;

    energy += hot_white.rgb * sparkle * 1.5;

    // Pulsation
    float pulse = 0.92 + sin(t * 3.0) * 0.08;
    energy *= pulse * energy_intensity * 0.65;

    // Bordure électrique du remplissage
    float edge = 1.0 - smoothstep(0.0, 0.025, abs(uv.x - fill));
    energy += hot_white.rgb * edge * edge_glow;

    // Zone remplie et zone vide
    float filled = 1.0 - smoothstep(fill - 0.002, fill + 0.002, uv.x);

    vec3 final_color = mix(empty_color.rgb, energy, filled);

    // Lueur intérieure
    final_color += plasma_red.rgb * filled * 0.08;

    COLOR = vec4(final_color, COLOR.a);
}
