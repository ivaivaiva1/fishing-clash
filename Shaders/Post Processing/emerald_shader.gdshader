shader_type canvas_item;

uniform bool grayscale_enabled = true;

void fragment() {
    vec4 c = COLOR;
    if (grayscale_enabled) {
        c.rgb = c.ggg;
    }
    COLOR = c;
}