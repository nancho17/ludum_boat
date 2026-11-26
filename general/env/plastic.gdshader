shader_type spatial;
// Plastic sheet — translucent, wind-driven, ambience only (no collision).
// Style: STYLEGUIDE.md (7 colours, no albedo textures, procedural only).
// Technique notes: Fresnel alpha + backlight = the "plastic" read (Portal 2 style);
// vertex wind after the CC0 "3D simple animated flag" + gust noise.
render_mode cull_disabled;

group_uniforms Surface;
uniform vec3 plastic_color : source_color = vec3(0.9137, 0.9020, 0.8745); // #E9E6DF
uniform float albedo_variation : hint_range(0.0, 0.2, 0.005) = 0.06;
uniform float base_alpha : hint_range(0.0, 1.0, 0.01) = 0.42;
uniform float fresnel_power : hint_range(0.5, 8.0, 0.1) = 2.5;
uniform float fresnel_alpha : hint_range(0.0, 1.0, 0.01) = 0.92;
uniform float roughness_min : hint_range(0.0, 1.0, 0.01) = 0.28;
uniform float roughness_max : hint_range(0.0, 1.0, 0.01) = 0.60;
uniform float noise_scale : hint_range(0.5, 16.0, 0.1) = 3.0;
uniform float noise_flow : hint_range(0.0, 0.5, 0.005) = 0.02;
uniform float backlight_strength : hint_range(0.0, 1.0, 0.01) = 0.35;
uniform vec3 backlight_tint : source_color = vec3(0.9490, 0.9412, 0.9216); // #F2F0EB

group_uniforms Wind;
uniform float wind_strength : hint_range(0.0, 1.0, 0.005) = 0.25;
uniform float wind_speed : hint_range(0.0, 4.0, 0.05) = 1.0;
uniform float wind_frequency : hint_range(0.0, 12.0, 0.1) = 2.4;
uniform float flutter : hint_range(0.0, 1.0, 0.01) = 0.35;
uniform float pin_power : hint_range(0.5, 4.0, 0.05) = 1.6;
// Vertex colour R = how free the vertex is (1 = free, 0 = pinned at the pole).
uniform bool use_vertex_pin = false;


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


void vertex() {
	float t = TIME * wind_speed;

	// v = 1 is the hanging edge -> mask 0 there, 1 at the free bottom.
	float mask = pow(clamp(1.0 - UV.y, 0.0, 1.0), pin_power);
	if (use_vertex_pin) {
		mask *= COLOR.r;
	}
	float amp = wind_strength * mask;

	float wave_a = sin(UV.x * wind_frequency + t * 2.0);
	float wave_b = sin(UV.x * wind_frequency * 0.45 - t * 1.3 + UV.y * 2.0);
	float gust = wave_b * 0.5 + 0.5;

	// In-plane sway along the sheet.
	VERTEX.x += (wave_a * 0.35 + wave_b * 0.65) * amp;
	// Billow out of plane (flat sheets: model normal is +Y).
	VERTEX.y += (sin(UV.y * wind_frequency * 1.1 - t * 1.7) * 0.5 + gust * 0.5) * amp;
	// Slight vertical lift.
	VERTEX.z += sin(UV.x * 2.1 + t * 1.9) * 0.15 * amp;
	// High-frequency micro ripple so edges do not read as gel.
	VERTEX.y += sin(UV.y * 16.0 + UV.x * 9.0 + t * 5.0) * flutter * 0.02 * amp;
}


void fragment() {
	// Procedural wrinkle / wear: roughness and a subtle albedo break-up.
	vec2 np = UV * noise_scale + vec2(TIME * noise_flow, TIME * noise_flow * 0.35);
	float n = vnoise(np) * 0.65 + vnoise(np * 2.7 + 13.1) * 0.35;

	ROUGHNESS = mix(roughness_min, roughness_max, n);
	ALBEDO = plastic_color * (1.0 + (n - 0.5) * albedo_variation);

	// Fresnel: nearly clear head-on, more opaque / reflective at grazing angles.
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), fresnel_power);
	ALPHA = mix(base_alpha, fresnel_alpha, fres);

	// Cheap translucency: the sheet lights up when the sun is behind it.
	BACKLIGHT = backlight_tint * backlight_strength * (0.6 + 0.4 * n);
}
