#version 330

in vec2 texcoord;

uniform sampler2D tex;
uniform float corner_radius;

vec4 default_post_processing(vec4 c);

// Caelestia Material 3 focused window rounded border (100% closed along all 4 curved corners)
const vec3  BORDER_COLOR = vec3(0.620, 0.753, 0.937); // #9EC0EF (Caelestia Blue)
const float BORDER_WIDTH = 2.0;

vec4 window_shader() {
    vec4 c = texelFetch(tex, ivec2(texcoord), 0);
    if (corner_radius <= 0.0) {
        return default_post_processing(c);
    }

    vec2 size = vec2(textureSize(tex, 0));
    vec2 half_size = size * 0.5;
    vec2 p = texcoord - half_size;
    float r = max(0.0, min(corner_radius, min(half_size.x, half_size.y)));

    // Exact signed distance to the rounded rectangle outer boundary (0 at edge, negative inside)
    vec2 q = abs(p) - (half_size - vec2(r));
    float dist = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;

    // Smooth anti-aliased inner edge of the rounded border
    float mask = smoothstep(-BORDER_WIDTH - 0.6, -BORDER_WIDTH + 0.6, dist);
    c = mix(c, vec4(BORDER_COLOR, 1.0), mask);

    return default_post_processing(c);
}
