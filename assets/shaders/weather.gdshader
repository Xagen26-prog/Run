shader_type canvas_item;
render_mode unshaded;

uniform int effect_mode = 0;
uniform float intensity : hint_range(0.0, 1.0) = 0.32;
uniform vec4 effect_color : source_color = vec4(0.8, 0.9, 1.0, 0.65);

float hash21(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
    vec2 uv = UV;
    vec2 grid = uv * vec2(74.0, 42.0);
    vec2 cell = floor(grid);
    vec2 local_uv = fract(grid);
    float seed = hash21(cell);
    float alpha = 0.0;

    if (effect_mode == 1) {
        float y = fract(seed + TIME * (0.18 + seed * 0.22));
        float x = fract(seed * 3.7 + sin(TIME + seed * 8.0) * 0.04);
        float d = distance(local_uv, vec2(x, y));
        alpha = (1.0 - smoothstep(0.015, 0.10, d)) * intensity;
    } else if (effect_mode == 2) {
        float y = fract(seed + TIME * 1.8);
        float x = fract(seed * 4.1 + TIME * 0.12);
        float d = abs(local_uv.x - x);
        float streak = step(0.35, y) * step(y, 0.9) * (1.0 - smoothstep(0.015, 0.035, d));
        alpha = streak * intensity;
    } else if (effect_mode == 3) {
        float x = fract(seed + TIME * 0.55);
        float y = fract(seed * 4.2 + sin(TIME * 0.7 + seed * 6.0) * 0.12);
        float d = distance(local_uv, vec2(x, y));
        alpha = (1.0 - smoothstep(0.02, 0.12, d)) * intensity;
    } else if (effect_mode == 4) {
        float y = fract(seed + TIME * (0.35 + seed * 0.5));
        float x = fract(seed * 2.4 + sin(TIME * 2.0 + seed * 10.0) * 0.18);
        float d = distance(local_uv, vec2(x, y));
        alpha = (1.0 - smoothstep(0.01, 0.08, d)) * intensity;
    } else if (effect_mode == 5) {
        float twinkle = step(0.995 - intensity * 0.04, seed);
        alpha = twinkle * (0.35 + 0.65 * abs(sin(TIME * 2.0 + seed * 20.0)));
    }

    COLOR = vec4(effect_color.rgb, alpha * effect_color.a);
}
