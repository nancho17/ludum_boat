// DepthIce v2 — parallax/refraction ice for plane meshes (fake depth, no geometry).
// Ported to Godot 4 (.gdshader). Original Godot 3 shader: Godot_Parallax_Ice_3D
// (CC0, see README.md / LICENSE in this folder) plus the branchless overlay blend
// from u/lexpartizan.
//
// Godot 3 -> 4 changes applied:
//   .shader -> .gdshader (Godot 4 does not import .shader at all)
//   hint_albedo / hint_color -> source_color
//   NORMALMAP / NORMALMAP_DEPTH -> NORMAL_MAP / NORMAL_MAP_DEPTH
//   world-space camera/fragment position now come from INV_VIEW_MATRIX in
//   fragment() instead of CAMERA_MATRIX voodoo in vertex() (per-pixel, no varyings).
shader_type spatial;

// Free CC0 ice textures:
//   https://ambientcg.com/view?id=Ice003 -> albedo = over_texture, normal = surface_normalmap
//   https://ambientcg.com/view?id=Ice002 -> displacement map = under_texture
uniform sampler2D over_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D under_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D surface_normalmap : hint_normal, filter_linear_mipmap, repeat_enable;

uniform vec4 top_color : source_color = vec4(0.6764, 0.980092, 1.0, 1.0);
uniform float depth = 0.1;
uniform float normal_depth = 1.0;
uniform float roughness : hint_range(0.0, 1.0) = 0.0;
uniform float metallic : hint_range(0.0, 1.0) = 0.7;
uniform float refractive_index = 0.1;


// ========= ↓↓↓ From u/lexpartizan the GOAT ↓↓↓ ==============
float blendOverlay_f(float base, float blend) {
	float branchless = step(base, 0.5);
	return (2.0 * base * blend) * branchless + (1.0 - 2.0 * (1.0 - base) * (1.0 - blend)) * (1.0 - branchless);
}

vec3 blendOverlay(vec3 base, vec3 blend) {
	return vec3(
		blendOverlay_f(base.r, blend.r),
		blendOverlay_f(base.g, blend.g),
		blendOverlay_f(base.b, blend.b)
	);
}
// ========= ↑↑↑ From u/lexpartizan the GOAT ↑↑↑ ==============


void fragment() {
	// Camera and fragment position in world space. INV_VIEW_MATRIX is the
	// Godot 4 way to go from view space (VERTEX in fragment) back to world space.
	vec3 ro = (INV_VIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec3 p = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;

	vec3 normal = texture(surface_normalmap, UV).xyz * 2.0 - 1.0;
	NORMAL_MAP = texture(surface_normalmap, UV).xyz;
	NORMAL_MAP_DEPTH = normal_depth;

	// Fake refraction: tilt the view ray by the surface normal, then scale it
	// into UV units. This is what sells the "depth under the surface".
	vec3 rd = normalize(p - ro - normal * refractive_index) * depth;

	vec3 over_color = texture(over_texture, UV).rgb;
	vec3 color = blendOverlay(over_color, top_color.rgb);
	vec2 offset = rd.xz;
	vec3 under_color = texture(under_texture, UV + offset + normal.xy).rgb;
	ALBEDO = blendOverlay(color, under_color);
	ROUGHNESS = roughness;
	METALLIC = metallic;
}
