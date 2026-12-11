#version 300 es
precision mediump float;

in vec2 v_texcoord;
layout(location = 0) out vec4 fragColor;
uniform sampler2D tex;

const float SHARPEN  = 0.25; // 0.0 = off, 0.20–0.30 = subtle/crisp, 0.50+ = harsh
const float CONTRAST = 1.05; // 1.0 = off, 1.04–1.07 = cuts haze
const float VIBRANCE = 0.35; // 0.0 = off, 0.35 = punchy, 0.55 = heavy

void main() {
    vec2 px = 1.0 / vec2(textureSize(tex, 0));
    vec4 center = texture(tex, v_texcoord);

    vec3 n = texture(tex, v_texcoord + vec2(0.0,  px.y)).rgb;
    vec3 s = texture(tex, v_texcoord + vec2(0.0, -px.y)).rgb;
    vec3 e = texture(tex, v_texcoord + vec2( px.x, 0.0)).rgb;
    vec3 w = texture(tex, v_texcoord + vec2(-px.x, 0.0)).rgb;
    vec3 blur = (n + s + e + w) * 0.25;
    vec3 color = center.rgb + (center.rgb - blur) * SHARPEN;

    color = ((color - 0.5) * CONTRAST) + 0.5;

    float average = (color.r + color.g + color.b) / 3.0;
    float mx = max(color.r, max(color.g, color.b));
    float amt = (mx - average) * (-VIBRANCE * 3.0);
    color = mix(color, vec3(mx), amt);

    fragColor = vec4(clamp(color, 0.0, 1.0), center.a);
}
