shader_type canvas_item;

uniform vec4 water_color : source_color = vec4(0.1, 0.4, 0.6, 1.0);
uniform float tint : hint_range(0.0, 1.0) = 0.5;
uniform float opacity : hint_range(0.0, 1.0) = 0.8;
uniform float wave_strength : hint_range(0.0, 0.1) = 0.03;
uniform float wave_speed = 3.0;

varying vec2 world_pos;
varying vec4 modulate_color;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	modulate_color = COLOR;
}

void fragment() {
	vec2 uv = UV;
	uv.x += sin(TIME * wave_speed + uv.y * 10.0 + world_pos.x * 0.05) * wave_strength;
	uv.y += cos(TIME * wave_speed + uv.x * 10.0 + world_pos.y * 0.05) * wave_strength * 0.5;

	vec4 tex = texture(TEXTURE, uv) * modulate_color;
	tex.rgb = mix(tex.rgb, water_color.rgb, tint);
	tex.a *= opacity;
	COLOR = tex;
}