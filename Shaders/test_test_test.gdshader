
shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;

// Curvatura das scanlines
uniform float curvature : hint_range(0.0, 0.3) = 0.10;
uniform float scanline_count : hint_range(50.0, 600.0) = 270.0;
uniform float scanline_strength : hint_range(0.0, 0.5) = 0.12;

// Escurecimento das bordas
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.35;
uniform float edge_darkening : hint_range(0.0, 1.0) = 0.15;

// Reflexo do vidro
uniform float reflection_strength : hint_range(0.0, 0.5) = 0.10;
uniform float reflection_size : hint_range(0.0, 1.0) = 0.35;

// Tonalidade do vidro
uniform vec3 glass_tint : source_color = vec3(0.92, 0.96, 1.0);


// Curvatura matemática
vec2 curve_uv(vec2 uv) {
    vec2 centered = uv * 2.0 - 1.0;

    float dist = dot(centered, centered);

    centered *= 1.0 + curvature * dist;

    return centered * 0.5 + 0.5;
}


void fragment() {
    vec2 uv = UV;

    // Imagem original do jogo
    vec3 screen = texture(screen_texture, SCREEN_UV).rgb;

    // Coordenadas curvadas para as scanlines
    vec2 curved_uv = curve_uv(uv);

    // --------------------------------
    // SCANLINES
    // --------------------------------

    float scan = 0.5 + 0.5 * cos(
        curved_uv.y * scanline_count * 6.283185
    );

    screen *= 1.0 - scan * scanline_strength;


    // --------------------------------
    // VINHETA
    // --------------------------------

    vec2 centered = uv * 2.0 - 1.0;

    float dist = length(centered);

    float vignette = smoothstep(
        0.45,
        1.15,
        dist
    );

    screen *= 1.0 - vignette * vignette_strength;


    // --------------------------------
    // ESCURECIMENTO DAS EXTREMIDADES
    // --------------------------------

    float edge_x = smoothstep(
        0.0,
        0.18,
        min(uv.x, 1.0 - uv.x)
    );

    float edge_y = smoothstep(
        0.0,
        0.18,
        min(uv.y, 1.0 - uv.y)
    );

    float edges = edge_x * edge_y;

    screen *= mix(
        1.0 - edge_darkening,
        1.0,
        edges
    );


    // --------------------------------
    // REFLEXO DO VIDRO
    // --------------------------------

    float reflection = smoothstep(
        reflection_size,
        0.0,
        uv.y
    );

    // Reflexo diagonal
    float diagonal = smoothstep(
        0.65,
        0.0,
        abs(uv.x - uv.y * 0.35 - 0.15)
    );

    reflection *= diagonal;

    screen += vec3(1.0) * reflection * reflection_strength;


    // --------------------------------
    // TONALIDADE DO VIDRO
    // --------------------------------

    screen *= glass_tint;

    COLOR = vec4(screen, 1.0);
}
