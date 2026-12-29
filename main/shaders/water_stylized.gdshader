shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, specular_schlick_ggx;

uniform vec4 shallow_color : source_color = vec4(0.20, 0.72, 0.78, 1.0);
uniform vec4 deep_color : source_color = vec4(0.06, 0.34, 0.56, 1.0);
uniform vec4 foam_color : source_color = vec4(0.93, 0.98, 1.0, 1.0);
uniform float wave_height : hint_range(0.0, 0.4) = 0.06;
uniform float wave_speed : hint_range(0.0, 3.0) = 0.6;
uniform float flow_speed : hint_range(0.0, 1.0) = 0.08;
uniform float alpha : hint_range(0.0, 1.0) = 0.96;

void vertex() {
	float t = TIME * wave_speed;
	float w1 = sin(VERTEX.x * 0.35 + t) * cos(VERTEX.z * 0.5 + t * 0.7);
	float w2 = sin((VERTEX.x * 0.6 - VERTEX.z) * 0.7 + t * 1.2);
	VERTEX.y += (w1 * 0.65 + w2 * 0.35) * wave_height;
}

void fragment() {
	vec2 flow_uv = UV + vec2(-TIME * flow_speed, 0.0);
	float ripple_a = sin(flow_uv.x * 20.0 + TIME * 0.9) * cos(flow_uv.y * 9.0 - TIME * 1.1);
	float ripple_b = sin(flow_uv.x * 11.0 - TIME * 0.6 + flow_uv.y * 14.0);
	float ripple = ripple_a * 0.6 + ripple_b * 0.4;

	float center_t = 1.0 - abs(UV.y * 2.0 - 1.0);
	float mix_val = clamp(0.35 + center_t * 0.45 + ripple * 0.2, 0.0, 1.0);
	vec3 col = mix(deep_color.rgb, shallow_color.rgb, mix_val);

	float shore = smoothstep(0.72, 0.98, UV2.x + ripple * 0.08);
	float foam_break = smoothstep(0.55, 0.95, sin(flow_uv.x * 55.0 + TIME * 2.0) * 0.5 + 0.5);
	float foam = shore * (0.35 + 0.65 * foam_break);
	col = mix(col, foam_color.rgb, foam * 0.5);

	ALBEDO = col;
	ALPHA = alpha;
	ROUGHNESS = 0.16;
	METALLIC = 0.02;
}
