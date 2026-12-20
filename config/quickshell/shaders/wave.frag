#version 440
// Dictation overlay: two voice waves weaving across a dot-matrix display.
// Build: /usr/lib/qt6/bin/qsb --qt6 -o wave.frag.qsb wave.frag
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float level;    // loudness, 0..1
    float busy;     // 1 while transcribing
    vec2 size;      // pixels, a multiple of PITCH
    vec4 b0; vec4 b1; vec4 b2; vec4 b3;   // 16 bands, low to high
};
const float PITCH = 4.0;

float at(int i) {
    i = clamp(i, 0, 15);
    vec4 v = i < 4 ? b0 : i < 8 ? b1 : i < 12 ? b2 : b3;
    return min(v[i & 3], 1.0);
}
float voice(float x) {     // x: -1..1, low notes in the middle
    float f = abs(x) * 15.0;
    return mix(at(int(f)), at(int(f) + 1), smoothstep(0.0, 1.0, fract(f)));
}

void main() {
    vec2 px = qt_TexCoord0 * size;
    vec2 cell = floor(px / PITCH), cells = floor(size / PITCH);
    vec2 c = cell - (cells - 1.0) * 0.5;          // dot, counted from the middle
    float x = c.x / (cells.x * 0.5);

    float ends = 1.0 - pow(abs(x), 2.5);
    float top = (cells.y - 1.0) * 0.5;
    float amp = mix(0.10 + 0.55 * level + 0.75 * voice(x), 0.38, busy) * ends;
    float a =  sin(x * 7.0 - time * 2.6) * (0.85 + 0.15 * sin(x * 3.0 + time * 1.3));
    float b = -sin(x * 6.2 - time * 2.6 + 0.5) * 0.85;
    float ya = clamp(a * amp, -1.0, 1.0) * top, yb = clamp(b * amp, -1.0, 1.0) * top;

    float da = c.y - ya, db = c.y - yb;
    float light = max(exp(-da * da * 2.2), exp(-db * db * 2.2) * 0.85);
    // dots between the waves glow faintly, the rest barely show
    float inside = step(min(ya, yb), c.y) * step(c.y, max(ya, yb));
    light = max(light, 0.16 * inside);
    light = max(light, 0.16 * exp(-min(abs(da), abs(db)) * 0.6));
    light = max(light, 0.035);
    light *= 1.0 - 0.45 * smoothstep(0.6, 1.0, abs(x));

    float d = length((fract(px / PITCH) - 0.5) * PITCH);
    float dot_ = 1.0 - smoothstep(1.0, 1.75, d);
    float v = light * dot_ + light * light * 0.22;   // soft bloom between lit dots
    fragColor = vec4(vec3(min(v, 1.0)), min(v, 1.0)) * qt_Opacity;
}
