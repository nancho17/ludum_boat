shader_type spatial;
// "Source-style surface": the Portal 2 material language translated to Godot.
// Technique source: docs/PORTAL2_CHEATSHEET.md (DiffuseTerm half-Lambert, fresnel
// by ranges, detail variation). Style: STYLEGUIDE.md (7 colours, no albedo
// textures, procedural only). Reads dynamic light; no baked lightmaps required.
render_mode diffuse_lambert_wrap, specular_schlick_ggx;

group_uniforms Surface;
uniform vec3 panel_color : source_color = vec3(0.9137, 0.9020, 0.8745); // #E9E6DF
uniform vec3 panel_color_two : source_color = vec3(0.8824, 0.8667, 0.8314); // #E1DDD4
uniform float detail_scale : hint_range(0.5, 64.0, 0.1) = 4.0; // Source $detailscale default
uniform float detail_strength : hint_range(0.0, 0.2, 0.005) = 0.06;
uniform float roughness_min : hint_range(0.0, 1.0, 0.01) = 0.55;
uniform float roughness_max : hint_range(0.0, 1.0, 0.01) = 0.75;
uniform float metallic_value : hint_range(0.0, 1.0, 0.01) = 0.0;

group_uniforms Fresnel;
// Piecewise fresnel ranges (Source $phongfresnelranges [0 0.5 1] remapped to 0..1).
uniform float fresnel_low : hint_range(0.0, 1.0, 0.01) = 0.0;
uniform float fresnel_mid : hint_range(0.0, 1.0, 0.01) = 0.35;
uniform float fresnel_high : hint_range(0.0, 1.0, 0.01) = 0.75;
uniform float fresnel_power : hint_range(1.0, 8.0, 0.1) = 2.0; // Source Fresnel() = ^2
uniform float edge_roughness_tighten : hint_range(0.0, 1.0, 0.01) = 0.35;

group_uniforms Rim;
uniform float rim_strength : hint_range(0.0, 1.0, 0.01) = 0.15;
uniform float rim_tint : hint_range(0.0, 1.0, 0.01) = 0.3; // RIM_TINT: how much the rim takes the albedo colour


float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

// Source Fresnel with low/mid/high ranges: f in 0..0.5 lerps low->mid,
// f in 0.5..1 lerps mid->high (common_vertexlitgeneric_dx9.h).
float fresnel_ranges(float f) {
	if (f > 0.5) {
		return mix(fresnel_mid, fresnel_high, 2.0 * f - 1.0);
	}
	return mix(fresnel_low, fresnel_mid, 2.0 * f);
}


void fragment() {
	// $detail-style breakup: two octaves of value noise, albedo + roughness.
	vec2 np = UV * detail_scale;
	float n = vnoise(np) * 0.65 + vnoise(np * 2.7 + 13.1) * 0.35;

	ALBEDO = mix(panel_color, panel_color_two, n);
	ALBEDO *= 1.0 + (n - 0.5) * detail_strength;

	// Fresnel: edges answer to dynamic light (Source remaps fresnel by ranges).
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), fresnel_power);
	fres = fresnel_ranges(fres);

	ROUGHNESS = mix(roughness_min, roughness_max, n);
	ROUGHNESS = mix(ROUGHNESS, ROUGHNESS * (1.0 - edge_roughness_tighten), fres);
	METALLIC = metallic_value;

	// Rim: ambient-facing edge light, folded into the lighting (Source rim style).
	RIM = fres * rim_strength;
	RIM_TINT = rim_tint;
}
