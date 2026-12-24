shader_type canvas_item;

uniform float border_size : hint_range(0.0, 0.5) = 0.05;
uniform float curve_strength : hint_range(0.0, 0.3) = 0.12;
uniform float center_roundness : hint_range(0.01, 1.0) = 0.15;
uniform vec4 border_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float center_slope : hint_range(0.0, 1.0) = 0.3;

void fragment() {
	vec2 uv = UV;

	// Curva convexa: V com a ponta arredondada
	float y = uv.y * 2.0 - 1.0;
	float s = center_roundness;
	float a = abs(uv.y * 2.0 - 1.0);
	float curve = curve_strength * mix(a * a, a, center_slope);

	// Largura mínima + curvatura
	float border = border_size + curve;

	float left_mask = 1.0 - smoothstep(
		border,
		border + 0.005,
		uv.x
	);

	float right_mask = smoothstep(
		1.0 - border - 0.005,
		1.0 - border,
		uv.x
	);

	float mask = max(left_mask, right_mask);

	COLOR = vec4(border_color.rgb, border_color.a * mask);
}