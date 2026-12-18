#version 330

in vec2 texcoord;

uniform sampler2D tex;
uniform float corner_radius;

vec4 default_post_processing(vec4 c);

// Caelestia Material 3 subtle unfocused window rounded border
const vec3  BORDER_COLOR = vec3(0.251, 0.271, 0.298); // #40454C (Caelestia Outline)
const float BORDER_WIDTH = 1.5;

vec4 window_shader() {
    vec4 c = texelFetch(tex, ivec2(texcoord), 0);
    if (corner_radius <= 0.0) {
        return default_post_processing(c);
    }

    vec2 size = vec2(textureSize(tex, 0));
    vec2 half_size = size * 0.5;
    vec2 p = texcoord - half_size;
    float r = max(0.0, min(corner_radius, min(half_size.x, half_size.y)));

    vec2 q = abs(p) - (half_size - vec2(r));
    float dist = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;

    float mask = smoothstep(-BORDER_WIDTH - 0.6, -BORDER_WIDTH + 0.6, dist);
    c = mix(c, vec4(BORDER_COLOR, 1.0), mask);

    return default_post_processing(c);
}
