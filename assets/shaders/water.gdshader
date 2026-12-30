shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;
// The Sunken Sea: a calm, stylised ocean that catches the sun and the beacon light.

uniform vec3 shallow_color : source_color = vec3(0.09, 0.42, 0.5);
uniform vec3 deep_color : source_color = vec3(0.02, 0.11, 0.2);
uniform float wave_scale = 0.3;
uniform float wave_speed = 0.55;
uniform float night_glow = 0.0;

varying vec3 world_pos;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float bob = sin(wp.x * 0.18 + TIME * 0.9) * 0.05 + cos(wp.z * 0.22 + TIME * 0.7) * 0.05;
	VERTEX.y += bob;
	world_pos = wp;
}

void fragment() {
	vec2 p = world_pos.xz;
	float t = TIME * wave_speed;
	float w1 = sin(p.x * wave_scale + t * 1.3) * cos(p.y * wave_scale * 0.8 - t * 0.9);
	float w2 = sin((p.x + p.y) * wave_scale * 2.3 + t * 2.1);
	float wave = w1 * 0.6 + w2 * 0.28;

	vec3 n = normalize(vec3(
		cos(p.x * wave_scale + t * 1.3) * 0.22 + w2 * 0.06,
		1.0,
		cos(p.y * wave_scale * 0.8 - t * 0.9) * 0.22 + w2 * 0.04));
	NORMAL = normalize((VIEW_MATRIX * (MODEL_MATRIX * vec4(n, 0.0))).xyz);

	float crest = smoothstep(0.25, 0.85, wave);
	ALBEDO = mix(deep_color, shallow_color, crest * 0.7 + 0.15);
	ROUGHNESS = 0.07;
	METALLIC = 0.25;
	SPECULAR = 0.65;
	EMISSION = shallow_color * (0.04 + night_glow * 0.18) * (0.5 + crest);
}
