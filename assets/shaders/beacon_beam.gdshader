shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
// Sky beam that rises from a kindled beacon.

uniform vec4 beam_color : source_color = vec4(1.0, 0.72, 0.36, 1.0);
uniform float intensity = 1.0;
uniform float flicker_speed = 2.4;

varying float height_norm;
varying float side_angle;

void vertex() {
	height_norm = clamp(VERTEX.y / 120.0 + 0.5, 0.0, 1.0);
	// Slight flare near the top.
	float flare = 1.0 + height_norm * 1.1;
	VERTEX.x *= flare;
	VERTEX.z *= flare;
	side_angle = atan(VERTEX.z, VERTEX.x);
}

void fragment() {
	float fade = pow(1.0 - height_norm, 2.2);
	float core = 0.55 + 0.45 * pow(abs(sin(side_angle * 2.0 + TIME * 0.6)), 3.0);
	float flicker = 0.86 + 0.14 * sin(TIME * flicker_speed + height_norm * 14.0);
	ALBEDO = beam_color.rgb * (1.15 + 0.35 * core);
	ALPHA = clamp(fade * core * flicker * 0.46 * intensity, 0.0, 1.0);
}
