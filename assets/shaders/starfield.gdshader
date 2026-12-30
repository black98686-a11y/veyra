shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
// Star field quads on a large dome. star_opacity is driven by DayNightCycle.

uniform float star_opacity = 0.0;
uniform vec3 star_color : source_color = vec3(0.82, 0.9, 1.0);

void fragment() {
	vec2 uv = UV - vec2(0.5);
	float d = length(uv) * 2.0;
	float core = pow(smoothstep(1.0, 0.0, d), 3.0);
	ALBEDO = star_color * COLOR.rgb * 1.3;
	ALPHA = clamp(core * core * star_opacity * COLOR.a, 0.0, 1.0);
}
