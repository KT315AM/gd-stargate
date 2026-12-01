shader_type spatial;
// Screen-space outline from depth + normals (Roberts cross). Works on any geometry,
// including hard-edged level meshes. Requires the Forward+ renderer (normal-roughness texture).
// Draw it with a full-screen QuadMesh (2x2) - see outline_postprocess.tscn.
render_mode unshaded, fog_disabled, cull_disabled, depth_test_disabled, depth_draw_never;

uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D normal_roughness_texture : hint_normal_roughness_texture, repeat_disable, filter_nearest;

group_uniforms outline;
uniform vec4 outline_color : source_color = vec4(0.04, 0.04, 0.07, 1.0);
// Line width in screen pixels.
uniform float thickness : hint_range(0.5, 4.0, 0.1) = 1.0;

group_uniforms depth_edges;
// Relative depth jump (depth difference / distance) that starts an edge.
uniform float depth_threshold : hint_range(0.0, 1.0, 0.001) = 0.03;
uniform float depth_softness : hint_range(0.0, 1.0, 0.001) = 0.03;
// Fights false edges on surfaces seen at a grazing angle (floors in the distance). 0 = off.
uniform float grazing_compensation : hint_range(0.0, 1.0, 0.01) = 0.8;

group_uniforms normal_edges;
uniform float normal_threshold : hint_range(0.0, 2.0, 0.01) = 0.5;
uniform float normal_softness : hint_range(0.0, 2.0, 0.01) = 0.2;

group_uniforms distance_fade;
uniform float fade_start : hint_range(0.0, 1000.0) = 60.0;
uniform float fade_end : hint_range(0.0, 1000.0) = 150.0;


void vertex() {
    // Cover the whole screen. Reverse-Z (Godot 4.3+): z = 1.0 is the near plane.
    POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}


vec3 view_position(vec2 uv, mat4 inv_proj) {
    float depth = max(textureLod(depth_texture, uv, 0.0).x, 0.00001);
    vec3 ndc = vec3(uv * 2.0 - 1.0, depth);
    vec4 v = inv_proj * vec4(ndc, 1.0);
    return v.xyz / v.w;
}


vec3 view_normal(vec2 uv) {
    return textureLod(normal_roughness_texture, uv, 0.0).xyz * 2.0 - 1.0;
}


void fragment() {
    vec2 uv = SCREEN_UV;
    vec2 px = thickness / VIEWPORT_SIZE;

    vec3 pc = view_position(uv, INV_PROJECTION_MATRIX);
    float dc = -pc.z;
    vec3 nc = view_normal(uv);

    vec2 o0 = uv + px * vec2(-1.0, 1.0);
    vec2 o1 = uv + px * vec2(1.0, -1.0);
    vec2 o2 = uv + px * vec2(-1.0, -1.0);
    vec2 o3 = uv + px * vec2(1.0, 1.0);

    float d0 = -view_position(o0, INV_PROJECTION_MATRIX).z;
    float d1 = -view_position(o1, INV_PROJECTION_MATRIX).z;
    float d2 = -view_position(o2, INV_PROJECTION_MATRIX).z;
    float d3 = -view_position(o3, INV_PROJECTION_MATRIX).z;
    vec3 n0 = view_normal(o0);
    vec3 n1 = view_normal(o1);
    vec3 n2 = view_normal(o2);
    vec3 n3 = view_normal(o3);

    float depth_diff = sqrt((d1 - d0) * (d1 - d0) + (d3 - d2) * (d3 - d2));
    float normal_diff = sqrt(dot(n1 - n0, n1 - n0) + dot(n3 - n2, n3 - n2));

    float ndv = abs(dot(nc, normalize(pc)));
    float grazing = mix(1.0, clamp(ndv, 0.05, 1.0), grazing_compensation);
    float depth_rel = depth_diff / max(dc, 0.01) * grazing;

    float edge_d = smoothstep(depth_threshold, depth_threshold + max(depth_softness, 0.0001), depth_rel);
    float edge_n = smoothstep(normal_threshold, normal_threshold + max(normal_softness, 0.0001), normal_diff);
    float edge = max(edge_d, edge_n);
    edge *= 1.0 - smoothstep(fade_start, max(fade_end, fade_start + 0.001), dc);

    ALBEDO = outline_color.rgb;
    ALPHA = edge * outline_color.a;
}
