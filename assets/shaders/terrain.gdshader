shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;
// Veyra terrain: blends four Poly Haven CC0 PBR sets (grass, dirt, sand, rock).
// Vertex colour = weights: R dirt, G sand, B rock, rest grass.

uniform sampler2D grass_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_rough : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D dirt_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirt_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirt_rough : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D sand_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_rough : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D rock_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_rough : hint_default_white, filter_linear_mipmap, repeat_enable;

uniform float grass_tile = 0.21;
uniform float dirt_tile = 0.26;
uniform float sand_tile = 0.2;
uniform float rock_tile = 0.12;
uniform vec3 grass_tint : source_color = vec3(0.6, 0.86, 0.46);
uniform vec3 dirt_tint : source_color = vec3(0.9, 0.78, 0.63);
uniform vec3 sand_tint : source_color = vec3(0.98, 0.9, 0.76);
uniform vec3 rock_tint : source_color = vec3(0.7, 0.76, 0.85);
uniform float normal_strength = 1.0;

varying vec3 world_pos;
varying vec4 weights;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	weights = COLOR;
}

void fragment() {
	vec3 w = clamp(weights.rgb, vec3(0.0), vec3(1.0));
	float w_grass = max(0.0, 1.0 - (w.r + w.g + w.b));

	vec2 p = world_pos.xz;
	vec3 g = texture(grass_albedo, p * grass_tile).rgb * grass_tint;
	vec3 d = texture(dirt_albedo, p * dirt_tile).rgb * dirt_tint;
	vec3 s = texture(sand_albedo, p * sand_tile).rgb * sand_tint;
	vec3 r = texture(rock_albedo, p * rock_tile).rgb * rock_tint;

	// Large-scale variation so the tiling never reads as a grid.
	float macro = texture(grass_albedo, world_pos.xz * 0.0045).g;
	float macro2 = texture(dirt_albedo, world_pos.xz * 0.0031 + vec2(0.37, 0.11)).r;

	ALBEDO = g * w_grass + d * w.r + s * w.g + r * w.b;
	ALBEDO *= mix(0.74, 1.04, macro);
	ALBEDO *= mix(0.86, 1.04, macro2);

	vec3 gn = texture(grass_normal, p * grass_tile).rgb;
	vec3 dn = texture(dirt_normal, p * dirt_tile).rgb;
	vec3 sn = texture(sand_normal, p * sand_tile).rgb;
	vec3 rn = texture(rock_normal, p * rock_tile).rgb;
	NORMAL_MAP = normalize(gn * w_grass + dn * w.r + sn * w.g + rn * w.b);
	NORMAL_MAP_DEPTH = normal_strength;

	float rough = texture(grass_rough, p * grass_tile).r * w_grass
		+ texture(dirt_rough, p * dirt_tile).r * w.r
		+ texture(sand_rough, p * sand_tile).r * w.g
		+ texture(rock_rough, p * rock_tile).r * w.b;
	ROUGHNESS = clamp(rough, 0.35, 1.0);
	SPECULAR = 0.3;
}
