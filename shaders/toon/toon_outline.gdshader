shader_type spatial;
// Inverted-hull outline. Use as `next_pass` of a toon material.
// Needs smooth (averaged) normals: on hard-edged meshes (boxes) the hull falls apart at the corners.
// For level geometry use the screen-space outline (res://shaders/postprocess/) instead.
render_mode unshaded, cull_front, fog_disabled;

uniform vec4 outline_color : source_color = vec4(0.04, 0.04, 0.07, 1.0);
// true: width is in screen pixels (constant on screen); false: width is in model units.
uniform bool screen_space_width = true;
uniform float width_px : hint_range(0.0, 10.0, 0.1) = 2.5;
uniform float width_world : hint_range(0.0, 0.2, 0.001) = 0.02;


void vertex() {
    if (screen_space_width) {
        vec4 clip = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
        vec3 view_normal = MODELVIEW_NORMAL_MATRIX * NORMAL;
        vec2 dir = view_normal.xy;
        dir = length(dir) > 0.0001 ? normalize(dir) : vec2(0.0);
        // Pixels -> clip space (clip.w compensates the perspective divide).
        clip.xy += dir * (width_px * 2.0 / VIEWPORT_SIZE) * clip.w;
        POSITION = clip;
    } else {
        VERTEX += NORMAL * width_world;
    }
}


void fragment() {
    ALBEDO = outline_color.rgb;
}
