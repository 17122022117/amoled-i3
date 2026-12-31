#version 330
// i3's drop preview while dragging a tiled window: outline plus a faint fill
in vec2 texcoord;
uniform float opacity;
uniform vec2 effective_size;

vec4 default_post_processing(vec4 c);

vec4 window_shader() {
    vec2 d = min(texcoord, effective_size - texcoord);
    float a = min(d.x, d.y) < 2.0 ? 1.0 : 0.10;
    return vec4(a * opacity);   // premultiplied white
}
