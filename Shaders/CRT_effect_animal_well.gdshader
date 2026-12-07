
shader_type canvas_item;
render_mode unshaded;

// ==========================================
// SCREEN TEXTURE
// ==========================================

uniform sampler2D screen_texture :
    hint_screen_texture, filter_nearest;

// ==========================================
// PIXEL ART
// ==========================================

uniform float pixel_size : hint_range(1.0, 8.0) = 1.0;

// ==========================================
// COLOR GRADING
// ==========================================

uniform float darkness : hint_range(0.0, 1.0) = 0.10;
uniform float contrast : hint_range(0.5, 2.5) = 1.25;
uniform float saturation : hint_range(0.0, 2.0) = 0.85;

uniform vec3 shadow_tint : source_color =
    vec3(0.78, 0.86, 1.0);

uniform vec3 highlight_tint : source_color =
    vec3(0.88, 1.0, 0.96);

uniform float color_grading : hint_range(0.0, 1.0) = 0.25;

// ==========================================
// BLOOM
// ==========================================

uniform float glow_strength : hint_range(0.0, 3.0) = 0.8;
uniform float glow_threshold : hint_range(0.0, 1.0) = 0.65;
uniform float glow_radius : hint_range(1.0, 8.0) = 3.0;

// ==========================================
// VIGNETTE
// ==========================================

uniform float vignette_strength :
    hint_range(0.0, 1.0) = 0.28;

uniform float vignette_softness :
    hint_range(0.1, 3.0) = 1.4;

// ==========================================
// CRT
// ==========================================

uniform float scanline_strength :
    hint_range(0.0, 0.3) = 0.025;

uniform float scanline_density :
    hint_range(1.0, 5.0) = 2.0;

uniform float chromatic_aberration :
    hint_range(0.0, 3.0) = 0.25;

// ==========================================
// DITHERING
// ==========================================

uniform float dither_strength :
    hint_range(0.0, 0.1) = 0.012;

// ==========================================
// NOISE
// ==========================================

float hash(vec2 p) {
    return fract(
        sin(dot(p, vec2(127.1, 311.7)))
        * 43758.5453
    );
}

// ==========================================
// BLOOM SAMPLE
// ==========================================

vec3 bloom_sample(vec2 uv, vec2 offset) {

    vec3 sample_color = texture(
        screen_texture,
        uv + offset
    ).rgb;

    float luminance = dot(
        sample_color,
        vec3(0.299, 0.587, 0.114)
    );

    float brightness = max(
        luminance - glow_threshold,
        0.0
    );

    return sample_color * brightness;
}

// ==========================================
// FRAGMENT
// ==========================================

void fragment() {

    vec2 uv = SCREEN_UV;

    // --------------------------------------
    // PIXELISATION
    // --------------------------------------

    vec2 resolution = 1.0 / SCREEN_PIXEL_SIZE;

    vec2 pixel_uv = floor(
        uv * resolution / pixel_size
    ) * pixel_size / resolution;

    // --------------------------------------
    // CHROMATIC ABERRATION
    // --------------------------------------

    vec2 chromatic_offset =
        SCREEN_PIXEL_SIZE * chromatic_aberration;

    float red = texture(
        screen_texture,
        pixel_uv + chromatic_offset
    ).r;

    float green = texture(
        screen_texture,
        pixel_uv
    ).g;

    float blue = texture(
        screen_texture,
        pixel_uv - chromatic_offset
    ).b;

    vec3 color = vec3(red, green, blue);

    // --------------------------------------
    // CONTRAST
    // --------------------------------------

    color = (color - 0.5) * contrast + 0.5;

    // --------------------------------------
    // SATURATION
    // --------------------------------------

    float gray = dot(
        color,
        vec3(0.299, 0.587, 0.114)
    );

    color = mix(
        vec3(gray),
        color,
        saturation
    );

    // --------------------------------------
    // COLOR GRADING
    // --------------------------------------

    float luminance = dot(
        color,
        vec3(0.299, 0.587, 0.114)
    );

    vec3 graded = mix(
        shadow_tint,
        highlight_tint,
        smoothstep(0.05, 0.85, luminance)
    );

    color = mix(
        color,
        color * graded,
        color_grading
    );

    // --------------------------------------
    // DARKNESS
    // --------------------------------------

    color *= 1.0 - darkness;

    // --------------------------------------
    // BLOOM
    // --------------------------------------

    vec2 texel = SCREEN_PIXEL_SIZE * glow_radius;

    vec3 bloom = vec3(0.0);

    bloom += bloom_sample(pixel_uv, vec2(texel.x, 0.0));
    bloom += bloom_sample(pixel_uv, vec2(-texel.x, 0.0));
    bloom += bloom_sample(pixel_uv, vec2(0.0, texel.y));
    bloom += bloom_sample(pixel_uv, vec2(0.0, -texel.y));

    bloom += bloom_sample(pixel_uv, texel);
    bloom += bloom_sample(pixel_uv, -texel);
    bloom += bloom_sample(pixel_uv, vec2(texel.x, -texel.y));
    bloom += bloom_sample(pixel_uv, vec2(-texel.x, texel.y));

    bloom /= 8.0;

    color += bloom * glow_strength;

    // --------------------------------------
    // VIGNETTE
    // --------------------------------------

    vec2 centered = uv * 2.0 - 1.0;

    float vignette = dot(centered, centered);

    vignette = smoothstep(
        0.15,
        1.5,
        pow(vignette, vignette_softness)
    );

    color *= 1.0 - vignette * vignette_strength;

    // --------------------------------------
    // CRT SCANLINES
    // --------------------------------------

    float scanline = sin(
        uv.y / SCREEN_PIXEL_SIZE.y
        * 3.14159265
        * scanline_density
    );

    color *= 1.0 - scanline * scanline_strength;

    // --------------------------------------
    // DITHERING
    // --------------------------------------

    float dither = hash(floor(uv / SCREEN_PIXEL_SIZE));

    color += (dither - 0.5) * dither_strength;

    // --------------------------------------
    // FINAL
    // --------------------------------------

    COLOR = vec4(clamp(color, 0.0, 1.0), 1.0);
}
