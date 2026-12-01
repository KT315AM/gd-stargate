shader_type spatial;
// Toon (cel) shading. Lighting is computed in light(), so every light (directional,
// omni, spot) is banded, and shadow maps are banded too (ATTENUATION is included).
//
// Ambient light and reflections from the environment are disabled on purpose: the look of
// shaded areas is controlled by `shade_color` / `shade_amount` and does not depend on the
// WorldEnvironment sky. Remove `ambient_light_disabled` if you want the sky to tint shadows.
render_mode ambient_light_disabled;

group_uniforms albedo;
uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform vec2 uv_scale = vec2(1.0, 1.0);
uniform bool use_vertex_color = false;

group_uniforms shading;
// Number of tonal levels, including the darkest one (2 = classic two-tone).
uniform int bands : hint_range(2, 8) = 3;
// Softness of the transition between bands (0 = hard edge).
uniform float band_smoothness : hint_range(0.0, 0.5, 0.005) = 0.04;
// Moves the light/shadow terminator towards the shadow side (0 = pure Lambert).
uniform float light_wrap : hint_range(0.0, 1.0, 0.01) = 0.0;
// Color and strength of the base tone that every surface receives (the "shadow" color).
uniform vec4 shade_color : source_color = vec4(0.42, 0.45, 0.62, 1.0);
uniform float shade_amount : hint_range(0.0, 1.0, 0.01) = 0.35;

group_uniforms specular;
uniform vec4 specular_color : source_color = vec4(1.0);
uniform float specular_strength : hint_range(0.0, 1.0, 0.01) = 0.0;
uniform float specular_size : hint_range(0.0, 1.0, 0.01) = 0.12;
uniform float specular_smoothness : hint_range(0.0, 0.5, 0.005) = 0.02;

group_uniforms rim;
uniform vec4 rim_color : source_color = vec4(1.0);
uniform float rim_strength : hint_range(0.0, 1.0, 0.01) = 0.0;
uniform float rim_size : hint_range(0.0, 1.0, 0.01) = 0.35;
uniform float rim_smoothness : hint_range(0.0, 0.5, 0.005) = 0.05;


// x in 0..1 -> stepped value in 0..1 with `bands` levels.
float toon_ramp(float x) {
    float n = float(bands);
    float s = clamp(x, 0.0, 0.9999) * n;
    float i = floor(s);
    float f = fract(s);
    float w = clamp(band_smoothness * n, 0.0001, 1.0);
    float t = smoothstep(1.0 - w, 1.0, f);
    return min(i + t, n - 1.0) / (n - 1.0);
}


void fragment() {
    vec4 tex = texture(albedo_texture, UV * uv_scale);
    ALBEDO = albedo.rgb * tex.rgb;
    if (use_vertex_color) {
        ALBEDO *= COLOR.rgb;
    }
    // Base tone for shaded areas (no light needed).
    EMISSION = ALBEDO * shade_color.rgb * shade_amount;
    ROUGHNESS = 1.0;
    SPECULAR = 0.0;
}


void light() {
    float ndl = dot(NORMAL, LIGHT);
    float x = clamp((ndl + light_wrap) / (1.0 + light_wrap), 0.0, 1.0) * ATTENUATION;
    float lit = toon_ramp(x);
    // LIGHT_COLOR already includes the PI factor of Godot's light units.
    vec3 irradiance = LIGHT_COLOR / PI;

    DIFFUSE_LIGHT += ALBEDO * irradiance * lit * (1.0 - shade_amount);

    if (specular_strength > 0.0) {
        vec3 h = normalize(LIGHT + VIEW);
        float ndh = dot(NORMAL, h);
        float spec = smoothstep(1.0 - specular_size - specular_smoothness,
                1.0 - specular_size + specular_smoothness, ndh);
        SPECULAR_LIGHT += specular_color.rgb * irradiance * spec * specular_strength
                * step(0.0, ndl) * ATTENUATION;
    }

    if (rim_strength > 0.0) {
        float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
        float r = smoothstep(1.0 - rim_size - rim_smoothness, 1.0 - rim_size + rim_smoothness, rim);
        // Only on the lit side of the object.
        SPECULAR_LIGHT += rim_color.rgb * irradiance * r * rim_strength * lit;
    }
}
