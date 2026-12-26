#version 440
// Nostr event text falling down the screen. Characters inside the current
// drawing (masks.png) light up; the drawings take turns.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    float cell;         // character width in pixels
    float sceneSeconds;
    vec2 resolution;
    vec4 background;
    vec4 accent;
    vec4 bright;
    vec4 spark;
};
layout(binding = 1) uniform sampler2D masks;
layout(binding = 2) uniform sampler2D glyphs;

float hash(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}

float mask(float scene, vec2 px) {
    // Drift slowly so no pixel stays lit in one place.
    vec2 centre = resolution * 0.5 + vec2(sin(time * 0.05), cos(time * 0.037)) * resolution.y * 0.025;
    float h = min(resolution.y * 0.82, resolution.x * 0.45);
    vec2 uv = (px - centre) / vec2(h * 2.0, h) + 0.5;
    if (any(lessThan(uv, vec2(0.002))) || any(greaterThan(uv, vec2(0.998)))) return 0.0;
    return textureLod(masks, vec2((uv.x + mod(scene, 4.0)) / 4.0, uv.y), 0.0).r;
}

void main() {
    vec2 px = qt_TexCoord0 * resolution;
    vec2 size = vec2(cell, cell * 48.0 / 28.0);
    vec2 c = floor(px / size);
    vec2 f = fract(px / size);
    float r = hash(c);

    // Which drawing this character belongs to: they change over one by one.
    float scene = floor(time / sceneSeconds);
    float into = time - scene * sceneSeconds;
    float swap = smoothstep(sceneSeconds - 5.0, sceneSeconds, into);
    float shown = swap > 0.05 + 0.9 * r ? scene + 1.0 : scene;
    float m = mask(shown, (c + 0.5) * size);
    // The first drawing appears out of the rain.
    m *= step(r, (time - 1.0) / 3.0);

    // Falling streams, one per column, each at its own speed.
    float col = hash(vec2(c.x, 7.0));
    float length_ = mix(38.0, 90.0, hash(vec2(c.x, 19.0)));
    float phase = fract((time * mix(3.0, 11.0, col) - c.y) / length_ + col * 13.0);
    float trail = exp(-phase * 6.0);
    float head = step(phase, 1.0 / length_);

    // The character, changing now and then, faster at the head of a stream.
    float tick = floor(time * mix(0.12, 0.7, r) + r * 40.0) + head * floor(time * 12.0);
    float g = floor(hash(c + tick * 0.618) * 32.0);
    float ink = textureLod(glyphs, vec2((g + clamp(f.x, 0.03, 0.97)) / 32.0, f.y), 0.0).r;

    // A band of light crosses the drawing.
    float band = (px.x + px.y * 0.5) / (resolution.x + resolution.y * 0.5);
    float sheen = exp(-pow((fract(time / 9.0) * 1.6 - 0.3 - band) * 14.0, 2.0));

    vec3 color = background.rgb;
    float rain = 0.07 + 0.42 * trail + 0.35 * head;
    color += accent.rgb * ink * rain * (1.0 - m);
    float lit = 0.75 + 0.25 * r + 0.25 * trail;
    vec3 inside = mix(accent.rgb, bright.rgb, clamp(0.25 * r + 0.65 * sheen + 0.35 * head, 0.0, 1.0));
    // A few characters spark orange, like a zap.
    float zap = step(0.996, hash(c + floor(time * 0.6 + r) * 3.7));
    inside = mix(inside, spark.rgb, zap);
    color += inside * ink * lit * m;
    // Soft glow behind the drawing.
    color += accent.rgb * m * (0.13 + 0.10 * sheen);

    // Fade in from the background, so starting isn't abrupt.
    color = mix(background.rgb, color, smoothstep(0.0, 1.5, time));
    fragColor = vec4(color, 1.0) * qt_Opacity;
}
